# Analytics Service Monitors
# This configuration creates DataDog monitors for the Analytics service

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
module "analytics_service_monitors" {
  source = "../../modules/datadog-monitors"

  # Service Configuration
  service_name = "analytics-service"
  main_metric  = "web.request"
  environment  = var.environment

  # Thresholds - Analytics service is less critical, so relaxed thresholds
  latency_threshold_warning  = 2000
  latency_threshold_critical = 5000
  error_rate_threshold_warning  = 10
  error_rate_threshold_critical = 20
  duration_threshold_warning  = 60
  duration_threshold_critical = 120

  # Notifications
  notification_channels = var.notification_channels
  monitor_tags         = concat([
    "team:data",
    "service:analytics-service",
    "critical:false",
    "tier:analytics"
  ], var.additional_tags)
}
