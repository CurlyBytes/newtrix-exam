# App Configuration Module - Azure App Configuration for application settings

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

variable "app_config_settings" {
  description = "App configuration settings"
  type        = object({
    aspnetcore_environment = string
    aspnetcore_urls        = string
  })
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}

locals {
  project_name = "netwrix-devops-test"
}

# App Configuration Store
resource "azurerm_app_configuration" "main" {
  name                       = "${replace(local.project_name, "-", "")}${var.environment}config"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  sku                        = "standard"
  local_auth_enabled         = true
  public_network_access      = "Enabled"
  purge_on_delete            = false
  soft_delete_retention_days = 7
  tags                       = var.common_tags
}

# Configuration Entry - ASPNETCORE_ENVIRONMENT
resource "azurerm_app_configuration_key" "aspnetcore_environment" {
  configuration_store_id = azurerm_app_configuration.main.id
  key                    = "ASPNETCORE_ENVIRONMENT"
  value                  = var.app_config_settings.aspnetcore_environment
  label                  = "default"
}

# Configuration Entry - ASPNETCORE_URLS
resource "azurerm_app_configuration_key" "aspnetcore_urls" {
  configuration_store_id = azurerm_app_configuration.main.id
  key                    = "ASPNETCORE_URLS"
  value                  = var.app_config_settings.aspnetcore_urls
  label                  = "default"
}

# Get the primary connection string
resource "azurerm_app_configuration_key" "connection_string" {
  configuration_store_id = azurerm_app_configuration.main.id
  key                    = "AppConfiguration__ConnectionString"
  value                  = azurerm_app_configuration.main.primary_read_key[0].connection_string
  label                  = "default"
  content_type           = "application/json"
}

# Outputs
output "id" {
  description = "ID of the App Configuration Store"
  value       = azurerm_app_configuration.main.id
}

output "name" {
  description = "Name of the App Configuration Store"
  value       = azurerm_app_configuration.main.name
}

output "endpoint" {
  description = "Endpoint of the App Configuration Store"
  value       = azurerm_app_configuration.main.endpoint
}

output "primary_read_key" {
  description = "Primary read key for the App Configuration Store"
  value       = azurerm_app_configuration.main.primary_read_key[0].connection_string
  sensitive   = true
}

output "connection_string" {
  description = "Connection string for the App Configuration Store"
  value       = azurerm_app_configuration.main.primary_read_key[0].connection_string
  sensitive   = true
}
