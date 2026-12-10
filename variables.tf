variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "swedencentral"
}

variable "resource_group_name" {
  description = "Existing resource group"
  type        = string
}

variable "owner" {
  description = "Project owner"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "test"
}

variable "costcentre" {
  description = "Cost centre"
  type        = string
  default     = "capstone"
}

variable "address_space" {
  description = "Hub and spoke address spaces"
  type        = list(string)

  validation {
    condition     = length(var.address_space) == 3
    error_message = "Exactly three VNet address spaces are required."
  }
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

variable "admin_ssh_public_key" {
  description = "SSH public key installed on the private test VMs"
  type        = string
}
