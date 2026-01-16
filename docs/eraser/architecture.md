title Azure .NET 10 App Secure Deployment with Terraform & Azure DevOps

// Networking & Security
Networking [icon: azure-virtual-network, color: blue] {
  Virtual Network [icon: azure-virtual-network]
  App Subnet [icon: azure-subnet]
  DB Subnet [icon: azure-subnet]
  NSG App [icon: azure-nsg, label: "NSG (App)"]
  NSG DB [icon: azure-nsg, label: "NSG (DB)"]
  Application Gateway [icon: azure-application-gateway]
  Azure Firewall [icon: azure-firewall]
}

// Application Layer
App Service Group [icon: azure-app-service, color: green] {
  App Service [icon: azure-app-service, label: "App (.NET 10, Linux)"]
  Managed Identity [icon: azure-managed-identity]
  App Insights [icon: azure-application-insights]
}

// Data Layer
Database Group [icon: azure-sql-database, color: orange] {
  Database [icon: azure-sql-database, label: "Azure SQL"]
  DB Private Endpoint [icon: azure-private-endpoint, label: "Private Endpoint"]
}

// Shared Services
Shared Services [icon: azure-key-vault, color: purple] {
  Key Vault [icon: azure-key-vault]
  Log Analytics [icon: azure-monitor]
  Storage Account [icon: azure-storage, label: "Artifact/State Storage"]
}

// CI/CD
Azure DevOps [icon: azure-devops, color: gray] {
  DevOps Pipeline [icon: azure-pipelines, label: "Pipeline"]
  Build Agent [icon: server]
  Artifact (App.zip) [icon: file-archive]
  Terraform [icon: terraform]
}

// Connections

// User traffic
User [icon: user] > Application Gateway: HTTPS

// WAF to App Service (via VNet Integration)
Application Gateway > App Service: HTTP (internal)

// App Service to Database (via Private Endpoint)
App Service > DB Private Endpoint: SQL (private)
DB Private Endpoint > Database

// App Service to Key Vault (secrets/config)
App Service > Key Vault: secrets

// App Service to App Insights (telemetry)
App Service > App Insights: telemetry

// App Service to Log Analytics (logs)
App Service > Log Analytics: logs

// Database to Log Analytics (audit/logs)
Database > Log Analytics: audit

// Networking controls
App Subnet > NSG App
DB Subnet > NSG DB
Virtual Network > App Subnet
Virtual Network > DB Subnet
Application Gateway > Virtual Network
Azure Firewall > Virtual Network

// CI/CD pipeline
DevOps Pipeline > Build Agent: build
Build Agent > Artifact (App.zip): publish artifact
DevOps Pipeline > Terraform: run IaC
Terraform > App Service: deploy
Terraform > Database: deploy
Terraform > Key Vault: provision
Terraform > Log Analytics: provision
Terraform > Storage Account: manage state

// CI/CD security gates
DevOps Pipeline > Key Vault: fetch secrets

// Artifact storage
Artifact (App.zip) > App Service: deploy