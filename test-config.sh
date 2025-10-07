#!/bin/bash

# Test Configuration Script for demo-user service
# This script validates the Terraform configuration without applying changes
#
# Usage:
#   ./test-config.sh [API_KEY] [APP_KEY]
#   ./test-config.sh --api-key YOUR_API_KEY --app-key YOUR_APP_KEY
#   ./test-config.sh (will use terraform.tfvars or prompt for keys)

set -e

echo "🧪 Testing DataDog Monitors Configuration for demo-user service"
echo "=============================================================="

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
    cat > terraform.tfvars << EOF
# DataDog API Configuration (from command line)
datadog_api_key = "$API_KEY"
datadog_app_key = "$APP_KEY"

# Service Configuration for demo-user service
service_name = "demo-user"
main_metric  = "web.request"
environment  = "production"

# Notification Channels (optional)
notification_channels = ["@slack-alerts", "@pagerduty-demo-user"]

# Latency Thresholds (in milliseconds)
latency_threshold_warning  = 200
latency_threshold_critical = 500

# Error Rate Thresholds (in percentage)
error_rate_threshold_warning  = 2
error_rate_threshold_critical = 5

# Duration Thresholds (in seconds)
duration_threshold_warning  = 10
duration_threshold_critical = 30
EOF
    TEMP_TFVARS=true
elif [[ -f "terraform.tfvars" ]]; then
    echo "📄 Using existing terraform.tfvars file"
    TEMP_TFVARS=false
else
    echo "❌ Error: No API keys provided and terraform.tfvars not found!"
    echo ""
    echo "Usage options:"
    echo "  1. Command line: ./test-config.sh YOUR_API_KEY YOUR_APP_KEY"
    echo "  2. Named args:   ./test-config.sh --api-key YOUR_API_KEY --app-key YOUR_APP_KEY"
    echo "  3. Config file:  Create terraform.tfvars with your API keys"
    echo ""
    echo "For security, we recommend using command line arguments."
    exit 1
fi

echo "📋 Configuration Summary:"
echo "------------------------"
grep -E "^(service_name|main_metric|environment|.*_threshold)" terraform.tfvars | sed 's/^/  /'
echo ""

# Initialize Terraform
echo "🔧 Initializing Terraform..."
terraform init

# Validate configuration
echo "✅ Validating Terraform configuration..."
if terraform validate; then
    echo "✅ Configuration is valid!"
else
    echo "❌ Configuration validation failed!"
    exit 1
fi

# Format check
echo "🎨 Checking Terraform formatting..."
if terraform fmt -check; then
    echo "✅ Code is properly formatted!"
else
    echo "⚠️  Code formatting issues found. Running terraform fmt..."
    terraform fmt
    echo "✅ Code has been formatted!"
fi

# Show what would be created (dry run)
echo "📊 Planning deployment (dry run)..."
if terraform plan -out=tfplan; then
    echo "✅ Plan created successfully!"
    echo ""
    echo "📈 Resources that will be created:"
    terraform show -no-color tfplan | grep -E "^(Plan:|# |  # )" | head -20
    echo ""
    echo "🔍 Monitor Details:"
    echo "  - Service: demo-user"
    echo "  - Metric: web.request"
    echo "  - Environment: production"
    echo "  - Latency Warning: 200ms, Critical: 500ms"
    echo "  - Error Rate Warning: 2%, Critical: 5%"
    echo "  - Duration Warning: 10s, Critical: 30s"
    echo ""
    echo "✅ Configuration test passed! Ready for deployment."
    echo "Run './deploy.sh' to deploy the monitors."
else
    echo "❌ Plan failed! Check your configuration and DataDog API keys."
    exit 1
fi

# Clean up plan file
rm -f tfplan

# Clean up temporary tfvars file if created
if [[ "$TEMP_TFVARS" == "true" ]]; then
    echo ""
    echo "🧹 Cleaning up temporary configuration file..."
    rm -f terraform.tfvars
    echo "✅ Cleanup complete."
fi
