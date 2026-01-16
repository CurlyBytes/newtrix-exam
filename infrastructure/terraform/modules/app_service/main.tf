# App Service Module - Linux App Service with .NET 10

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

variable "app_service_config" {
  description = "App Service configuration"
  type        = object({
    sku_name         = string
    os_type          = string
    runtime_stack    = string
    runtime_version  = string
  })
}

variable "key_vault_id" {
  description = "ID of the Key Vault"
  type        = string
}

variable "app_configuration_connection" {
  description = "Connection string for App Configuration"
  type        = string
  sensitive   = true
}

variable "app_configuration_endpoint" {
  description = "Endpoint of App Configuration"
  type        = string
}

variable "sql_server_fqdn" {
  description = "FQDN of the SQL Server"
  type        = string
}

variable "sql_database_name" {
  description = "Name of the SQL Database"
  type        = string
}

variable "sql_admin_password" {
  description = "SQL admin password"
  type        = string
  sensitive   = true
}

variable "subnet_id" {
  description = "ID of the subnet for the App Service"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}

locals {
  project_name = "netwrix-devops-test"
}

# App Service Plan
resource "azurerm_service_plan" "main" {
  name                = "${local.project_name}-${var.environment}-plan"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.app_service_config.os_type
  sku_name            = var.app_service_config.sku_name
  tags                = var.common_tags
}

# Linux Web App
resource "azurerm_linux_web_app" "main" {
  name                = "${local.project_name}-${var.environment}-app"
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true
  tags                = var.common_tags

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on                = var.environment == "prod" ? true : false
    http2_enabled            = true
    minimum_tls_version      = "1.2"
    use_32_bit_worker        = var.environment == "prod" ? false : true
    websockets_enabled       = false
    managed_pipeline_mode    = "Integrated"
    virtual_application_code_path = "/"

    application_stack {
      dotnet_version = var.app_service_config.runtime_version
    }

    health_check_path = "/products"
  }

  app_settings = {
    "ASPNETCORE_ENVIRONMENT"                = var.environment == "prod" ? "Production" : "Development"
    "ASPNETCORE_URLS"                       = "http://+:8080"
    "WEBSITES_PORT"                         = "8080"
    "WEBSITE_RUN_FROM_PACKAGE"              = "1"
    "AppConfiguration__ConnectionString"    = var.app_configuration_connection
    "KeyVault__VaultUri"                    = data.azurerm_key_vault.main.vault_uri
    "WEBSITE_ADD_SITENAME_BINDING_IN_APPHOST_CONFIG" = "false"
  }

  connection_string {
    name             = "DefaultConnection"
    type             = "SQLAzure"
    value            = "Server=tcp:${var.sql_server_fqdn},1433;Database=${var.sql_database_name};User ID=sqladmin;Password=${var.sql_admin_password};Encrypt=true;Connection Timeout=30;TrustServerCertificate=False;Authentication=Active Directory Default;"
  }

  depends_on = [azurerm_service_plan.main]
}

# Get Key Vault reference
data "azurerm_key_vault" "main" {
  id = var.key_vault_id
}

# Outputs
output "id" {
  description = "ID of the App Service"
  value       = azurerm_linux_web_app.main.id
}

output "name" {
  description = "Name of the App Service"
  value       = azurerm_linux_web_app.main.name
}

output "default_hostname" {
  description = "Default hostname of the App Service"
  value       = azurerm_linux_web_app.main.default_hostname
}

output "identity_principal_id" {
  description = "Principal ID of the managed identity"
  value       = azurerm_linux_web_app.main.identity[0].principal_id
}

output "service_plan_id" {
  description = "ID of the App Service Plan"
  value       = azurerm_service_plan.main.id
}
