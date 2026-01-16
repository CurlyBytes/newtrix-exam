# Netwrix.DevOps.Test API Documentation

## Overview
Netwrix.DevOps.Test is a .NET 10 minimal API that provides CRUD operations for managing products. The API uses Entity Framework Core with SQL Server for data persistence and includes full Docker Compose support for easy deployment.

## Architecture
- **Framework**: .NET 10 Minimal API
- **Database**: SQL Server 2022
- **ORM**: Entity Framework Core 10
- **Containerization**: Docker & Docker Compose
- **Testing**: xUnit with in-memory database

## Project Structure
```
Netwrix.DevOps.Test/
├── src/
│   └── Netwrix.DevOps.Test.Api/              # Main API project
│       ├── Data/               # Database context
│       ├── Models/             # Domain models
│       ├── Program.cs          # API endpoints and configuration
│       ├── Dockerfile          # API container definition
│       └── appsettings.json    # Configuration files
├── tests/
│   └── Netwrix.DevOps.Test.Api.Tests/        # Unit and integration tests
├── docs/                       # Documentation
├── docker-compose.yml          # Full stack deployment
└── docker-compose.local.yml    # Database only for local dev
```

## Getting Started

### Prerequisites
- .NET 10 SDK
- Docker Desktop
- Your favorite IDE (VS Code, Visual Studio, or Rider)

### Quick Start with Docker Compose

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd Netwrix.DevOps.Test
   ```

2. **Run the full stack**
   ```bash
   docker-compose up -d
   ```

3. **Access the API**
   - API: http://localhost:5000
   - Swagger UI: http://localhost:5000/swagger

### Local Development (without containerizing the API)

1. **Start only the database**
   ```bash
   docker-compose -f docker-compose.local.yml up -d
   ```

2. **Run the API locally**
   ```bash
   cd src/Netwrix.DevOps.Test.Api
   dotnet run
   ```

3. **Access the API**
   - API: https://localhost:7000 (or http://localhost:5000)
   - Swagger UI: https://localhost:7000/swagger

## API Endpoints

### Products

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/products` | Get all products |
| GET | `/products/{id}` | Get product by ID |
| POST | `/products` | Create new product |
| PUT | `/products/{id}` | Update existing product |
| DELETE | `/products/{id}` | Delete product |

### Example: Create Product
```bash
curl -X POST http://localhost:5000/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 1299.99,
    "stock": 15
  }'
```

### Example: Get All Products
```bash
curl http://localhost:5000/products
```

### Example: Update Product
```bash
curl -X PUT http://localhost:5000/products/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Updated Laptop",
    "description": "Premium laptop",
    "price": 1499.99,
    "stock": 10
  }'
```

## Running Tests

### Run all tests
```bash
dotnet test
```

### Run tests with coverage
```bash
dotnet test /p:CollectCoverage=true /p:CoverletOutputFormat=opencover
```

### Run specific test
```bash
dotnet test --filter "FullyQualifiedName~ProductApiTests.CreateProduct_ReturnsCreatedProduct"
```

## Database

### Connection Strings

**Local Development** (appsettings.json):
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=NetwrixDevOpsTestDb;User Id=sa;Password=YourStrong@Passw0rd;TrustServerCertificate=True;"
  }
}
```

**Docker Environment** (appsettings.Development.json):
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=mssql;Database=NetwrixDevOpsTestDb;User Id=sa;Password=YourStrong@Passw0rd;TrustServerCertificate=True;"
  }
}
```

### Database Migrations
The application uses `EnsureCreated()` for simplicity. For production, consider using EF Core migrations:

```bash
dotnet ef migrations add InitialCreate
dotnet ef database update
```

## Docker Commands

### Build and run
```bash
docker-compose up --build
```

### Stop services
```bash
docker-compose down
```

### View logs
```bash
docker-compose logs -f api
docker-compose logs -f mssql
```

### Clean up (remove volumes)
```bash
docker-compose down -v
```

## Development Tips

### Hot Reload
When running locally with `dotnet run`, the API supports hot reload. Changes to code will automatically rebuild and restart the application.

### Debugging in Docker
To debug the containerized application:
1. Add `ASPNETCORE_ENVIRONMENT=Development` to docker-compose.yml (already configured)
2. Attach your debugger to the running container
3. Or use VS Code/Visual Studio Docker debugging features

### Database Management
Connect to the SQL Server instance using:
- **Server**: localhost,1433
- **Username**: sa
- **Password**: YourStrong@Passw0rd

Tools: Azure Data Studio, SQL Server Management Studio, or VS Code SQL Server extension

## Troubleshooting

### Port Already in Use
If port 5000 or 1433 is already in use, modify the port mapping in docker-compose.yml:
```yaml
ports:
  - "5001:8080"  # Changed from 5000
```

### Database Connection Issues
Ensure the database container is healthy before the API starts:
```bash
docker-compose ps
```

The health check ensures SQL Server is ready before the API attempts to connect.

### Tests Failing
Tests use an in-memory database, so they should work independently. If tests fail:
1. Ensure .NET 10 SDK is installed
2. Restore packages: `dotnet restore`
3. Clean and rebuild: `dotnet clean && dotnet build`

## Security Notes

⚠️ **Important**: The SA password in this example is for development only. In production:
- Use strong, unique passwords
- Store credentials in secure vaults (Azure Key Vault, AWS Secrets Manager)
- Use managed identities where possible
- Enable TLS/SSL for database connections
- Never commit secrets to source control

## Next Steps
- Add authentication and authorization
- Implement repository pattern
- Add logging (Serilog)
- Add health checks
- Implement pagination for GET endpoints
- Add data validation and error handling middleware
- Configure CORS for frontend integration
- Add API versioning
