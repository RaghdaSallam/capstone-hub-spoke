output "resource_group_name" {
  value = var.resource_group_name
}

output "location" {
  value = var.location
}

output "firewall_private_ip" {
  value = module.hub.firewall_private_ip
}

output "firewall_public_ip" {
  value = module.hub.firewall_public_ip
}

output "spoke1_vm_private_ip" {
  value = module.spoke1.vm_private_ip
}

output "spoke2_vm_private_ip" {
  value = module.spoke2.vm_private_ip
}

output "spoke1_vm_name" {
  value = module.spoke1.vm_name
}

output "spoke2_vm_name" {
  value = module.spoke2.vm_name
}
