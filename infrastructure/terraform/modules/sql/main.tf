# SQL Module - SQL Server and SQL Database with DTU pricing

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

variable "sql_admin_password" {
  description = "SQL Server administrator password"
  type        = string
  sensitive   = true
}

variable "sql_database_config" {
  description = "SQL database configuration"
  type        = object({
    sku                         = string
    max_size_gb                 = number
    auto_pause_delay_in_minutes = number
  })
}

variable "key_vault_id" {
  description = "ID of the Key Vault"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}

locals {
  project_name = "netwrix-devops-test"
}

# SQL Server
resource "azurerm_mssql_server" "main" {
  name                         = "${local.project_name}-${var.environment}-sql"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  version                      = "12.0"
  administrator_login          = "sqladmin"
  administrator_login_password = var.sql_admin_password
  minimum_tls_version          = "1.2"
  tags                         = var.common_tags
}

# SQL Database with DTU pricing
resource "azurerm_mssql_database" "main" {
  name           = "NetwrixDevOpsTestDb"
  server_id      = azurerm_mssql_server.main.id
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  max_size_gb    = var.sql_database_config.max_size_gb
  sku_name       = var.sql_database_config.sku
  zone_redundant = var.environment == "prod" ? true : false
  tags           = var.common_tags

  lifecycle {
    ignore_changes = [
      tags,
    ]
  }
}

# SQL Firewall Rule - Allow Azure Services
resource "azurerm_mssql_firewall_rule" "azure_services" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.main.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# SQL Firewall Rule - Allow local development (optional)
resource "azurerm_mssql_firewall_rule" "allow_local" {
  count            = var.environment == "dev" ? 1 : 0
  name             = "AllowLocalDevelopment"
  server_id        = azurerm_mssql_server.main.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255"
}

# Outputs
output "server_id" {
  description = "ID of the SQL Server"
  value       = azurerm_mssql_server.main.id
}

output "server_fqdn" {
  description = "Fully qualified domain name of SQL Server"
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
}

output "database_id" {
  description = "ID of the SQL Database"
  value       = azurerm_mssql_database.main.id
}

output "database_name" {
  description = "Name of the SQL Database"
  value       = azurerm_mssql_database.main.name
}
