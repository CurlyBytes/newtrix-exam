# Makefile for Docker-based development
# Separates production services (docker-compose.yml) from dev tooling (docker-compose.dev.yml)

.PHONY: help build test run watch stop clean logs db-only shell build-release test-coverage

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the solution using Docker
	docker compose -f docker-compose.yml -f docker-compose.dev.yml run --rm build

test: ## Run all tests using Docker
	docker compose -f docker-compose.yml -f docker-compose.dev.yml run --rm test

run: ## Run the full stack (API + Database) - production-like
	docker compose up --build

watch: ## Run with hot reload for development
	docker compose -f docker-compose.yml -f docker-compose.dev.yml up mssql watch

stop: ## Stop all containers
	docker compose down
	docker compose -f docker-compose.yml -f docker-compose.dev.yml down

clean: ## Remove all containers, volumes, and images
	docker compose down -v
	docker compose -f docker-compose.yml -f docker-compose.dev.yml down -v
	docker system prune -f

logs: ## Show logs from running containers
	docker compose logs -f

db-only: ## Start only the database
	docker compose up mssql

api-only: ## Start only the API (requires DB running separately)
	docker compose up api

# Convenience targets
build-release: ## Build in Release configuration
	docker compose -f docker-compose.yml -f docker-compose.dev.yml run --rm build sh -c "dotnet build Netwrix.DevOps.Test.sln -c Release"

test-coverage: ## Run tests with code coverage
	docker compose -f docker-compose.yml -f docker-compose.dev.yml run --rm test sh -c "dotnet test Netwrix.DevOps.Test.sln --collect:'XPlat Code Coverage'"

shell: ## Open a shell in .NET SDK container
	docker run -it --rm -v $$(pwd):/src -w /src mcr.microsoft.com/dotnet/sdk:10.0 bash

ps: ## Show running containers
	docker compose ps

down: ## Alias for stop - takes down all containers
	docker compose down
	docker compose -f docker-compose.yml -f docker-compose.dev.yml down

format: ## Format code using dotnet format
	docker run --rm -v $$(pwd):/src -w /src mcr.microsoft.com/dotnet/sdk:10.0 dotnet format

clean-build: restore build ## Clean restore and build

# Docker commands
docker-build: ## Build Docker images
	docker compose build

docker-up: ## Start all services in background
	docker compose up -d

docker-down: ## Stop all services
	docker compose down

docker-restart: ## Restart all services
	docker compose restart

docker-ps: ## Show running containers
	docker compose ps
