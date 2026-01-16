# Key Vault Module - Azure Key Vault for secrets and environment variables

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "key_vault_config" {
  description = "Key Vault configuration"
  type        = object({
    sku_name                   = string
    enable_rbac_authorization  = bool
  })
}

variable "current_user_object_id" {
  description = "Object ID of current user/service principal"
  type        = string
}

variable "sql_admin_password" {
  description = "SQL admin password"
  type        = string
  sensitive   = true
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}

locals {
  project_name = "netwrix-devops-test"
}

# Key Vault
resource "azurerm_key_vault" "main" {
  name                            = "${replace(local.project_name, "-", "")}${var.environment}kv"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  tenant_id                       = data.azurerm_client_config.current.tenant_id
  sku_name                        = var.key_vault_config.sku_name
  enabled_for_disk_encryption     = true
  enabled_for_template_deployment = true
  purge_protection_enabled        = var.environment == "prod" ? true : false
  soft_delete_retention_days      = 7
  tags                            = var.common_tags
}

data "azurerm_client_config" "current" {}

# Key Vault Access Policy for current user
resource "azurerm_key_vault_access_policy" "current_user" {
  key_vault_id       = azurerm_key_vault.main.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = var.current_user_object_id
  
  secret_permissions = [
    "Backup",
    "Delete",
    "Get",
    "List",
    "Purge",
    "Recover",
    "Restore",
    "Set"
  ]
}

# Store SQL Admin Password in Key Vault
resource "azurerm_key_vault_secret" "sql_admin_password" {
  name            = "sql-admin-password"
  value           = var.sql_admin_password
  key_vault_id    = azurerm_key_vault.main.id
  
  depends_on = [azurerm_key_vault_access_policy.current_user]
}

# Store ASPNETCORE_ENVIRONMENT
resource "azurerm_key_vault_secret" "aspnetcore_environment" {
  name            = "aspnetcore-environment"
  value           = var.environment == "prod" ? "Production" : "Development"
  key_vault_id    = azurerm_key_vault.main.id
  
  depends_on = [azurerm_key_vault_access_policy.current_user]
}

# Store ASPNETCORE_URLS
resource "azurerm_key_vault_secret" "aspnetcore_urls" {
  name            = "aspnetcore-urls"
  value           = "http://+:8080"
  key_vault_id    = azurerm_key_vault.main.id
  
  depends_on = [azurerm_key_vault_access_policy.current_user]
}

# Outputs
output "vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.main.id
}

output "vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.main.vault_uri
}

output "vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.main.name
}
