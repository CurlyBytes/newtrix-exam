# Main Terraform configuration for Netwrix.DevOps.Test infrastructure
# Orchestrates deployment of all modules
# Variables defined in: variables.tf
# Local values defined in: locals.tf
# Outputs defined in: outputs.tf

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
  }

  # Uncomment to use Azure Storage for state management
  # backend "azurerm" {
  #   resource_group_name  = "netwrix-devops-terraform-state"
  #   storage_account_name = "netwrixdevopstfstate"
  #   container_name       = "tfstate"
  #   key                  = "netwrix-devops-test.tfstate"
  # }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

provider "azuread" {
}

# Data source to get current Azure subscription context
data "azurerm_client_config" "current" {}

# Get current Azure subscription
data "azurerm_subscription" "current" {}

# Get current user/service principal
data "azurerm_client_config" "this" {}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = local.location
  tags     = local.common_tags
}

# Module 1: Networking
module "networking" {
  source = "./modules/networking"
  
  environment              = local.environment
  location                 = local.location
  resource_group_name      = azurerm_resource_group.main.name
  vnet_address_space       = local.network.vnet_address_space
  subnet_address_prefixes  = local.network.subnet_address_prefixes
  common_tags              = local.common_tags
}

# Module 2: Key Vault
module "key_vault" {
  source = "./modules/key_vault"
  
  environment             = local.environment
  location                = local.location
  resource_group_name     = azurerm_resource_group.main.name
  key_vault_config        = local.key_vault
  current_user_object_id  = data.azurerm_client_config.current.object_id
  sql_admin_password      = var.sql_admin_password
  common_tags             = local.common_tags
}

# Module 3: SQL Database
module "sql" {
  source = "./modules/sql"
  
  environment              = local.environment
  location                 = local.location
  resource_group_name      = azurerm_resource_group.main.name
  sql_admin_password       = var.sql_admin_password
  sql_database_config      = local.sql_database
  key_vault_id             = module.key_vault.vault_id
  common_tags              = local.common_tags
}

# Module 4: App Configuration
module "app_configuration" {
  source = "./modules/app_configuration"
  
  environment             = local.environment
  location                = local.location
  resource_group_name     = azurerm_resource_group.main.name
  app_config_settings     = local.app_config
  common_tags             = local.common_tags
}

# Module 5: App Service
module "app_service" {
  source = "./modules/app_service"
  
  environment                    = local.environment
  location                       = local.location
  resource_group_name            = azurerm_resource_group.main.name
  app_service_config             = local.app_service
  key_vault_id                   = module.key_vault.vault_id
  app_configuration_connection   = module.app_configuration.connection_string
  app_configuration_endpoint     = module.app_configuration.endpoint
  sql_server_fqdn                = module.sql.server_fqdn
  sql_database_name              = module.sql.database_name
  sql_admin_password             = var.sql_admin_password
  subnet_id                      = module.networking.app_service_subnet_id
  common_tags                    = local.common_tags
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = local.location
  tags     = local.common_tags
}
