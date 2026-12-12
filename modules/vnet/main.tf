locals {
  common_tags = {
    Environment = "lab"
    owner       = "Qamar"
    Project     = "lab0"
  }
}


resource "azurerm_virtual_network" "lab21" {
  name                = var.vnet_name
  location            = "Germany West Central"
  resource_group_name = "rg-import-qamar"
  address_space       = var.address_space
  tags                = local.common_tags
}
resource "azurerm_subnet" "lab21" {
  name                 = replace(var.vnet_name, "vnet-", "snet-")
  resource_group_name  = "rg-import-qamar"
  virtual_network_name = azurerm_virtual_network.lab21.name
  address_prefixes     = [cidrsubnet(var.address_space[0], 8, 1)]
}

resource "azurerm_network_security_group" "lab21" {
  name                = replace(var.vnet_name, "vnet-", "nsg-")
  location            = "Germany West Central"
  resource_group_name = "rg-import-qamar"

  security_rule {
    name                       = "Allow-HTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  tags = local.common_tags
}

resource "azurerm_subnet_network_security_group_association" "lab21" {
  subnet_id                 = azurerm_subnet.lab21.id
  network_security_group_id = azurerm_network_security_group.lab21.id
}

