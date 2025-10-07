#!/bin/bash

# Deploy monitors for a specific service
# Usage: ./scripts/deploy-service.sh SERVICE_NAME [API_KEY] [APP_KEY]

set -e

SERVICE_NAME=$1
API_KEY=$2
APP_KEY=$3

if [[ -z "$SERVICE_NAME" ]]; then
    echo "❌ Error: Service name is required"
    echo ""
    echo "Usage: $0 SERVICE_NAME [API_KEY] [APP_KEY]"
    echo ""
    echo "Available services:"
    ls services/ | sed 's/^/  - /'
    echo ""
    echo "Examples:"
    echo "  $0 demo-user"
    echo "  $0 demo-user YOUR_API_KEY YOUR_APP_KEY"
    echo "  $0 api-gateway --api-key YOUR_API_KEY --app-key YOUR_APP_KEY"
    exit 1
fi

# Check if service directory exists
if [[ ! -d "services/$SERVICE_NAME" ]]; then
    echo "❌ Error: Service '$SERVICE_NAME' not found"
    echo ""
    echo "Available services:"
    ls services/ | sed 's/^/  - /'
    exit 1
fi

echo "🚀 Deploying monitors for service: $SERVICE_NAME"
echo "=============================================="

cd "services/$SERVICE_NAME"

# Handle API keys
if [[ -n "$API_KEY" && -n "$APP_KEY" ]]; then
    echo "🔑 Using API keys from command line"
    cat > terraform.tfvars << EOF
datadog_api_key = "$API_KEY"
datadog_app_key = "$APP_KEY"
environment = "production"
notification_channels = ["@slack-alerts"]
additional_tags = []
EOF
    TEMP_TFVARS=true
elif [[ -f "terraform.tfvars" ]]; then
    echo "📄 Using existing terraform.tfvars file"
    TEMP_TFVARS=false
else
    echo "❌ Error: No API keys provided and terraform.tfvars not found!"
    echo ""
    echo "Options:"
    echo "  1. Create terraform.tfvars with your API keys"
    echo "  2. Use command line: $0 $SERVICE_NAME YOUR_API_KEY YOUR_APP_KEY"
    exit 1
fi

# Initialize and deploy
echo "🔧 Initializing Terraform..."
terraform init

echo "✅ Validating configuration..."
terraform validate

echo "📊 Planning deployment..."
terraform plan

echo ""
read -p "🤔 Do you want to apply these changes? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 Applying changes..."
    terraform apply -auto-approve
    
    echo ""
    echo "✅ Deployment complete!"
    echo ""
    echo "📊 Monitor Information:"
    terraform output
else
    echo "❌ Deployment cancelled."
fi

# Clean up temporary file
if [[ "$TEMP_TFVARS" == "true" ]]; then
    echo ""
    echo "🧹 Cleaning up temporary configuration file..."
    rm -f terraform.tfvars
    echo "✅ Cleanup complete."
fi

cd ../..
