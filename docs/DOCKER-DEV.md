# Docker-Based Development Guide

## Prerequisites
- Docker Desktop installed and running
- No .NET SDK required on your local machine!

## Quick Start

### Option 1: Using Make (Recommended)
```bash
# Restore dependencies
make restore

# Build the solution
make build

# Run tests
make test

# Run with hot reload (development mode)
make watch

# Run full stack
make run
```

### Option 2: Using Docker Compose Directly
```bash
# Restore dependencies
docker compose -f docker-compose.dev.yml run --rm restore

# Build the solution
docker compose -f docker-compose.dev.yml run --rm build

# Run tests
docker compose -f docker-compose.dev.yml run --rm test

# Run with hot reload
docker compose -f docker-compose.dev.yml up mssql watch

# Run full stack (production-like)
docker compose up --build
```

## Development Workflows

### 1. First-Time Setup
```bash
# Restore NuGet packages
make restore

# Build the solution
make build

# Start database and API with hot reload
make watch
```

Access the API at: http://localhost:5000/swagger

### 2. Daily Development
```bash
# Start development mode (hot reload enabled)
make watch

# In another terminal, run tests
make test
```

The `watch` command automatically rebuilds when you change code!

### 3. Running Tests
```bash
# Run all tests
make test

# Run tests with coverage
make test-coverage

# Watch tests (reruns on changes)
docker compose -f docker-compose.dev.yml run --rm test \
  sh -c "dotnet watch test --project tests/Netwrix.DevOps.Test.Api.Tests"
```

### 4. Production-Like Environment
```bash
# Build and run full stack
make run

# Or explicitly build first
docker compose build
docker compose up
```

Access the API at: http://localhost:5000/swagger

## Available Make Commands

| Command | Description |
|---------|-------------|
| `make help` | Show all available commands |
| `make restore` | Restore NuGet packages |
| `make build` | Build the solution |
| `make test` | Run all tests |
| `make run` | Run full stack (API + DB) |
| `make watch` | Run with hot reload |
| `make stop` | Stop all containers |
| `make clean` | Remove all containers and volumes |
| `make logs` | Show container logs |
| `make db-only` | Start only the database |
| `make shell` | Open bash shell in .NET container |
| `make format` | Format code with dotnet format |

## Docker Compose Files

### docker-compose.yml
Production-like setup:
- Multi-stage Dockerfile build
- Optimized images
- API + Database

**Use for**: Testing deployment, demos

### docker-compose.dev.yml
Development tasks:
- Instant commands (build, test, restore)
- Hot reload with `watch`
- Volume-mounted source code

**Use for**: Daily development

### docker-compose.local.yml
Database only:
- Lightweight
- For use with local .NET SDK (if available)

**Use for**: Database-only scenarios

## Troubleshooting

### "Error: Cannot connect to database"
```bash
# Check database is healthy
docker compose ps

# View database logs
docker compose logs mssql

# Restart database
docker compose restart mssql
```

### "Port 5000 is already in use"
```bash
# Stop conflicting services
make stop

# Or change port in docker-compose.yml
ports:
  - "5001:8080"  # Change 5000 to 5001
```

### "Build fails with package restore error"
```bash
# Clean and rebuild
make clean
make restore
make build
```

### "Hot reload not working"
The `watch` service monitors file changes. Ensure:
- Files are being edited in the host (not container)
- Volume mounts are working: `docker compose -f docker-compose.dev.yml config`

### "Tests fail: Database connection timeout"
```bash
# Ensure database is fully started
docker compose -f docker-compose.dev.yml up -d mssql
sleep 10  # Wait for SQL to be ready
make test
```

## Advanced Usage

### Run Specific Test
```bash
docker compose -f docker-compose.dev.yml run --rm test \
  sh -c "dotnet test --filter FullyQualifiedName~CreateProduct"
```

### Debug in Container
```bash
# Start container with shell
docker compose -f docker-compose.dev.yml run --rm build bash

# Inside container
dotnet build
dotnet test
dotnet run --project src/Netwrix.DevOps.Test.Api
```

### Update Dependencies
```bash
# Check for outdated packages
docker run --rm -v $(pwd):/src -w /src mcr.microsoft.com/dotnet/sdk:10.0 \
  dotnet list package --outdated

# Update package
docker run --rm -v $(pwd):/src -w /src mcr.microsoft.com/dotnet/sdk:10.0 \
  dotnet add src/Netwrix.DevOps.Test.Api package PackageName
```

### Create Migration (if using EF Migrations)
```bash
docker run --rm -v $(pwd):/src -w /src mcr.microsoft.com/dotnet/sdk:10.0 \
  dotnet ef migrations add MigrationName --project src/Netwrix.DevOps.Test.Api
```

## Performance Tips

### Speed Up Builds
1. Use BuildKit: `export DOCKER_BUILDKIT=1`
2. Multi-stage caching is already configured
3. Keep NuGet cache: Don't use `docker compose down -v` frequently

### Reduce Disk Usage
```bash
# Clean up periodically
make clean
docker system prune -a --volumes
```

## IDE Integration

### Visual Studio Code
1. Install "Docker" extension
2. Install "Dev Containers" extension (optional)
3. Use tasks.json to run make commands:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Build",
      "type": "shell",
      "command": "make build"
    },
    {
      "label": "Test",
      "type": "shell",
      "command": "make test"
    }
  ]
}
```

### JetBrains Rider
1. Configure Docker as remote SDK
2. Or use Makefile run configurations

## Continuous Integration

The project already includes Azure DevOps pipelines that use Docker. See `.azure-pipelines/` directory.

## Resources

- [.NET Docker Images](https://hub.docker.com/_/microsoft-dotnet)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [ASP.NET Core in Docker](https://docs.microsoft.com/aspnet/core/host-and-deploy/docker/)

---

**No .NET SDK installation required - everything runs in containers!** 🐳
