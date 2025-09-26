output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = local.resource_group_name
}

output "location" {
  description = "Location of the resources"
  value       = local.location
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = azurerm_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = azurerm_subnet.private[*].id
}

output "nat_gateway_ids" {
  description = "IDs of NAT Gateways"
  value       = var.enable_nat_gateway ? [azurerm_nat_gateway.main[0].id] : []
}

output "network_security_group_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.main.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = azurerm_route_table.public.id
}

output "availability_zones" {
  description = "List of availability zones (Azure zones)"
  value       = ["1", "2", "3"]
}