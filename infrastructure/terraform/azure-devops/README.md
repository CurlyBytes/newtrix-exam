# Azure DevOps Infrastructure as Code

Terraform configuration for managing Azure DevOps resources (variable groups, service connections, etc.).

## Purpose

This Terraform configuration automates the creation and management of Azure DevOps infrastructure, including:

- **Variable Groups** - Environment-specific variables for infrastructure deployment
- **Service Connections** - Connections to Azure subscriptions
- **Settings** - General DevOps configuration

## Setup

### Prerequisites

1. **Terraform** - Version 1.0 or later
2. **Azure DevOps Organization** - With admin access
3. **Personal Access Token (PAT)** - From Azure DevOps with `vso.variablegroups_manage` and `vso.serviceendpoint_manage` scopes

### Configuration

Create a `terraform.tfvars` file:

```hcl
devops_org_url       = "https://dev.azure.com/azdorafimfi"
project_id           = "YOUR_PROJECT_ID"
devops_pat           = "YOUR_PERSONAL_ACCESS_TOKEN"
environment          = "dev"
sql_admin_password   = "YourSecurePassword123!"
```

**Or set environment variables:**

```bash
export TF_VAR_devops_org_url="https://dev.azure.com/azdorafimfi"
export TF_VAR_project_id="YOUR_PROJECT_ID"
export TF_VAR_devops_pat="YOUR_PERSONAL_ACCESS_TOKEN"
export TF_VAR_environment="dev"
export TF_VAR_sql_admin_password="YourSecurePassword123!"
```

### Deployment

```bash
# Initialize
terraform init

# Plan
terraform plan

# Apply
terraform apply
```

## Variable Groups Created

### Terraform-Infrastructure-{environment}

Contains infrastructure-specific variables:
- `ENVIRONMENT` - Environment name (dev, staging, prod)
- `TF_VAR_environment` - Terraform variable
- `TF_VAR_sql_admin_password` - SQL admin password (secret)
- `TF_VERSION` - Terraform version to use
- `TF_ROOT` - Root directory for Terraform

### DevOps-Settings

General DevOps configuration:
- `DEVOPS_PROJECT_ID` - Azure DevOps project ID
- `BUILD_ARTIFACT_STAGING_DIRECTORY` - Build artifact directory
- `BUILD_SOURCE_DIRECTORY` - Source directory

## Files

- `main.tf` - Main configuration with variable groups
- `variables.tf` - Input variable definitions
- `terraform.tfvars` - Environment-specific values (Git-ignored)

## Azure DevOps Service Connection

Before running this configuration, you may need to manually create a service connection in Azure DevOps:

1. Go to Project Settings → Service Connections
2. Create a new Azure Resource Manager connection
3. Name it: `Azure-DevOps-Service-Connection`

This connection will be referenced in the pipelines.

## Notes

- Variable groups are created per environment (dev, staging, prod)
- Sensitive values (SQL password, PAT) are marked as secrets
- Variable groups allow access from all pipelines in the project
- PAT should have minimal required permissions
