# Netwrix.DevOps.Test

Production-ready .NET 10 minimal API with SQL Server, Docker, Terraform infrastructure, and Azure DevOps CI/CD.

**Status**: ✅ Production Ready | **Version**: 2.0 | **Last Updated**: January 2026

---

## Quick Start (Choose One)

### Option 1: Docker Compose (Recommended)
```bash
git clone <repo-url> && cd Cocoy
docker compose up --build
# API at http://localhost:5000/openapi/v1.json
```

### Option 2: Make Commands
```bash
make help          # See all commands
make run           # Full stack
make test          # Run tests
make watch         # Dev with hot reload
```

### Option 3: Local Development (Requires .NET 10)
```bash
docker compose up mssql
cd src/Netwrix.DevOps.Test.Api && dotnet run
```

---

## Architecture

**Technology Stack**
- .NET 10 Minimal API | SQL Server 2022 | Entity Framework Core 10
- xUnit Testing | Docker & Compose | Terraform 1.0+ | Azure Pipelines

**Infrastructure**
```
Azure Resource Group
├─ Virtual Network (10.0.0.0/16)
├─ App Service (Docker)
├─ SQL Server + Database
├─ Key Vault
└─ App Configuration
```

**System Architecture Diagram**

![Architecture Diagram](docs/eraser/diagram-export.png)

See [docs/eraser/architecture.md](docs/eraser/architecture.md) for detailed architecture notes.

---

## Core Features

### Endpoints (All in Program.cs)
```bash
# Get all
curl http://localhost:5000/products

# Get one
curl http://localhost:5000/products/1

# Create
curl -X POST http://localhost:5000/products \
  -H "Content-Type: application/json" \
  -d '{"name":"Widget","price":9.99}'

# Update
curl -X PUT http://localhost:5000/products/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"Updated","price":19.99}'

# Delete
curl -X DELETE http://localhost:5000/products/1
```

### Database
- **DbContext**: NetwrixDevOpsTestDbContext
- **Entity**: Product (Name, Description, Price, Stock)
- **Init**: EnsureCreated() on startup

### Docker
```bash
docker compose up              # Production
docker compose up mssql        # Database only
docker compose -f docker-compose.yml -f docker-compose.dev.yml up mssql watch  # Dev
```

---

## Project Structure

```
Cocoy/
├── README.md                          # ← You are here
├── src/Netwrix.DevOps.Test.Api/
│   ├── Program.cs                     # Endpoints
│   ├── Data/NetwrixDevOpsTestDbContext.cs
│   ├── Models/Product.cs
│   └── appsettings.json
├── tests/Netwrix.DevOps.Test.Api.Tests/
│   └── ProductApiTests.cs
├── infrastructure/
│   ├── terraform/                     # Azure infrastructure
│   │   ├── context.yaml               # Environment config
│   │   ├── main.tf, variables.tf, locals.tf, outputs.tf
│   │   ├── modules/                   # networking, sql, key_vault, etc
│   │   ├── scripts/azure-login.sh
│   └── azure-devops/
│       ├── main.tf                    # DevOps resources
│       ├── variables.tf, outputs.tf
│       └── README.md
├── .azure-pipelines/
│   ├── build-pipeline.yml
│   ├── release-pipeline.yml
│   └── README.md
├── docker-compose.yml
├── docker-compose.dev.yml
├── Makefile
└── docs/
    ├── API.md                         # Detailed API reference
    ├── DOCKER-DEV.md                  # Docker development guide
    └── STRUCTURE.md                   # Structure explanation
```

---

## Development

### Running Tests
```bash
# Docker
make test

# Local
cd tests/Netwrix.DevOps.Test.Api.Tests
dotnet test
```

### Make Commands
```bash
make help          # Show all
make build         # Build
make test          # Test
make watch         # Dev hot reload
make run           # Full stack
make db-only       # Database only
make stop          # Stop containers
make clean         # Clean everything
```

---

## Infrastructure & Deployment

### Environments

| Env | App Service | SQL | Cost | Use |
|-----|------------|-----|------|-----|
| dev | B1 | Basic | $18/mo | Development |
| stg | B2 | S0 | $41/mo | Pre-production |
| prd | P1v2 | S2 | $146/mo | Production |

### Azure Setup
```bash
cd infrastructure/terraform
./scripts/azure-login.sh    # Creates service principal, state storage
source .env
terraform init
terraform plan -var="environment=dev"
terraform apply -var="environment=dev"
```

### CI/CD Pipeline
```
Git Push → Build Pipeline (Build, Test, Docker, Terraform Plan)
         → Release Pipeline (Deploy Dev → Approve → Deploy Stg → Approve → Deploy Prd)
```

### Azure DevOps as Code
```bash
cd infrastructure/terraform/azure-devops
# Create terraform.tfvars with your credentials
terraform init
terraform apply
```

Creates: Service connection, 2 pipelines, 3 environments, 4 variable groups, approval gates

**See [infrastructure/terraform/azure-devops/README.md](infrastructure/terraform/azure-devops/README.md) for complete setup.**

---

## API Reference

### Base URL
- **Local**: http://localhost:5000
- **Azure**: https://netwrix-devops-test-api-{env}.azurewebsites.net

### Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | /products | All products |
| GET | /products/{id} | Single product |
| POST | /products | Create |
| PUT | /products/{id} | Update |
| DELETE | /products/{id} | Delete |

### OpenAPI
```
GET http://localhost:5000/openapi/v1.json
```

**See [docs/API.md](docs/API.md) for detailed reference.**

---

## Database

### Connection
- **Local**: Server=localhost (appsettings.json)
- **Docker**: Server=mssql (appsettings.Development.json)

### Product Model
```csharp
public class Product
{
    public int Id { get; set; }
    public required string Name { get; set; }
    public string? Description { get; set; }
    public decimal Price { get; set; }
    public int Stock { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}
```

### Migrations
```bash
dotnet ef migrations add MigrationName
dotnet ef database update
```

---

## Troubleshooting

### Docker Issues
```bash
docker compose down -v
docker compose up --build
docker compose logs -f api
```

### Database Connection Error
```bash
docker compose logs mssql
# Check appsettings.Development.json has Server=mssql (not localhost)
```

### Tests Fail
```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml run --rm test --verbose
```

### Terraform Errors
```bash
export TF_LOG=DEBUG
terraform apply
az account show
```

### Pipeline Issues
1. Verify Azure service connection exists
2. Check PAT token scopes
3. Review pipeline YAML syntax
4. Check logs in Azure Pipelines UI

---

## Security

✅ No hardcoded secrets | ✅ Key Vault for secrets | ✅ Managed identities
✅ Parameterized SQL queries | ✅ HTTPS only | ✅ Approval gates for production

---

## Monitoring & Logging

### Application Insights
Connected for: Request tracking, performance metrics, custom events

### Logs
```bash
# Local
docker compose logs -f api

# Azure
az webapp log tail --name netwrix-devops-test-api-{env} \
  --resource-group rg-netwrix-devops-test-{env}
```

---

## Making Requests

### curl
```bash
curl http://localhost:5000/products
curl -X POST http://localhost:5000/products \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","price":9.99}'
curl -X PUT http://localhost:5000/products/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"Updated"}'
curl -X DELETE http://localhost:5000/products/1
```

### PowerShell
```powershell
Invoke-WebRequest -Uri http://localhost:5000/products
$body = @{ name="Test"; price=9.99 } | ConvertTo-Json
Invoke-WebRequest -Uri http://localhost:5000/products -Method Post `
  -ContentType "application/json" -Body $body
```

---

## Additional Documentation

| Topic | Location |
|-------|----------|
| **API Details** | [docs/API.md](docs/API.md) |
| **Docker Dev** | [docs/DOCKER-DEV.md](docs/DOCKER-DEV.md) |
| **Structure** | [docs/STRUCTURE.md](docs/STRUCTURE.md) |
| **Infrastructure** | [infrastructure/terraform/README.md](infrastructure/terraform/README.md) |
| **Pipelines** | [.azure-pipelines/README.md](.azure-pipelines/README.md) |
| **DevOps Setup** | [infrastructure/terraform/azure-devops/README.md](infrastructure/terraform/azure-devops/README.md) |

---

## Contributing

1. Create feature branch from `develop`
2. Make changes and test locally
3. Commit with clear messages
4. Create pull request to `develop`
5. After approval, merge to `main`

---

## Support

- 📖 Full docs: [infrastructure/terraform/README.md](infrastructure/terraform/README.md)
- 🔧 Setup help: [infrastructure/terraform/azure-devops/README.md](infrastructure/terraform/azure-devops/README.md)
- 📚 Development: See [docs/](docs/) folder
- 🐛 Issues: Check troubleshooting above

---

**Maintained by**: DevOps Team  
**Last Updated**: January 2026

Ready to deploy! 🚀
