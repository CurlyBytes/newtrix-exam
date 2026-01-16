# Project Structure Guide

## Complete Directory Structure

```
Netwrix.DevOps.Test/
├── .azure-pipelines/                    # Azure DevOps CI/CD Pipelines
│   ├── build-pipeline.yml              # Main CI pipeline
│   ├── release-pipeline.yml            # Multi-environment deployment pipeline
│   ├── templates/                      # Reusable pipeline templates
│   │   └── test-template.yml          # Test execution template
│   └── README.md                       # Pipeline documentation
│
├── .github/                             # GitHub/Azure DevOps configurations
│   └── copilot-instructions.md         # AI coding agent instructions
│
├── docs/                                # Project documentation
│   ├── README.md                       # Main documentation & setup guide
│   ├── API.md                          # API endpoint reference
│   └── STRUCTURE.md                    # This file
│
├── infrastructure/                      # Infrastructure as Code
│   ├── .gitignore                      # Terraform-specific ignores
│   └── terraform/                      # Terraform configurations
│       ├── main.tf                     # Main infrastructure definition
│       ├── environments/               # Environment-specific configs
│       │   ├── dev/
│       │   │   └── terraform.tfvars   # Dev environment variables
│       │   ├── staging/
│       │   │   └── terraform.tfvars   # Staging environment variables
│       │   └── prod/
│       │       └── terraform.tfvars   # Production environment variables
│       ├── modules/                    # Reusable Terraform modules
│       │   └── monitoring/
│       │       └── main.tf            # Monitoring module
│       └── README.md                   # Terraform documentation
│
├── src/                                 # Source code
│   └── Netwrix.DevOps.Test.Api/        # Main API project
│       ├── Data/                       # Database context
│       │   └── NetwrixDevOpsTestDbContext.cs
│       ├── Models/                     # Domain entities
│       │   └── Product.cs             # Product entity
│       ├── Program.cs                  # Minimal API endpoints & startup
│       ├── Dockerfile                  # Container definition
│       ├── Netwrix.DevOps.Test.Api.csproj
│       ├── appsettings.json           # Local development config
│       └── appsettings.Development.json # Docker environment config
│
├── tests/                               # Test projects
│   └── Netwrix.DevOps.Test.Api.Tests/  # Integration tests
│       ├── ProductApiTests.cs          # API endpoint tests
│       └── Netwrix.DevOps.Test.Api.Tests.csproj
│
├── .dockerignore                        # Docker build exclusions
├── .gitignore                          # Git exclusions (includes Terraform)
├── docker-compose.yml                  # Full stack (API + MSSQL)
├── docker-compose.local.yml            # Database only for local dev
├── Netwrix.DevOps.Test.sln            # Visual Studio solution
└── README.md                           # Project overview & quick start
```

## Directory Purposes

### Root Level
- **Solution file** (`.sln`): Visual Studio solution for all projects
- **Docker Compose files**: Container orchestration for different scenarios
- **Configuration files**: `.gitignore`, `.dockerignore`

### `.azure-pipelines/`
Contains all Azure DevOps pipeline definitions:
- **CI Pipeline**: Builds, tests, and creates artifacts
- **CD Pipeline**: Deploys to Dev → Staging → Production
- **Templates**: Reusable pipeline steps
- Keep pipelines version-controlled with code

### `.github/`
GitHub/Azure DevOps-specific configurations:
- **copilot-instructions.md**: Guidance for AI coding assistants

### `docs/`
Comprehensive project documentation:
- Setup guides
- API references
- Architecture decisions
- Structure overviews

### `infrastructure/`
All Infrastructure as Code (IaC):
- **terraform/**: Azure infrastructure definitions
  - Multi-environment support (dev, staging, prod)
  - Reusable modules for common patterns
  - State management configurations
- Future: Could add ARM templates, Bicep, or other IaC tools

### `src/`
Application source code:
- One project per deployable unit
- Follow .NET conventions
- Minimal API structure (no controllers)

### `tests/`
All test projects:
- Integration tests using `WebApplicationFactory`
- In-memory database for isolated testing
- Mirrors `src/` structure

## File Organization Principles

### 1. **Separation of Concerns**
- Application code (`src/`) separate from tests (`tests/`)
- Infrastructure (`infrastructure/`) separate from application
- CI/CD definitions (`.azure-pipelines/`) at root for easy discovery

### 2. **Environment Configuration**
```
Local Development:
  - appsettings.json (localhost SQL)
  - docker-compose.local.yml

Docker Development:
  - appsettings.Development.json (container SQL)
  - docker-compose.yml

Cloud Environments:
  - infrastructure/terraform/environments/{env}/terraform.tfvars
  - Azure Key Vault for secrets
```

### 3. **Documentation Proximity**
- Code-level: XML comments in source files
- Project-level: `docs/` folder
- Infrastructure-level: `infrastructure/terraform/README.md`
- Pipeline-level: `.azure-pipelines/README.md`

### 4. **Reusability**
- **Terraform modules**: `infrastructure/terraform/modules/`
- **Pipeline templates**: `.azure-pipelines/templates/`
- **Shared code**: Would go in separate projects under `src/`

## Workflow Patterns

### Local Development
```
Developer works in src/Netwrix.DevOps.Test.Api/
  ↓
Starts database: docker-compose -f docker-compose.local.yml up -d
  ↓
Runs API: dotnet run
  ↓
Writes tests in tests/Netwrix.DevOps.Test.Api.Tests/
  ↓
Runs tests: dotnet test
```

### Containerized Development
```
Developer modifies code
  ↓
Builds containers: docker-compose up --build
  ↓
Tests in container environment
  ↓
Pushes to repository
```

### CI/CD Flow
```
Push to repository
  ↓
.azure-pipelines/build-pipeline.yml triggers
  ↓
Build → Test → Publish artifacts → Build Docker image
  ↓
.azure-pipelines/release-pipeline.yml (manual or auto)
  ↓
Deploy Dev → Deploy Staging (approval) → Deploy Prod (approval)
```

### Infrastructure Management
```
Modify infrastructure/terraform/main.tf
  ↓
Update environment configs in environments/{env}/
  ↓
Plan: terraform plan -var-file=environments/dev/terraform.tfvars
  ↓
Apply: terraform apply (or via Azure DevOps pipeline)
  ↓
Infrastructure provisioned in Azure
```

## Adding New Components

### New API Endpoint
1. Add to `src/Netwrix.DevOps.Test.Api/Program.cs`
2. Add model to `Models/` if needed
3. Update DbContext in `Data/` if database changes
4. Add tests to `tests/.../ProductApiTests.cs` (or new test file)
5. Update `docs/API.md`

### New Project/Service
```
src/
├── Netwrix.DevOps.Test.Api/           # Existing
└── Netwrix.DevOps.Test.Worker/        # New background service
    └── Netwrix.DevOps.Test.Worker.csproj

tests/
├── Netwrix.DevOps.Test.Api.Tests/     # Existing
└── Netwrix.DevOps.Test.Worker.Tests/  # New tests
    └── Netwrix.DevOps.Test.Worker.Tests.csproj
```

### New Infrastructure Component
```
infrastructure/terraform/modules/
├── monitoring/                         # Existing
└── storage/                           # New module
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
```

Then reference in `infrastructure/terraform/main.tf`:
```hcl
module "storage" {
  source = "./modules/storage"
  # ... parameters
}
```

### New Pipeline Template
```
.azure-pipelines/templates/
├── test-template.yml                  # Existing
└── security-scan-template.yml         # New template
```

Then use in `build-pipeline.yml`:
```yaml
- template: templates/security-scan-template.yml
```

## Best Practices

### ✅ Do
- Keep related files together (e.g., model + tests)
- Use meaningful, hierarchical folder names
- Document structure changes in this file
- Keep configuration files at appropriate levels
- Use `.gitignore` to exclude generated files

### ❌ Don't
- Mix source and build artifacts
- Commit secrets or credentials
- Nest projects too deeply (max 2-3 levels)
- Duplicate code - create shared modules instead
- Put infrastructure code in `src/`

## Quick Reference

### Build & Run
```bash
dotnet build                           # Build solution
dotnet test                            # Run all tests
dotnet run --project src/Netwrix.DevOps.Test.Api  # Run API
```

### Docker
```bash
docker-compose up                      # Full stack
docker-compose -f docker-compose.local.yml up  # DB only
```

### Terraform
```bash
cd infrastructure/terraform
terraform init                         # Initialize
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

### Azure DevOps
```bash
az pipelines run --name "Build"        # Trigger build
az pipelines runs list                 # List runs
```

## Version History

- **v1.0** (2026-01-16): Initial structure with API, tests, Docker, Terraform, and pipelines
