# Single Service Example
# This example shows how to create monitors for a single service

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
module "user_service_monitors" {
  source = "../../modules/datadog-monitors"

  # Service Configuration
  service_name = "user-service"
  main_metric  = "web.request"
  environment  = "production"

  # Thresholds
  latency_threshold_warning  = 200
  latency_threshold_critical = 500
  error_rate_threshold_warning  = 2
  error_rate_threshold_critical = 5
  duration_threshold_warning  = 10
  duration_threshold_critical = 30

  # Notifications
  notification_channels = ["@slack-alerts", "@pagerduty-user-service"]
  monitor_tags         = ["team:backend", "critical:true"]
}
