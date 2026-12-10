locals {
  common_tags = merge(var.tags, {
    owner       = var.owner
    environment = var.environment
    managed_by  = "terraform"
    costcentre  = var.costcentre
  })
}

module "hub" {
  source = "./modules/hub"

  name                = "hub"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.address_space[0]]
  tags                = local.common_tags

  spoke1_cidr = var.address_space[1]
  spoke2_cidr = var.address_space[2]
}

module "spoke1" {
  source = "./modules/spoke"

  name                 = "spoke1"
  resource_group_name  = var.resource_group_name
  location             = var.location
  address_space        = var.address_space[1]
  subnet_prefix        = "10.1.1.0/24"
  other_spoke_cidr     = var.address_space[2]
  firewall_private_ip  = module.hub.firewall_private_ip
  admin_ssh_public_key = var.admin_ssh_public_key
  tags                 = local.common_tags
}

module "spoke2" {
  source = "./modules/spoke"

  name                 = "spoke2"
  resource_group_name  = var.resource_group_name
  location             = var.location
  address_space        = var.address_space[2]
  subnet_prefix        = "10.2.1.0/24"
  other_spoke_cidr     = var.address_space[1]
  firewall_private_ip  = module.hub.firewall_private_ip
  admin_ssh_public_key = var.admin_ssh_public_key
  tags                 = local.common_tags
}

# Hub <-> Spoke 1
resource "azurerm_virtual_network_peering" "hub_to_spoke1" {
  name                         = "peer-hub-to-spoke1"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = "vnet-hub-test-sdc"
  remote_virtual_network_id    = module.spoke1.vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "spoke1_to_hub" {
  name                         = "peer-spoke1-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = "vnet-spoke1-test-sdc"
  remote_virtual_network_id    = module.hub.vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

# Hub <-> Spoke 2
resource "azurerm_virtual_network_peering" "hub_to_spoke2" {
  name                         = "peer-hub-to-spoke2"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = "vnet-hub-test-sdc"
  remote_virtual_network_id    = module.spoke2.vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "spoke2_to_hub" {
  name                         = "peer-spoke2-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = "vnet-spoke2-test-sdc"
  remote_virtual_network_id    = module.hub.vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
