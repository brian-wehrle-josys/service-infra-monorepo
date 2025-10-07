#!/bin/bash

# Deploy monitors for all services
# Usage: ./scripts/deploy-all.sh [API_KEY] [APP_KEY]

set -e

API_KEY=$1
APP_KEY=$2

echo "🚀 Deploying monitors for all services"
echo "====================================="

# Create global terraform.tfvars if API keys provided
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
    echo "  2. Use command line: $0 YOUR_API_KEY YOUR_APP_KEY"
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
read -p "🤔 Do you want to apply these changes for ALL services? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 Applying changes..."
    terraform apply -auto-approve
    
    echo ""
    echo "✅ Deployment complete!"
    echo ""
    echo "📊 Services Summary:"
    terraform output services_summary
    echo ""
    echo "📈 Total Monitors Created:"
    terraform output total_monitors_created
    echo ""
    echo "🔍 All Services Details:"
    terraform output all_services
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
