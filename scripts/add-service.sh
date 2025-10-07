#!/bin/bash

# Add a new service to the repository
# Usage: ./scripts/add-service.sh SERVICE_NAME

set -e

SERVICE_NAME=$1

if [[ -z "$SERVICE_NAME" ]]; then
    echo "❌ Error: Service name is required"
    echo ""
    echo "Usage: $0 SERVICE_NAME"
    echo ""
    echo "Example: $0 user-service"
    exit 1
fi

# Validate service name (alphanumeric and hyphens only)
if [[ ! "$SERVICE_NAME" =~ ^[a-z0-9-]+$ ]]; then
    echo "❌ Error: Service name must contain only lowercase letters, numbers, and hyphens"
    echo "Example: user-service, api-gateway, payment-service"
    exit 1
fi

# Check if service already exists
if [[ -d "services/$SERVICE_NAME" ]]; then
    echo "❌ Error: Service '$SERVICE_NAME' already exists"
    exit 1
fi

echo "🚀 Adding new service: $SERVICE_NAME"
echo "=================================="

# Create service directory
mkdir -p "services/$SERVICE_NAME"

# Create main.tf
cat > "services/$SERVICE_NAME/main.tf" << EOF
# ${SERVICE_NAME^} Service Monitors
# This configuration creates DataDog monitors for the $SERVICE_NAME service

terraform {
  required_version = ">= 1.0"
  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = "~> 3.0"
    }
  }
}

provider "datadog" {
  api_key  = var.datadog_api_key
  app_key  = var.datadog_app_key
  validate = true
}

# DataDog Monitors Module
module "${SERVICE_NAME//-/_}_monitors" {
  source = "../../modules/datadog-monitors"

  # Service Configuration
  service_name = "$SERVICE_NAME"
  main_metric  = "web.request"
  environment  = var.environment

  # Thresholds - Adjust these based on your service requirements
  latency_threshold_warning  = 500
  latency_threshold_critical = 1000
  error_rate_threshold_warning  = 5
  error_rate_threshold_critical = 10
  duration_threshold_warning  = 30
  duration_threshold_critical = 60

  # Notifications
  notification_channels = var.notification_channels
  monitor_tags         = concat([
    "team:backend",
    "service:$SERVICE_NAME",
    "critical:medium"
  ], var.additional_tags)
}
EOF

# Create variables.tf
cat > "services/$SERVICE_NAME/variables.tf" << EOF
variable "datadog_api_key" {
  description = "DataDog API key"
  type        = string
  sensitive   = true
}

variable "datadog_app_key" {
  description = "DataDog Application key"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment name (e.g., production, staging, development)"
  type        = string
  default     = "production"
}

variable "notification_channels" {
  description = "List of notification channels for alerts"
  type        = list(string)
  default     = ["@slack-alerts", "@pagerduty-$SERVICE_NAME"]
}

variable "additional_tags" {
  description = "Additional tags to add to all monitors"
  type        = list(string)
  default     = []
}
EOF

# Create outputs.tf
cat > "services/$SERVICE_NAME/outputs.tf" << EOF
output "${SERVICE_NAME//-/_}_monitors" {
  description = "Information about the $SERVICE_NAME service monitors"
  value = {
    service_name = module.${SERVICE_NAME//-/_}_monitors.service_name
    all_monitor_ids = module.${SERVICE_NAME//-/_}_monitors.all_monitor_ids
    validation_status = module.${SERVICE_NAME//-/_}_monitors.service_validation_status
    metrics_found = module.${SERVICE_NAME//-/_}_monitors.service_metrics_found
  }
}
EOF

# Create terraform.tfvars.example
cat > "services/$SERVICE_NAME/terraform.tfvars.example" << EOF
# DataDog API Configuration
datadog_api_key = "your-datadog-api-key-here"
datadog_app_key = "your-datadog-app-key-here"

# Environment Configuration
environment = "production"

# Notification Channels
notification_channels = ["@slack-alerts", "@pagerduty-$SERVICE_NAME"]

# Additional Tags
additional_tags = ["team:backend", "owner:your-team"]
EOF

echo "✅ Service '$SERVICE_NAME' created successfully!"
echo ""
echo "📁 Files created:"
echo "  - services/$SERVICE_NAME/main.tf"
echo "  - services/$SERVICE_NAME/variables.tf"
echo "  - services/$SERVICE_NAME/outputs.tf"
echo "  - services/$SERVICE_NAME/terraform.tfvars.example"
echo ""
echo "🔧 Next steps:"
echo "  1. Review and customize the configuration in services/$SERVICE_NAME/"
echo "  2. Adjust thresholds based on your service requirements"
echo "  3. Update notification channels and tags"
echo "  4. Test the configuration: ./scripts/deploy-service.sh $SERVICE_NAME"
echo ""
echo "📝 Don't forget to:"
echo "  - Add the service to the main.tf file if you want it deployed with all services"
echo "  - Update the outputs.tf file to include the new service"
echo "  - Test the configuration before deploying to production"
