#!/bin/bash
# Azure Login and State Management Configuration Script
# This script helps you:
# 1. Login to Azure
# 2. Fetch service principal details
# 3. Fetch or create Terraform state storage
# 4. Generate backend configuration

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                               ║${NC}"
echo -e "${BLUE}║   Azure Login & Terraform State Management Configuration    ║${NC}"
echo -e "${BLUE}║                                                               ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Check if Azure CLI is installed
echo -e "${YELLOW}[1/6] Checking Azure CLI...${NC}"
if ! command -v az &> /dev/null; then
    echo -e "${RED}✗ Azure CLI not found${NC}"
    echo -e "${YELLOW}Please install Azure CLI: https://docs.microsoft.com/cli/azure/install-azure-cli${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Azure CLI found${NC}"
echo ""

# Step 2: Login to Azure
echo -e "${YELLOW}[2/6] Azure Login...${NC}"
if ! az account show &> /dev/null; then
    echo -e "${BLUE}Logging in to Azure...${NC}"
    az login
else
    echo -e "${GREEN}✓ Already logged in to Azure${NC}"
    CURRENT_ACCOUNT=$(az account show --query name -o tsv)
    echo -e "${GREEN}  Current subscription: ${CURRENT_ACCOUNT}${NC}"
fi
echo ""

# Step 3: Get subscription details
echo -e "${YELLOW}[3/6] Fetching subscription details...${NC}"
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
SUBSCRIPTION_NAME=$(az account show --query name -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)

echo -e "${GREEN}✓ Subscription ID: ${SUBSCRIPTION_ID}${NC}"
echo -e "${GREEN}  Subscription Name: ${SUBSCRIPTION_NAME}${NC}"
echo -e "${GREEN}  Tenant ID: ${TENANT_ID}${NC}"
echo ""

# Step 4: Service Principal (optional for local development)
echo -e "${YELLOW}[4/6] Service Principal Configuration${NC}"
echo -e "${BLUE}Do you want to create/use a service principal? (y/n)${NC}"
read -r USE_SP

if [[ "$USE_SP" == "y" || "$USE_SP" == "Y" ]]; then
    SP_NAME="sp-netwrix-devops-terraform"
    
    # Check if service principal exists
    SP_EXISTS=$(az ad sp list --display-name "$SP_NAME" --query "[].appId" -o tsv)
    
    if [ -z "$SP_EXISTS" ]; then
        echo -e "${BLUE}Creating service principal: ${SP_NAME}${NC}"
        SP_OUTPUT=$(az ad sp create-for-rbac \
            --name "$SP_NAME" \
            --role Contributor \
            --scopes "/subscriptions/$SUBSCRIPTION_ID" \
            --output json)
        
        CLIENT_ID=$(echo "$SP_OUTPUT" | jq -r '.appId')
        CLIENT_SECRET=$(echo "$SP_OUTPUT" | jq -r '.password')
        
        echo -e "${GREEN}✓ Service Principal created${NC}"
        echo -e "${GREEN}  App ID (Client ID): ${CLIENT_ID}${NC}"
        echo -e "${YELLOW}  Client Secret: ${CLIENT_SECRET}${NC}"
        echo -e "${RED}  ⚠️  SAVE THIS SECRET - It cannot be retrieved again!${NC}"
    else
        CLIENT_ID="$SP_EXISTS"
        echo -e "${GREEN}✓ Service Principal exists${NC}"
        echo -e "${GREEN}  App ID (Client ID): ${CLIENT_ID}${NC}"
        echo -e "${YELLOW}  Note: Cannot retrieve existing client secret${NC}"
        echo -e "${YELLOW}  If you need a new secret, reset it in Azure Portal${NC}"
        CLIENT_SECRET="<RETRIEVE_FROM_AZURE_PORTAL>"
    fi
else
    echo -e "${BLUE}Skipping service principal setup${NC}"
    echo -e "${YELLOW}Using current Azure CLI credentials for Terraform${NC}"
    CLIENT_ID="<CURRENT_USER>"
    CLIENT_SECRET="<NOT_REQUIRED>"
fi
echo ""

# Step 5: Terraform State Storage
echo -e "${YELLOW}[5/6] Terraform State Storage Configuration${NC}"
STATE_RG_NAME="rg-netwrix-terraform-state"
STATE_STORAGE_NAME="netwrixdevopstfstate"
STATE_CONTAINER_NAME="tfstate"
STATE_LOCATION="eastus"

echo -e "${BLUE}Do you want to set up remote state storage? (y/n)${NC}"
read -r SETUP_STATE

if [[ "$SETUP_STATE" == "y" || "$SETUP_STATE" == "Y" ]]; then
    # Check if resource group exists
    if az group show --name "$STATE_RG_NAME" &> /dev/null; then
        echo -e "${GREEN}✓ Resource group exists: ${STATE_RG_NAME}${NC}"
    else
        echo -e "${BLUE}Creating resource group: ${STATE_RG_NAME}${NC}"
        az group create --name "$STATE_RG_NAME" --location "$STATE_LOCATION" --output none
        echo -e "${GREEN}✓ Resource group created${NC}"
    fi
    
    # Check if storage account exists
    if az storage account show --name "$STATE_STORAGE_NAME" --resource-group "$STATE_RG_NAME" &> /dev/null; then
        echo -e "${GREEN}✓ Storage account exists: ${STATE_STORAGE_NAME}${NC}"
    else
        echo -e "${BLUE}Creating storage account: ${STATE_STORAGE_NAME}${NC}"
        az storage account create \
            --name "$STATE_STORAGE_NAME" \
            --resource-group "$STATE_RG_NAME" \
            --location "$STATE_LOCATION" \
            --sku Standard_LRS \
            --encryption-services blob \
            --output none
        echo -e "${GREEN}✓ Storage account created${NC}"
    fi
    
    # Get storage account key
    STORAGE_KEY=$(az storage account keys list \
        --resource-group "$STATE_RG_NAME" \
        --account-name "$STATE_STORAGE_NAME" \
        --query '[0].value' -o tsv)
    
    # Check if container exists
    CONTAINER_EXISTS=$(az storage container exists \
        --account-name "$STATE_STORAGE_NAME" \
        --account-key "$STORAGE_KEY" \
        --name "$STATE_CONTAINER_NAME" \
        --query exists -o tsv)
    
    if [ "$CONTAINER_EXISTS" == "true" ]; then
        echo -e "${GREEN}✓ Storage container exists: ${STATE_CONTAINER_NAME}${NC}"
    else
        echo -e "${BLUE}Creating storage container: ${STATE_CONTAINER_NAME}${NC}"
        az storage container create \
            --name "$STATE_CONTAINER_NAME" \
            --account-name "$STATE_STORAGE_NAME" \
            --account-key "$STORAGE_KEY" \
            --output none
        echo -e "${GREEN}✓ Storage container created${NC}"
    fi
    
    BACKEND_CONFIGURED="true"
else
    echo -e "${BLUE}Skipping remote state storage setup${NC}"
    echo -e "${YELLOW}Using local state (terraform.tfstate)${NC}"
    STORAGE_KEY="<NOT_CONFIGURED>"
    BACKEND_CONFIGURED="false"
fi
echo ""

# Step 6: Generate configuration files
echo -e "${YELLOW}[6/6] Generating configuration files...${NC}"

# Create .env file
ENV_FILE="$(dirname "$0")/../.env"
cat > "$ENV_FILE" << EOF
# Azure Configuration
# Generated by azure-login.sh on $(date)

# Subscription
export ARM_SUBSCRIPTION_ID="$SUBSCRIPTION_ID"
export ARM_TENANT_ID="$TENANT_ID"

# Service Principal (if created)
export ARM_CLIENT_ID="$CLIENT_ID"
export ARM_CLIENT_SECRET="$CLIENT_SECRET"

# Terraform State Storage
export BACKEND_RESOURCE_GROUP="$STATE_RG_NAME"
export BACKEND_STORAGE_ACCOUNT="$STATE_STORAGE_NAME"
export BACKEND_CONTAINER="$STATE_CONTAINER_NAME"
export BACKEND_KEY="$STORAGE_KEY"

# Terraform Variables
export TF_VAR_environment="dev"  # Change to stg or prd as needed
export TF_VAR_sql_admin_password="ChangeMe123!"  # Change this!
EOF

echo -e "${GREEN}✓ Created .env file${NC}"

# Create backend.tf if remote state is configured
if [ "$BACKEND_CONFIGURED" == "true" ]; then
    BACKEND_FILE="$(dirname "$0")/../backend.tf"
    cat > "$BACKEND_FILE" << EOF
# Terraform Backend Configuration
# Generated by azure-login.sh on $(date)
# Uncomment this block in main.tf to use remote state

terraform {
  backend "azurerm" {
    resource_group_name  = "$STATE_RG_NAME"
    storage_account_name = "$STATE_STORAGE_NAME"
    container_name       = "$STATE_CONTAINER_NAME"
    key                  = "netwrix-devops-test.tfstate"
  }
}
EOF
    echo -e "${GREEN}✓ Created backend.tf${NC}"
fi

# Create summary file
SUMMARY_FILE="$(dirname "$0")/../AZURE_CONFIG.md"
cat > "$SUMMARY_FILE" << EOF
# Azure Configuration Summary

Generated on: $(date)

## Subscription Details

- **Subscription ID**: \`$SUBSCRIPTION_ID\`
- **Subscription Name**: $SUBSCRIPTION_NAME
- **Tenant ID**: \`$TENANT_ID\`

## Service Principal

- **Client ID**: \`$CLIENT_ID\`
- **Client Secret**: \`$CLIENT_SECRET\`
  - ⚠️ Store securely! Cannot be retrieved after creation.

## Terraform State Storage

- **Resource Group**: \`$STATE_RG_NAME\`
- **Storage Account**: \`$STATE_STORAGE_NAME\`
- **Container**: \`$STATE_CONTAINER_NAME\`
- **Location**: $STATE_LOCATION

## Environment Setup

Load environment variables:
\`\`\`bash
source .env
\`\`\`

Or set manually:
\`\`\`bash
export ARM_SUBSCRIPTION_ID="$SUBSCRIPTION_ID"
export ARM_TENANT_ID="$TENANT_ID"
export ARM_CLIENT_ID="$CLIENT_ID"
export ARM_CLIENT_SECRET="$CLIENT_SECRET"

export TF_VAR_environment="dev"
export TF_VAR_sql_admin_password="YourSecurePassword123!"
\`\`\`

## Backend Configuration

To use remote state, uncomment the backend block in \`main.tf\`:

\`\`\`hcl
backend "azurerm" {
  resource_group_name  = "$STATE_RG_NAME"
  storage_account_name = "$STATE_STORAGE_NAME"
  container_name       = "$STATE_CONTAINER_NAME"
  key                  = "netwrix-devops-test.tfstate"
}
\`\`\`

Then migrate state:
\`\`\`bash
terraform init -migrate-state
\`\`\`

## Quick Start

\`\`\`bash
# 1. Load environment
source .env

# 2. Update password
export TF_VAR_sql_admin_password="YourSecurePassword123!"

# 3. Initialize Terraform
cd infrastructure/terraform
terraform init

# 4. Deploy
terraform plan -var="environment=dev"
terraform apply -var="environment=dev"
\`\`\`

## Security Notes

- Store client secret in Azure Key Vault or secure password manager
- Rotate service principal secrets regularly
- Use managed identities in CI/CD pipelines
- Never commit .env file to source control

EOF

echo -e "${GREEN}✓ Created AZURE_CONFIG.md${NC}"
echo ""

# Display summary
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                                                               ║${NC}"
echo -e "${GREEN}║                    Setup Complete! ✓                          ║${NC}"
echo -e "${GREEN}║                                                               ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Configuration Summary:${NC}"
echo -e "  ${GREEN}✓${NC} Subscription: ${SUBSCRIPTION_NAME}"
echo -e "  ${GREEN}✓${NC} Tenant ID: ${TENANT_ID}"
echo -e "  ${GREEN}✓${NC} Client ID: ${CLIENT_ID}"
if [ "$BACKEND_CONFIGURED" == "true" ]; then
    echo -e "  ${GREEN}✓${NC} State Storage: ${STATE_STORAGE_NAME}"
fi
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo -e "  1. Review the generated files:"
echo -e "     - ${BLUE}.env${NC} (environment variables)"
if [ "$BACKEND_CONFIGURED" == "true" ]; then
    echo -e "     - ${BLUE}backend.tf${NC} (remote state config)"
fi
echo -e "     - ${BLUE}AZURE_CONFIG.md${NC} (complete summary)"
echo ""
echo -e "  2. Load environment variables:"
echo -e "     ${BLUE}source .env${NC}"
echo ""
echo -e "  3. Update SQL password in .env:"
echo -e "     ${BLUE}export TF_VAR_sql_admin_password=\"YourSecurePassword123!\"${NC}"
echo ""
echo -e "  4. Deploy infrastructure:"
echo -e "     ${BLUE}cd infrastructure/terraform${NC}"
echo -e "     ${BLUE}terraform init${NC}"
echo -e "     ${BLUE}terraform apply -var=\"environment=dev\"${NC}"
echo ""
echo -e "${RED}⚠️  Security Reminder:${NC}"
echo -e "  - Add .env to .gitignore"
echo -e "  - Store client secret securely"
echo -e "  - Never commit secrets to source control"
echo ""
