# Input variables for Terraform configuration
# Environment-specific values are managed via context.yaml

variable "environment" {
  description = "Environment name (dev, stg, prd)"
  type        = string
  
  validation {
    condition     = contains(["dev", "stg", "prd"], var.environment)
    error_message = "Environment must be one of: dev, stg, prd"
  }
}

variable "sql_admin_password" {
  description = "SQL Server administrator password (provide via TF_VAR_sql_admin_password)"
  type        = string
  sensitive   = true
  
  validation {
    condition     = length(var.sql_admin_password) >= 8
    error_message = "SQL admin password must be at least 8 characters long"
  }
}

