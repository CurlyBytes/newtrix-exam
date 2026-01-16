# Output values from the Terraform configuration
# Used for referencing resources in other systems

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.main.id
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = module.app_service.default_hostname
}

output "app_service_url" {
  description = "URL of the App Service"
  value       = "https://${module.app_service.default_hostname}"
}

output "app_service_id" {
  description = "ID of the App Service"
  value       = module.app_service.app_service_id
}

output "sql_database_id" {
  description = "ID of the SQL Database"
  value       = module.sql.database_id
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of SQL Server"
  value       = module.sql.server_fqdn
}

output "sql_server_id" {
  description = "ID of SQL Server"
  value       = module.sql.server_id
}

output "app_configuration_endpoint" {
  description = "Endpoint of App Configuration"
  value       = module.app_configuration.endpoint
}

output "app_configuration_id" {
  description = "ID of App Configuration"
  value       = module.app_configuration.id
}

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = module.key_vault.vault_id
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = module.key_vault.vault_uri
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = module.key_vault.vault_name
}

output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = module.networking.vnet_id
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = module.networking.vnet_name
}

output "app_service_subnet_id" {
  description = "ID of the App Service subnet"
  value       = module.networking.app_service_subnet_id
}

output "database_subnet_id" {
  description = "ID of the Database subnet"
  value       = module.networking.database_subnet_id
}

output "environment" {
  description = "Deployed environment"
  value       = local.environment
}

output "location" {
  description = "Azure region where resources are deployed"
  value       = local.location
}
