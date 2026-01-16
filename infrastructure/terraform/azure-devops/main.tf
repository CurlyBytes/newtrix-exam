# Azure DevOps Infrastructure Configuration
# Manages Azure Pipelines, variable groups, and service connections

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "~> 0.10"
    }
  }
}

provider "azuredevops" {
  org_service_url       = var.devops_org_url
  personal_access_token = var.devops_pat
}

# Variable group for infrastructure deployment
resource "azuredevops_variable_group" "infrastructure" {
  project_id      = var.project_id
  name            = "Terraform-Infrastructure-${var.environment}"
  description     = "Variables for Terraform infrastructure deployment (${var.environment})"
  allow_access    = true
  
  variable {
    name      = "ENVIRONMENT"
    value     = var.environment
    is_secret = false
  }
  
  variable {
    name      = "TF_VAR_environment"
    value     = var.environment
    is_secret = false
  }
  
  variable {
    name      = "TF_VAR_sql_admin_password"
    value     = var.sql_admin_password
    is_secret = true
  }
  
  variable {
    name      = "TF_VERSION"
    value     = "1.5"
    is_secret = false
  }
  
  variable {
    name      = "TF_ROOT"
    value     = "$(System.DefaultWorkingDirectory)/infrastructure/terraform"
    is_secret = false
  }
}

# Variable group for Azure DevOps settings
resource "azuredevops_variable_group" "devops_settings" {
  project_id      = var.project_id
  name            = "DevOps-Settings"
  description     = "General DevOps settings"
  allow_access    = true
  
  variable {
    name      = "DEVOPS_PROJECT_ID"
    value     = var.project_id
    is_secret = false
  }
  
  variable {
    name      = "BUILD_ARTIFACT_STAGING_DIRECTORY"
    value     = "$(Build.ArtifactStagingDirectory)"
    is_secret = false
  }
  
  variable {
    name      = "BUILD_SOURCE_DIRECTORY"
    value     = "$(Build.SourcesDirectory)"
    is_secret = false
  }
}

# Output the created variable groups
output "infrastructure_variable_group_id" {
  description = "ID of the infrastructure variable group"
  value       = azuredevops_variable_group.infrastructure.id
}

output "devops_settings_variable_group_id" {
  description = "ID of the DevOps settings variable group"
  value       = azuredevops_variable_group.devops_settings.id
}
