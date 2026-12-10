variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "address_space" {
  type = string
}

variable "subnet_prefix" {
  type = string
}

variable "other_spoke_cidr" {
  type = string
}

variable "firewall_private_ip" {
  type = string
}

variable "admin_ssh_public_key" {
  type = string
}

variable "tags" {
  type = map(string)
}
