# API Gateway Service Monitors
# This configuration creates DataDog monitors for the API Gateway service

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
module "api_gateway_monitors" {
  source = "../../modules/datadog-monitors"

  # Service Configuration
  service_name = "api-gateway"
  main_metric  = "web.request"
  environment  = var.environment

  # Thresholds - API Gateway is critical, so stricter thresholds
  latency_threshold_warning  = 100
  latency_threshold_critical = 200
  error_rate_threshold_warning  = 1
  error_rate_threshold_critical = 2
  duration_threshold_warning  = 5
  duration_threshold_critical = 15

  # Notifications
  notification_channels = var.notification_channels
  monitor_tags         = concat([
    "team:platform",
    "service:api-gateway",
    "critical:true",
    "tier:gateway"
  ], var.additional_tags)
}
