locals {
  common_tags = merge(var.tags, {
    owner       = var.owner
    environment = var.environment
    managed_by  = "terraform"
    costcentre  = var.costcentre
  })
}
