# Local values derived from configuration
# Supports for_each iteration with environment map keys (dev, stg, prd)
# All environments defined in context.yaml are accessible via key lookup

locals {
  # Read and parse context.yaml configuration
  context_config = yamldecode(file("${path.module}/context.yaml"))
  
  # Create environment map directly from context
  # Key format: dev, stg, prd (matches environment names)
  environments = local.context_config.environments
  
  # Get current environment config based on var.environment
  current_env = local.environments[var.environment]
  
  # SKU Tier lookups for dynamic resource sizing
  sql_sku_tier = local.context_config.sql_sku_tiers[local.current_env.sql_sku]
  app_service_sku_tier = local.context_config.app_service_sku_tiers[local.current_env.app_service_sku]
  key_vault_sku_tier = local.context_config.key_vault_sku_tiers[local.current_env.key_vault_sku]
  
  # Project naming
  project_name = "netwrix-devops-test"
  
  # Environment
  environment = var.environment
  location    = local.current_env.location
  
  # Resource naming
  resource_group_name = "${local.current_env.resource_group_name}-${var.environment}"
  
  # App Service configuration (using explicit SKU tier lookup)
  app_service = {
    sku_name         = local.app_service_sku_tier.sku_name
    tier             = local.app_service_sku_tier.tier
    os_type          = "Linux"
    runtime_stack    = "DOTNETCORE"
    runtime_version  = "10.0"
  }
  
  # SQL Database configuration (using explicit SKU tier lookup)
  sql_database = {
    sku_name                    = local.sql_sku_tier.sku_name
    max_size_gb                 = local.sql_sku_tier.max_size_gb
    auto_pause_delay_in_minutes = local.context_config.defaults.sql_database.auto_pause_delay_in_minutes
  }
  
  # App Configuration
  app_config = {
    aspnetcore_environment = local.current_env.app_config_environment
    aspnetcore_urls        = local.context_config.defaults.app_config.aspnetcore_urls
  }
  
  # Key Vault configuration (using explicit SKU tier lookup)
  key_vault = {
    sku_name                   = local.key_vault_sku_tier.sku_name
    enable_rbac_authorization  = local.current_env.enable_rbac_authorization
  }
  
  # Network configuration
  network = {
    vnet_address_space      = local.context_config.network.vnet_address_space
    subnet_address_prefixes = local.context_config.network.subnet_address_prefixes
  }
  
  # Common tags applied to all resources
  common_tags = merge(
    local.context_config.defaults.tags,
    local.current_env.tags,
    {
      environment = var.environment
      project     = local.project_name
      terraform   = true
    }
  )
}
