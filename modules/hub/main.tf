resource "azurerm_virtual_network" "hub" {
  name                = "vnet-hub-test-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_subnet" "shared" {
  name                 = "snet-shared"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.0.4.0/24"]
}

resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.0.0.0/26"]
}

resource "azurerm_subnet" "management" {
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.0.0.64/26"]
}

resource "azurerm_public_ip" "firewall" {
  name                = "pip-firewall-capstone"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "management" {
  name                = "pip-firewall-management-capstone"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_log_analytics_workspace" "firewall" {
  name                = "law-capstone-firewall"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_firewall_policy" "main" {
  name                = "fwp-capstone"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Basic"
  tags                = var.tags
}

resource "azurerm_firewall" "main" {
  name                = "afw-capstone"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Basic"
  firewall_policy_id  = azurerm_firewall_policy.main.id

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }

  management_ip_configuration {
    name                 = "management"
    subnet_id            = azurerm_subnet.management.id
    public_ip_address_id = azurerm_public_ip.management.id
  }

  tags = var.tags
}

resource "azurerm_firewall_policy_rule_collection_group" "network" {
  name               = "network-rules"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 100

  network_rule_collection {
    name     = "allow-spoke1-to-spoke2"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "allow-icmp-forward"
      protocols             = ["ICMP"]
      source_addresses      = [var.spoke1_cidr]
      destination_addresses = [var.spoke2_cidr]
      destination_ports     = ["*"]
    }
  }

  network_rule_collection {
    name     = "deny-spoke2-to-spoke1"
    priority = 200
    action   = "Deny"

    rule {
      name                  = "deny-icmp-reverse"
      protocols             = ["ICMP"]
      source_addresses      = [var.spoke2_cidr]
      destination_addresses = [var.spoke1_cidr]
      destination_ports     = ["*"]
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "firewall" {
  name                       = "diag-firewall-capstone"
  target_resource_id         = azurerm_firewall.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.firewall.id

  enabled_log {
    category = "AzureFirewallNetworkRule"
  }
}
