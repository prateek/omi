output "vpc_id" {
  description = "ID of the VPC/VNet"
  value = coalesce(
    try(module.aws_networking[0].vpc_id, ""),
    try(module.gcp_networking[0].network_id, ""),
    try(module.azure_networking[0].vnet_id, "")
  )
}

output "vpc_cidr" {
  description = "CIDR block of the VPC/VNet"
  value = var.vpc_cidr
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value = concat(
    try(module.aws_networking[0].public_subnet_ids, []),
    try(module.gcp_networking[0].public_subnet_ids, []),
    try(module.azure_networking[0].public_subnet_ids, [])
  )
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value = concat(
    try(module.aws_networking[0].private_subnet_ids, []),
    try(module.gcp_networking[0].private_subnet_ids, []),
    try(module.azure_networking[0].private_subnet_ids, [])
  )
}

output "nat_gateway_ids" {
  description = "IDs of NAT Gateways"
  value = concat(
    try(module.aws_networking[0].nat_gateway_ids, []),
    try(module.gcp_networking[0].nat_gateway_ips, []),
    try(module.azure_networking[0].nat_gateway_ids, [])
  )
}

output "security_group_id" {
  description = "ID of the default security group"
  value = coalesce(
    try(module.aws_networking[0].default_security_group_id, ""),
    try(module.gcp_networking[0].firewall_rules, ""),
    try(module.azure_networking[0].network_security_group_id, "")
  )
}

output "availability_zones" {
  description = "List of availability zones used"
  value = concat(
    try(module.aws_networking[0].availability_zones, []),
    try(module.gcp_networking[0].zones, []),
    try(module.azure_networking[0].availability_zones, [])
  )
}