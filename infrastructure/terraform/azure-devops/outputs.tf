# Azure DevOps Terraform - Outputs

output "service_connection_id" {
  description = "ID of the Azure DevOps service connection"
  value       = azuredevops_serviceendpoint_azurerm.azure_rm.id
}

output "build_pipeline_id" {
  description = "ID of the build pipeline definition"
  value       = azuredevops_build_definition.build_pipeline.id
}

output "release_pipeline_id" {
  description = "ID of the release pipeline definition"
  value       = azuredevops_build_definition.release_pipeline.id
}

output "environment_ids" {
  description = "IDs of created environments"
  value = {
    development = azuredevops_environment.development.id
    staging     = azuredevops_environment.staging.id
    production  = azuredevops_environment.production.id
  }
}

output "variable_group_ids" {
  description = "IDs of created variable groups"
  value = {
    dev    = azuredevops_variable_group.terraform_dev.id
    stg    = azuredevops_variable_group.terraform_stg.id
    prd    = azuredevops_variable_group.terraform_prd.id
    global = azuredevops_variable_group.terraform_global.id
  }
}

output "production_approval_id" {
  description = "ID of the production approval check"
  value       = azuredevops_check_approval.production_approval.id
}

output "staging_approval_id" {
  description = "ID of the staging approval check"
  value       = azuredevops_check_approval.staging_approval.id
}
