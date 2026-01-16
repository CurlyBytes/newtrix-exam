# Netwrix.DevOps.Test - Terraform Infrastructure

Complete infrastructure-as-code for deploying the Netwrix.DevOps.Test application to Azure.

## Quick Start

### Prerequisites
- Terraform >= 1.0
- Azure CLI  
- Azure subscription with Contributor access

### Deploy in 3 Steps
```bash
# 1. Login and configure Azure (fetches backend config automatically)
./scripts/azure-login.sh

# 2. Set environment
export TF_VAR_environment="dev"  # or stg, prd
export TF_VAR_sql_admin_password="YourSecurePassword123!"

# 3. Deploy
terraform init
terraform apply
```

## Architecture

```
Resource Group
 ├─ Virtual Network (10.0.0.0/16)
 │   ├─ App Service Subnet (10.0.1.0/24)
 │   └─ Database Subnet (10.0.2.0/24)
 ├─ App Service + Plan (.NET 10)
 ├─ SQL Server + Database
 ├─ App Configuration Service
 └─ Key Vault (secrets management)
```

## Environments

| Environment | App Service | SQL DB | Monthly Cost | Use Case |
|-------------|-------------|--------|--------------|----------|
| **dev**     | B1          | Basic  | ~$18         | Development & testing |
| **stg**     | B2          | S0     | ~$41         | Pre-production validation |
| **prd**     | P1v2        | S2     | ~$146        | Production workloads |

## Configuration

### context.yaml
Central configuration for all environments:

```yaml
environments:
  dev:
    app_service: { sku_name: B1 }
    sql_database: { sku: Basic, max_size_gb: 2 }
  stg:
    app_service: { sku_name: B2 }
    sql_database: { sku: S0, max_size_gb: 10 }
  prd:
    app_service: { sku_name: P1v2 }
    sql_database: { sku: S2, max_size_gb: 100 }
```

### Required Variables
- `TF_VAR_environment`: dev|stg|prd
- `TF_VAR_sql_admin_password`: Min 8 characters

### Resource Tags
All resources automatically tagged with:
- `project`: netwrix-devops-test
- `environment`: dev|stg|prd
- `managed_by`: terraform
- `terraform`: true

## Commands

```bash
# Format & validate
terraform fmt -recursive
terraform validate

# Preview changes
terraform plan -var="environment=dev"

# Apply changes
terraform apply -var="environment=dev"

# Show outputs
terraform output

# Destroy
terraform destroy -var="environment=dev"
```

## CI/CD Pipeline

Automated deployment via Azure Pipelines:
1. **Build**: Validates infrastructure, creates plans for all environments
2. **Release**: Applies infrastructure, then deploys application

Pipelines located in `.azure-pipelines/` directory.

## State Management

### Local State (Default)
State stored in `terraform.tfstate` file.

### Remote State (Recommended)
Use Azure Storage backend for team collaboration:

```bash
# 1. Run login script (creates backend automatically)
./scripts/azure-login.sh

# 2. Uncomment backend block in main.tf
# 3. Migrate state
terraform init -migrate-state
```

## Modules

- **networking**: VNet with App Service and Database subnets
- **key_vault**: Secrets management (SQL passwords, connection strings)
- **sql**: SQL Server + Database with auto-pause (dev only)
- **app_configuration**: Centralized app settings
- **app_service**: .NET 10 Linux web app with managed identity

## Outputs

```bash
app_service_url           # https://netwrix-devops-test-api-dev.azurewebsites.net
sql_server_fqdn           # netwrix-sql-dev.database.windows.net
key_vault_uri             # https://netwrix-kv-dev.vault.azure.net/
app_configuration_endpoint # https://netwrix-appconfig-dev.azconfig.io
```

## Troubleshooting

**SQL password error**
```bash
export TF_VAR_sql_admin_password="ValidPassword123!"
```

**State lock error**
```bash
terraform force-unlock <LOCK_ID>
```

**Module not found**
```bash
terraform init
```

**Debug mode**
```bash
export TF_LOG=DEBUG
terraform apply
```

## Security Best Practices

✅ Secrets in Key Vault  
✅ Managed identities for authentication  
✅ RBAC enabled (stg/prd)  
✅ VNet integration  
✅ SQL firewall rules  

## File Structure

```
infrastructure/terraform/
├── context.yaml          # Environment configuration
├── main.tf               # Main orchestration
├── variables.tf          # Input variables
├── locals.tf             # Calculated values
├── outputs.tf            # Output definitions
├── modules/              # Reusable modules
│   ├── networking/
│   ├── key_vault/
│   ├── sql/
│   ├── app_configuration/
│   └── app_service/
└── scripts/
    └── azure-login.sh    # Azure setup script
```

## For-Each Patterns and Usage

### Map-Based Environment Access

Environments are now defined as a **map with environment names as keys**:

```yaml
environments:
  dev:
    location: eastus
    resource_group_name: rg-netwrix-devops-test
    app_service_sku: b1
    sql_sku: s1
    key_vault_sku: standard
    ...
  
  stg:
    location: eastus
    ...
  
  prd:
    location: eastus
    ...
```

### Locals with Map-Based Access

The updated `locals.tf` provides direct map access:

```terraform
locals {
  # Direct reference to environments map
  environments = local.context_config.environments
  
  # Current environment configuration
  current_env = local.environments[var.environment]
  
  # SKU Tier lookups (explicit resolution)
  sql_sku_tier = local.context_config.sql_sku_tiers[local.current_env.sql_sku]
  app_service_sku_tier = local.context_config.app_service_sku_tiers[local.current_env.app_service_sku]
  key_vault_sku_tier = local.context_config.key_vault_sku_tiers[local.current_env.key_vault_sku]
}
```

### Single Environment Deployment (Current)

Deploy a single environment by passing `var.environment`:

```bash
terraform apply -var="environment=dev"
terraform apply -var="environment=stg"
terraform apply -var="environment=prd"
```

**In main.tf:**
```terraform
resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = local.location
  tags     = local.common_tags
}

module "sql_database" {
  source = "./modules/sql"
  
  sql_database_config = local.sql_database
  # Automatically uses the SKU tier for the specified environment
}
```

### Multi-Environment with for_each (Recommended)

Deploy all environments in a single run using for_each:

```terraform
# For each environment defined in context.yaml
resource "azurerm_resource_group" "all_envs" {
  for_each = local.environments
  
  name     = "${each.value.resource_group_name}-${each.key}"
  location = each.value.location
  tags = merge(
    local.context_config.defaults.tags,
    each.value.tags,
    { environment = each.key }
  )
}

module "sql_database" {
  for_each = local.environments
  
  source = "./modules/sql"
  
  environment = each.key
  location    = each.value.location
  resource_group_name = azurerm_resource_group.all_envs[each.key].name
  
  # Explicit SKU tier lookup
  sql_sku_name = local.context_config.sql_sku_tiers[each.value.sql_sku].sku_name
  sql_max_size_gb = local.context_config.sql_sku_tiers[each.value.sql_sku].max_size_gb
  
  depends_on = [azurerm_resource_group.all_envs]
}

module "app_service" {
  for_each = local.environments
  
  source = "./modules/app_service"
  
  environment = each.key
  location    = each.value.location
  resource_group_name = azurerm_resource_group.all_envs[each.key].name
  
  # Explicit SKU tier lookup
  app_sku_name = local.context_config.app_service_sku_tiers[each.value.app_service_sku].sku_name
  app_sku_tier = local.context_config.app_service_sku_tiers[each.value.app_service_sku].tier
  
  depends_on = [azurerm_resource_group.all_envs]
}
```

### Conditional Resources by Environment

Deploy different resources based on environment:

```terraform
resource "azurerm_key_vault" "premium" {
  for_each = {
    for env_key, env_val in local.environments :
    env_key => env_val
    if local.context_config.key_vault_sku_tiers[env_val.key_vault_sku].sku_name == "premium"
  }
  
  name                = "kv-${each.key}-${data.azurerm_client_config.current.subscription_id}"
  location            = each.value.location
  resource_group_name = azurerm_resource_group.all_envs[each.key].name
  sku_name            = "Premium"
  
  # Only created for production environments
}
```

### Migration Guide

To update your existing `main.tf` to use for_each:

#### Step 1: Update Module Calls

**Before (Single Environment):**
```terraform
module "sql_database" {
  source = "./modules/sql"
  
  environment = local.environment
  location    = local.location
  resource_group_name = azurerm_resource_group.main.name
}
```

**After (Multi-Environment):**
```terraform
module "sql_database" {
  for_each = local.environments
  
  source = "./modules/sql"
  
  environment = each.key
  location    = each.value.location
  resource_group_name = azurerm_resource_group.all_envs[each.key].name
  
  sql_sku_name = local.context_config.sql_sku_tiers[each.value.sql_sku].sku_name
  sql_max_size_gb = local.context_config.sql_sku_tiers[each.value.sql_sku].max_size_gb
}
```

#### Step 2: Update Outputs

**Before (Single Environment):**
```terraform
output "sql_server_fqdn" {
  value = module.sql_database.server_fqdn
}
```

**After (Multi-Environment):**
```terraform
output "sql_server_fqdn" {
  value = {
    for env_key, env in local.environments :
    env_key => module.sql_database[env_key].server_fqdn
  }
}
```

#### Step 3: Update Data References

**Before:**
```terraform
depends_on = [azurerm_resource_group.main]
```

**After:**
```terraform
depends_on = [azurerm_resource_group.all_envs]
```

### SKU Tier Definition

#### SQL SKU Tiers

```yaml
sql_sku_tiers:
  s1:
    sku_name: S1
    max_size_gb: 2
    description: "Small - Development"
  
  s2:
    sku_name: S2
    max_size_gb: 10
    description: "Standard - Staging"
  
  p1v1:
    sku_name: P1v1
    max_size_gb: 100
    description: "Premium - Production"
```

#### App Service SKU Tiers

```yaml
app_service_sku_tiers:
  b1:
    sku_name: B1
    tier: Basic
    description: "Basic - Development"
  
  b2:
    sku_name: B2
    tier: Basic
    description: "Standard - Staging"
  
  p1v2:
    sku_name: P1v2
    tier: PremiumV2
    description: "Premium V2 - Production"
```

#### Key Vault SKU Tiers

```yaml
key_vault_sku_tiers:
  standard:
    sku_name: standard
    description: "Standard - Dev/Stg"
  
  premium:
    sku_name: premium
    description: "Premium - Production"
```

### Multi-Environment Deployment Commands

#### Single Environment Deployment
```bash
# Deploy only dev
cd infrastructure/terraform
terraform apply -var="environment=dev"

# Deploy only production
terraform apply -var="environment=prd"
```

#### Multi-Environment Deployment (with for_each)
```bash
# Deploy all environments at once
terraform apply

# Plan changes for all environments
terraform plan -out=tfplan

# Apply specific environment
terraform apply -target='module.sql_database["dev"]'
```

#### Inspecting Configuration
```bash
# View current environment map
terraform console
> local.environments
> local.sql_sku_tier
```

### Advantages of Map-Based Structure

1. **Intuitive Keys**: Environment names (dev/stg/prd) instead of array indices
2. **Reusable SKU Tiers**: Define once, reference many times
3. **for_each Support**: Deploy all environments in single run
4. **Flexible**: Can use either single-env or multi-env patterns
5. **Maintainable**: All configuration centralized in context.yaml
6. **Scalable**: Easy to add new environments or SKU tiers
7. **Type-Safe**: Explicit lookups prevent typos

### Example: Deploying All Environments

```bash
# 1. Plan changes for all environments
terraform plan

# 2. Review the plan (should create dev, stg, prd resources)

# 3. Apply all environments
terraform apply

# 4. Verify all resources created
terraform state list | grep azurerm_resource_group
# azurerm_resource_group.all_envs["dev"]
# azurerm_resource_group.all_envs["stg"]
# azurerm_resource_group.all_envs["prd"]
```

### Troubleshooting

#### Error: Cannot index null
Check that `local.context_config` is loading correctly:
```bash
terraform console
> yamldecode(file("${path.module}/context.yaml"))
```

#### for_each key issues
When using for_each, remember:
- Key in the loop must be unique (use environment name)
- Reference in modules/resources uses `each.key` and `each.value`
- Outputs become maps: `output["dev"]`, `output["stg"]`, `output["prd"]`

## Maintenance

### Update Infrastructure
1. Modify `context.yaml` or `.tf` files
2. Run `terraform plan` to review changes
3. Run `terraform apply` to apply changes

### Upgrade Providers
```bash
terraform init -upgrade
terraform plan
terraform apply
```

---

**Version**: 2.0  
**Last Updated**: January 2026  
**Terraform**: >= 1.0  
**Azure Provider**: ~> 4.0
