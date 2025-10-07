#!/bin/bash

# DataDog Monitors Deployment Script for demo-user service
# This script helps you deploy the DataDog monitors for the demo-user service
#
# Usage:
#   ./deploy.sh [API_KEY] [APP_KEY]
#   ./deploy.sh --api-key YOUR_API_KEY --app-key YOUR_APP_KEY
#   ./deploy.sh (will use terraform.tfvars or prompt for keys)

set -e

echo "🚀 Deploying DataDog Monitors for demo-user service"
echo "=================================================="

# Parse command line arguments
API_KEY=""
APP_KEY=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --api-key)
            API_KEY="$2"
            shift 2
            ;;
        --app-key)
            APP_KEY="$2"
            shift 2
            ;;
        *)
            # If first argument doesn't start with --, treat as positional
            if [[ -z "$API_KEY" ]]; then
                API_KEY="$1"
            elif [[ -z "$APP_KEY" ]]; then
                APP_KEY="$1"
            fi
            shift
            ;;
    esac
done

# If API keys provided via command line, create a temporary tfvars file
if [[ -n "$API_KEY" && -n "$APP_KEY" ]]; then
    echo "🔑 Using API keys from command line arguments"
    cat >> terraform.tfvars << EOF
# DataDog API Configuration (from command line)
datadog_api_key = "$API_KEY"
datadog_app_key = "$APP_KEY"
EOF
else
    echo "🔑 Using API keys from terraform.tfvars file"
fi

# Initialize Terraform
echo "🔧 Initializing Terraform..."
terraform init

# Validate configuration
echo "✅ Validating Terraform configuration..."
terraform validate

# Show what will be created
echo "📊 Planning deployment..."
terraform plan

# Ask for confirmation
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
    
    echo ""
    echo "🔍 Next Steps:"
    echo "1. Check your DataDog dashboard to see the new monitors"
    echo "2. Verify that your demo-user service is sending metrics"
    echo "3. Test the monitors by triggering some alerts"
    echo ""
    echo "📚 Monitor Queries Created:"
    echo "- Latency: avg:web.request.duration{service:demo-user}"
    echo "- Error Rate: (sum:web.request.error{service:demo-user} / sum:web.request.hits{service:demo-user}) * 100"
    echo "- Duration: avg:web.request.duration{service:demo-user}"
    echo "- HTTP Errors: (sum:web.request.error{service:demo-user,status_code:4* OR 5*} / sum:web.request.hits{service:demo-user}) * 100"
else
    echo "❌ Deployment cancelled."
fi

# Clean up temporary tfvars file if created
if [[ "$TEMP_TFVARS" == "true" ]]; then
    echo ""
    echo "🧹 Cleaning up temporary configuration file..."
    rm -f terraform.tfvars
    echo "✅ Cleanup complete."
fi
