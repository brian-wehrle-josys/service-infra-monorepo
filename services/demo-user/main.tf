# Demo User Service Monitors
# This configuration creates DataDog monitors for the demo-user service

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
module "demo_user_monitors" {
  source = "../../modules/datadog-monitors"

  # Service Configuration
  service_name = "demo-user"
  main_metric  = "web.request"
  environment  = var.environment

  # Thresholds - Optimized for user service
  latency_threshold_warning  = 200
  latency_threshold_critical = 500
  error_rate_threshold_warning  = 2
  error_rate_threshold_critical = 5
  duration_threshold_warning  = 10
  duration_threshold_critical = 30

  # Notifications
  notification_channels = var.notification_channels
  monitor_tags         = concat([
    "team:backend",
    "service:demo-user",
    "critical:medium"
  ], var.additional_tags)
}
