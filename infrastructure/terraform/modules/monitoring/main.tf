# Example reusable Terraform module for common infrastructure components
# This demonstrates how to create reusable modules for your infrastructure

variable "name" {
  description = "Name of the monitoring resources"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "retention_days" {
  description = "Log retention in days"
  type        = number
  default     = 30
}

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.name}-logs"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "monitoring"
  }
}

# Application Insights
resource "azurerm_application_insights" "this" {
  name                = "${var.name}-ai"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "monitoring"
  }
}

# Outputs
output "workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = azurerm_log_analytics_workspace.this.id
}

output "instrumentation_key" {
  description = "Application Insights instrumentation key"
  value       = azurerm_application_insights.this.instrumentation_key
  sensitive   = true
}

output "connection_string" {
  description = "Application Insights connection string"
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}
