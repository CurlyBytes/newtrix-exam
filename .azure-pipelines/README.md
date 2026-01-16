# Azure DevOps Pipelines Documentation

Unified CI/CD pipelines for Netwrix.DevOps.Test - handling both application and infrastructure deployment.

## Quick Overview

Two unified pipelines orchestrate the entire workflow:

1. **Build-Pipeline** (`build-pipeline.yml`) - Builds app, validates and plans infrastructure
2. **Release-Pipeline** (`release-pipeline.yml`) - Deploys infrastructure and application to all environments

## Pipeline Files

### build-pipeline.yml
Main CI pipeline that:
- **Trigger**: Pushes to `main` and `develop` branches, changes to `src/**`, `tests/**`, `infrastructure/terraform/**`, `.azure-pipelines/**`
- **Stages**:
  1. Build & Test Application (compile, test, publish)
  2. Build Docker Image (creates container images)
  3. Terraform Validate (syntax and format checks)
  4. Terraform Plan Dev (creates dev environment plan)
  5. Terraform Plan Staging (creates staging environment plan)
  6. Terraform Plan Prod (creates production environment plan)
- **Artifacts**: `drop` (app package), `tfplan-dev`, `tfplan-staging`, `tfplan-prod`

### release-pipeline.yml
Unified CD pipeline for multi-environment deployment:
- **Trigger**: Automatically triggered by Build-Pipeline completion on `main` branch
- **Deployment Flow**:
  1. Development: Deploy Infrastructure → Deploy App
  2. Staging: Deploy Infrastructure → Deploy App (with approval)
  3. Production: Deploy Infrastructure → Deploy App (with approval + smoke tests)
- **Uses**: Azure App Service for hosting, Terraform for infrastructure
- **Task**: Uses `AzureRmWebAppDeployment@4` for enhanced deployment capabilities

### templates/test-template.yml
Reusable template for running tests with code coverage.

## Pipeline Consolidation Summary

### What Changed
Consolidated 4 separate pipelines into 2 unified pipelines:

**Before:**
- `build-pipeline.yml` - Application build only
- `build-terraform.yml` - Terraform validation and planning
- `release-pipeline.yml` - Application deployment only
- `release-terraform.yml` - Terraform deployment only

**After:**
- `build-pipeline.yml` - Application build + Terraform validation/planning
- `release-pipeline.yml` - Infrastructure deployment + Application deployment

### Key Benefits

1. **Simplified Management** - 2 pipelines instead of 4
2. **Coordinated Deployments** - Infrastructure deployed before application
3. **Single Trigger** - One commit triggers both app and infrastructure validation
4. **Better Task Support** - `AzureRmWebAppDeployment@4` offers improved error handling and deployment options
5. **Reduced Complexity** - Single build produces all necessary artifacts

## Pipeline Architecture

### Build Pipeline Flow
```
Push to main/develop
    ↓
Build & Test Application
    ├─ Restore NuGet dependencies
    ├─ Build solution (Release)
    ├─ Run unit and integration tests
    └─ Publish application package
    ↓
Build Docker Image (main only)
    └─ Build and tag Docker images
    ↓
Terraform Validate
    ├─ Initialize Terraform
    ├─ Validate syntax
    └─ Check formatting
    ↓
Terraform Plan (Dev, Staging, Prod)
    ├─ Plan Dev infrastructure
    ├─ Plan Staging infrastructure
    └─ Plan Prod infrastructure
    ↓
Publish Artifacts
    └─ drop, tfplan-dev, tfplan-staging, tfplan-prod
```

### Release Pipeline Flow
```
Build Pipeline Completes
    ↓
Deploy to Development
    ├─ Deploy Infrastructure (Terraform apply)
    └─ Deploy Application (App Service)
    ↓
[Manual Approval]
    ↓
Deploy to Staging
    ├─ Deploy Infrastructure
    └─ Deploy Application
    ↓
[Manual Approval]
    ↓
Deploy to Production
    ├─ Deploy Infrastructure
    ├─ Deploy Application
    └─ Run Smoke Tests (/products endpoint)
```

## Build Pipeline Details

### Stages

#### Build Stage
- Install .NET SDK 10.x
- Restore NuGet dependencies
- Build solution (Release configuration)
- Run unit and integration tests
- Publish application as artifacts

**Artifacts**: `drop` (application package)

#### Docker Stage
- Build Docker image with BuildId and latest tags
- Condition: Only runs on `main` branch

#### TerraformValidate Stage
- Install Terraform 1.5
- Initialize Terraform
- Validate configuration syntax
- Check formatting compliance

#### TerraformPlan_Dev/Staging/Prod Stages
- Install Terraform
- Initialize Terraform
- Run `terraform plan` for environment
- Publish plan artifact (`tfplan-{env}`)

**Variable Groups**: 
- `Terraform-Infrastructure-dev`
- `Terraform-Infrastructure-staging`
- `Terraform-Infrastructure-prod`

## Release Pipeline Details

### Stages

#### DeployInfrastructure{Env}
- Download Terraform plan artifact
- Apply Terraform plan to environment
- Create/update infrastructure resources

#### DeployApp{Env}
- Download application artifacts
- Deploy to Azure App Service using `AzureRmWebAppDeployment@4`
- Set runtime to DOTNETCORE|10.0

#### DeployAppProduction (Additional)
- Includes smoke test: Verifies `/products` endpoint returns HTTP 200
- Fails deployment if endpoint unreachable

## Setup Instructions

### 1. Create Service Connections
In Azure DevOps:
- Go to Project Settings → Service connections
- Create "Azure Resource Manager" connection
- Name: `Azure-DevOps-Service-Connection`
- Scope: Subscription-level
- Grant access to all pipelines

### 2. Create Environments
In Azure DevOps Pipelines → Environments:
- Create: `development`
- Create: `staging` (add manual approval gate)
- Create: `production` (add manual approval gate)

### 3. Create Variable Groups
In Azure DevOps Project Settings → Pipelines → Library:

**Terraform-Infrastructure-dev**:
```yaml
ENVIRONMENT: dev
TF_VAR_environment: dev
TF_VAR_sql_admin_password: [SECRET]
TF_VERSION: 1.5
TF_ROOT: $(System.DefaultWorkingDirectory)/infrastructure/terraform
```

**Terraform-Infrastructure-staging**:
```yaml
ENVIRONMENT: staging
TF_VAR_environment: staging
TF_VAR_sql_admin_password: [SECRET]
TF_VERSION: 1.5
TF_ROOT: $(System.DefaultWorkingDirectory)/infrastructure/terraform
```

**Terraform-Infrastructure-prod**:
```yaml
ENVIRONMENT: prod
TF_VAR_environment: prod
TF_VAR_sql_admin_password: [SECRET]
TF_VERSION: 1.5
TF_ROOT: $(System.DefaultWorkingDirectory)/infrastructure/terraform
```

### 4. Set Up Pipelines in Azure DevOps
1. Go to Pipelines → New Pipeline
2. Select Azure Repos Git
3. Select your repository
4. Choose "Existing Azure Pipelines YAML file"
5. Path: `.azure-pipelines/build-pipeline.yml` → Save
6. Repeat for Release Pipeline with `.azure-pipelines/release-pipeline.yml`

## Pipeline Variables Reference

### build-pipeline.yml
| Variable | Description | Default |
|----------|-------------|---------|
| buildConfiguration | Build configuration | Release |
| dotnetVersion | .NET SDK version | 10.x |
| vmImageName | Build agent image | ubuntu-latest |
| TF_VERSION | Terraform version | 1.5 |
| TF_ROOT | Terraform directory | infrastructure/terraform |

### release-pipeline.yml
| Variable | Description | Source |
|----------|-------------|--------|
| ENVIRONMENT | Target environment | Variable Group |
| TF_VAR_environment | Environment for Terraform | Variable Group |
| TF_VAR_sql_admin_password | SQL admin password | Variable Group (Secret) |
| appServiceName | App Service base name | release-pipeline.yml |

## Environment Approval Gates

### Staging Environment
- Configure manual approval in Environments → staging → Approvals and checks
- Approvers: QA team, staging coordinators

### Production Environment
- Configure manual approval in Environments → production → Approvals and checks
- Optional: Add branch control (only `main` branch)
- Approvers: Senior engineers, release managers

## Testing Plan

### Test Build Pipeline
```bash
# Create test branch and trigger build
git checkout -b test/pipeline
echo "# Test" >> README.md
git add README.md
git commit -m "test: Trigger build pipeline"
git push origin test/pipeline
```

**Expected Results**:
- Build and Test stage completes ✓
- Docker stage runs (if on main) ✓
- Terraform Validate completes ✓
- Terraform Plan stages complete for all environments ✓
- All artifacts published ✓

### Test Release Pipeline
1. Merge test branch to main (or manually queue release)
2. Release pipeline triggers automatically
3. Dev deployment completes automatically
4. Approve for Staging deployment
5. Staging deployment completes
6. Approve for Production deployment
7. Production deployment completes with smoke tests

### Verify Deployment
```bash
# Check endpoints
curl https://netwrix-devops-test-api-dev.azurewebsites.net/products
curl https://netwrix-devops-test-api-stg.azurewebsites.net/products
curl https://netwrix-devops-test-api-prd.azurewebsites.net/products
```

## Troubleshooting

### Build Pipeline Issues

**Terraform Validation Fails**
- Check: Terraform syntax in `.tf` files
- Solution: Run `terraform fmt` and `terraform validate` locally

**Terraform Plan Fails**
- Check: Variable group configuration
- Check: context.yaml syntax
- Solution: Verify environment-specific settings in `context.yaml`

**.NET Build Fails**
- Check: Compilation errors in source code
- Solution: Fix code issues, verify SDK version

### Release Pipeline Issues

**Terraform Apply Fails**
- Check: Service connection permissions
- Check: Azure subscription quotas
- Solution: Review Terraform plan output, check Azure Portal

**App Deployment Fails**
- Check: App Service exists and is running
- Check: Artifact path is correct
- Check: Runtime stack matches (.NET 10)
- Solution: Verify infrastructure deployed successfully

**Smoke Test Fails**
- Check: App Service is running
- Check: Application started successfully
- Solution: Check App Service logs, review application configuration

### Viewing Logs
- Build Pipeline: Pipelines → Recent runs → Select run → Expand stage/job
- Release Pipeline: Pipelines → Recent runs (Release-Pipeline) → Select run
- Terraform Output: Expand "Terraform Apply" task in logs
- App Logs: Azure Portal → App Service → Log stream

## Best Practices

### Code Changes
1. Test locally before pushing
2. Use feature branches and pull requests
3. Review Terraform plan output before merging
4. Keep application and infrastructure synchronized

### Infrastructure Changes
1. Test in Dev environment first
2. Review Terraform plan artifacts before staging/prod approvals
3. Use descriptive commit messages
4. Keep context.yaml in sync with needs

### Deployment Safety
1. Always review plan artifacts before approvals
2. Monitor application logs after deployment
3. Have rollback plan for production
4. Test smoke tests in dev/staging first

### Variable Management
1. Use variable groups for environment-specific values
2. Mark secrets as secret in variable groups
3. Rotate SQL passwords regularly
4. Never commit secrets to source control

## Rollback Plan

If issues occur, restore the old pipelines:

```bash
# Restore old pipeline files (if needed)
git checkout HEAD~1 -- .azure-pipelines/
git commit -m "Rollback: Restore previous pipelines"
git push origin main
```

## Adding New Environments

1. Update `context.yaml` with new environment definition
2. Create variable group: `Terraform-Infrastructure-{env}`
3. Add Terraform Plan stage to build-pipeline.yml
4. Add Deploy Infrastructure & Deploy App stages to release-pipeline.yml
5. Create environment in Azure DevOps with approval gates if needed
6. Configure variable group access in pipeline

## Monitoring & Alerting

### Application Insights
Monitor application performance and errors:
- Azure Portal → Application Insights → Performance
- Custom metrics for pipeline deployments

### Pipeline Notifications
Set up notifications in Azure DevOps:
- Pipeline completion notifications
- Approval request notifications
- Deployment failure notifications

## Additional Resources

- [Build Pipeline Configuration](./build-pipeline.yml) - View the build configuration
- [Release Pipeline Configuration](./release-pipeline.yml) - View the release configuration
- [Test Template](./templates/test-template.yml) - Reusable test template
- [Infrastructure Code](../infrastructure/terraform/) - Terraform configurations
- [Application Code](../src/Netwrix.DevOps.Test.Api/) - .NET application
- [Azure Pipelines Documentation](https://docs.microsoft.com/azure/devops/pipelines)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm)

## Quick Reference

### Pipeline Names
- Build: `Build-Pipeline`
- Release: `Release-Pipeline`

### Key Paths
- Application: `src/Netwrix.DevOps.Test.Api/`
- Tests: `tests/Netwrix.DevOps.Test.Api.Tests/`
- Infrastructure: `infrastructure/terraform/`
- Pipelines: `.azure-pipelines/`

### Artifact Names
- `drop` - Application package
- `tfplan-dev` - Dev environment plan
- `tfplan-staging` - Staging environment plan
- `tfplan-prod` - Production environment plan
