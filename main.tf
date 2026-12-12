variable "db_password" {
  type      = string
  sensitive = true
  default   = "Qamar12345!"
}


terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 1.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-lab0-qamar"
    storage_account_name = "stlabqamar74048"
    container_name       = "lab2files"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}

provider "azapi" {
}

data "azurerm_client_config" "current" {
}

locals {
  common_tags = {
    owner       = "Qamar Zaman"
    project     = "Terraform-Lab"
    Environment = "Learning"
  }
}

resource "azurerm_resource_group" "lab0" {
  name     = var.resource_group_name
  location = var.location

  tags = local.common_tags
}


resource "azurerm_storage_account" "lab1" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.lab0.name
  location                 = azurerm_resource_group.lab0.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    owner       = "Qamar Zaman"
    project     = "Terraform-Lab"
    Environment = "Learning"
  }
}

resource "azurerm_storage_container" "lab2" {
  name                  = "lab2files"
  storage_account_name  = azurerm_storage_account.lab1.name
  container_access_type = "private"
}

resource "azurerm_storage_blob" "lab3" {
  name                   = "hello.txt"
  storage_account_name   = azurerm_storage_account.lab1.name
  storage_container_name = azurerm_storage_container.lab2.name
  type                   = "Block"
  source                 = "hello.txt"
}

resource "azurerm_storage_blob" "lab9" {
  name                   = "about.txt"
  storage_account_name   = azurerm_storage_account.lab1.name
  storage_container_name = azurerm_storage_container.lab2.name
  type                   = "Block"
  source                 = "about.txt"
}

output "storage_name" {
  value = azurerm_storage_account.lab1.name
}

output "container_name" {
  value = azurerm_storage_container.lab2.name
}

output "file_url" {
  value = azurerm_storage_blob.lab3.url
}

output "about_file_url" {
  value = azurerm_storage_blob.lab9.url
}

resource "azapi_resource" "lab11" {
  type      = "Microsoft.Resources/resourceGroups@2021-04-01"
  name      = "rg-azapi-qamar"
  location  = var.location
  parent_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"

  body = jsonencode({
    tags = {
      owner   = "Qamar Zaman"
      Created = "By-AZAPI"
    }
  })
}

resource "azurerm_storage_container" "lab12" {
  count                = 3
  name                 = "folder-${count.index + 1}"
  storage_account_name = azurerm_storage_account.lab1.name
}

output "storage_url" {
  value = azurerm_storage_account.lab1.primary_blob_endpoint
}

output "resource_group_name" {
  value = azurerm_resource_group.lab0.name
}

resource "azurerm_resource_group" "imported" {
  name     = "rg-import-qamar"
  location = "Germany West Central"
}

resource "azurerm_resource_group" "imported2" {
  name     = "rg-import2-qamar"
  location = "Germany West Central"
}

resource "azurerm_key_vault" "lab17" {
  name                       = "kv-qamar-74048"
  location                   = "Germany West Central"
  resource_group_name        = "rg-import-qamar"
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = false
  soft_delete_retention_days = 7

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    secret_permissions = [
      "Get", "List", "Set", "Delete"
    ]
  }

  tags = local.common_tags
}

resource "azurerm_key_vault_secret" "lab18" {
  name         = "my-db-password"
  value        = var.db_password
  key_vault_id = azurerm_key_vault.lab17.id

  tags = local.common_tags
}

output "key_vault_uri" {
  value       = azurerm_key_vault.lab17.vault_uri
  description = "key Vault ka adress"
}

output "secret_name" {
  value       = azurerm_key_vault_secret.lab18.name
  description = "Secret ka Naam"
}

module "vnet" {
  source        = "./modules/vnet"
  vnet_name     = "vnet-qamar"
  address_space = ["10.0.0.0/16"]
}

moved {
  from = azurerm_virtual_network.lab21
  to   = module.vnet.azurerm_virtual_network.lab21
}

moved {
  from = azurerm_subnet.lab21
  to   = module.vnet.azurerm_subnet.lab21
}

moved {
  from = azurerm_network_security_group.lab21
  to   = module.vnet.azurerm_network_security_group.lab21
}

moved {
  from = azurerm_subnet_network_security_group_association.lab21
  to   = module.vnet.azurerm_subnet_network_security_group_association.lab21
}

resource "azurerm_private_endpoint" "lab22" {
  name                = "pe-kv-qamar"
  location            = "Germany West Central"
  resource_group_name = "rg-import-qamar"
  subnet_id           = module.vnet.subnet_id

  private_service_connection {
    name                           = "psc-kv"
    private_connection_resource_id = azurerm_key_vault.lab17.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  tags = local.common_tags
}

resource "azurerm_role_assignment" "lab23" {
  scope                = azurerm_key_vault.lab17.id
  role_definition_name = "Reader"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_user_assigned_identity" "lab24" {
  location            = "Germany West Central"
  name                = "id-app-qamar"
  resource_group_name = "rg-import-qamar"
  tags                = local.common_tags
}

resource "azurerm_role_assignment" "lab25" {
  scope                = azurerm_key_vault.lab17.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.lab24.principal_id
}