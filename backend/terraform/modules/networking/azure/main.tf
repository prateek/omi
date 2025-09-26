# Azure Networking Module

locals {
  # Azure doesn't have the same concept of availability zones in all regions
  # We'll create subnets based on a count instead
  subnet_count         = 3  # Default to 3 subnets each for public and private
  subnet_newbits       = ceil(log(subnet_count * 2, 2))
  public_subnet_cidrs  = [for i in range(local.subnet_count) : cidrsubnet(var.vnet_cidr, subnet_newbits, i)]
  private_subnet_cidrs = [for i in range(local.subnet_count) : cidrsubnet(var.vnet_cidr, subnet_newbits, i + local.subnet_count)]
}

# Resource Group (create if not provided)
resource "azurerm_resource_group" "main" {
  count = var.resource_group_name == "" ? 1 : 0

  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location
  tags     = var.tags
}

# Get existing resource group if provided
data "azurerm_resource_group" "existing" {
  count = var.resource_group_name != "" ? 1 : 0
  name  = var.resource_group_name
}

locals {
  resource_group_name = var.resource_group_name != "" ? data.azurerm_resource_group.existing[0].name : azurerm_resource_group.main[0].name
  location           = var.resource_group_name != "" ? data.azurerm_resource_group.existing[0].location : azurerm_resource_group.main[0].location
}

# Virtual Network
resource "azurerm_virtual_network" "main" {
  name                = "${var.project_name}-${var.environment}-vnet"
  resource_group_name = local.resource_group_name
  location            = local.location
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

# Public Subnets
resource "azurerm_subnet" "public" {
  count = local.subnet_count

  name                 = "${var.project_name}-${var.environment}-public-${count.index + 1}"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [local.public_subnet_cidrs[count.index]]
}

# Private Subnets
resource "azurerm_subnet" "private" {
  count = local.subnet_count

  name                 = "${var.project_name}-${var.environment}-private-${count.index + 1}"
  resource_group_name  = local.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [local.private_subnet_cidrs[count.index]]
}

# Public IPs for NAT Gateway
resource "azurerm_public_ip" "nat" {
  count = var.enable_nat_gateway ? 1 : 0

  name                = "${var.project_name}-${var.environment}-nat-pip"
  resource_group_name = local.resource_group_name
  location            = local.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

# NAT Gateway
resource "azurerm_nat_gateway" "main" {
  count = var.enable_nat_gateway ? 1 : 0

  name                    = "${var.project_name}-${var.environment}-nat"
  resource_group_name     = local.resource_group_name
  location                = local.location
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
  zones                   = ["1", "2", "3"]
  tags                    = var.tags
}

# Associate Public IP with NAT Gateway
resource "azurerm_nat_gateway_public_ip_association" "main" {
  count = var.enable_nat_gateway ? 1 : 0

  nat_gateway_id       = azurerm_nat_gateway.main[0].id
  public_ip_address_id = azurerm_public_ip.nat[0].id
}

# Associate NAT Gateway with Private Subnets
resource "azurerm_subnet_nat_gateway_association" "private" {
  count = var.enable_nat_gateway ? local.subnet_count : 0

  subnet_id      = azurerm_subnet.private[count.index].id
  nat_gateway_id = azurerm_nat_gateway.main[0].id
}

# Network Security Group
resource "azurerm_network_security_group" "main" {
  name                = "${var.project_name}-${var.environment}-nsg"
  resource_group_name = local.resource_group_name
  location            = local.location
  tags                = var.tags

  # Allow internal VNet traffic
  security_rule {
    name                       = "AllowVNetInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  # Allow Azure Load Balancer
  security_rule {
    name                       = "AllowAzureLoadBalancerInbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  # Allow HTTP
  security_rule {
    name                       = "AllowHTTPInbound"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Allow HTTPS
  security_rule {
    name                       = "AllowHTTPSInbound"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Allow Application Port
  security_rule {
    name                       = "AllowAppPortInbound"
    priority                   = 140
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Allow all outbound
  security_rule {
    name                       = "AllowAllOutbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }
}

# Associate NSG with Public Subnets
resource "azurerm_subnet_network_security_group_association" "public" {
  count = local.subnet_count

  subnet_id                 = azurerm_subnet.public[count.index].id
  network_security_group_id = azurerm_network_security_group.main.id
}

# Associate NSG with Private Subnets
resource "azurerm_subnet_network_security_group_association" "private" {
  count = local.subnet_count

  subnet_id                 = azurerm_subnet.private[count.index].id
  network_security_group_id = azurerm_network_security_group.main.id
}

# Route Table for Public Subnets
resource "azurerm_route_table" "public" {
  name                = "${var.project_name}-${var.environment}-public-rt"
  resource_group_name = local.resource_group_name
  location            = local.location
  tags                = var.tags

  route {
    name                   = "Internet"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "Internet"
  }
}

# Associate Route Table with Public Subnets
resource "azurerm_subnet_route_table_association" "public" {
  count = local.subnet_count

  subnet_id      = azurerm_subnet.public[count.index].id
  route_table_id = azurerm_route_table.public.id
}