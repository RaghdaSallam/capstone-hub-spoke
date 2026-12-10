output "vnet_id" {
  value = azurerm_virtual_network.spoke.id
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.vm.name
}

output "vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}

output "subnet_id" {
  value = azurerm_subnet.workload.id
}
