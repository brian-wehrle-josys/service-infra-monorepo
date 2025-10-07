# Multiple Services Example
# This example shows how to create monitors for multiple services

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

# User Service Monitors
module "user_service_monitors" {
  source = "../../modules/datadog-monitors"

  service_name = "user-service"
  main_metric  = "web.request"
  environment  = "production"

  # User service is critical, so lower thresholds
  latency_threshold_warning  = 200
  latency_threshold_critical = 400
  error_rate_threshold_warning  = 1
  error_rate_threshold_critical = 3
  duration_threshold_warning  = 5
  duration_threshold_critical = 15

  notification_channels = ["@slack-alerts", "@pagerduty-user-service"]
  monitor_tags         = ["team:backend", "critical:true", "service_type:api"]
}

# Payment Service Monitors
module "payment_service_monitors" {
  source = "../../modules/datadog-monitors"

  service_name = "payment-service"
  main_metric  = "web.request"
  environment  = "production"

  # Payment service is very critical, so even lower thresholds
  latency_threshold_warning  = 100
  latency_threshold_critical = 200
  error_rate_threshold_warning  = 0.5
  error_rate_threshold_critical = 1
  duration_threshold_warning  = 3
  duration_threshold_critical = 10

  notification_channels = ["@slack-alerts", "@pagerduty-payment-service", "@oncall-payment"]
  monitor_tags         = ["team:backend", "critical:true", "service_type:payment", "compliance:pci"]
}

# Analytics Service Monitors
module "analytics_service_monitors" {
  source = "../../modules/datadog-monitors"

  service_name = "analytics-service"
  main_metric  = "web.request"
  environment  = "production"

  # Analytics service is less critical, so higher thresholds
  latency_threshold_warning  = 1000
  latency_threshold_critical = 2000
  error_rate_threshold_warning  = 5
  error_rate_threshold_critical = 10
  duration_threshold_warning  = 30
  duration_threshold_critical = 60

  notification_channels = ["@slack-analytics"]
  monitor_tags         = ["team:data", "critical:false", "service_type:analytics"]
}

# Notification Service Monitors
module "notification_service_monitors" {
  source = "../../modules/datadog-monitors"

  service_name = "notification-service"
  main_metric  = "web.request"
  environment  = "production"

  # Notification service has medium criticality
  latency_threshold_warning  = 500
  latency_threshold_critical = 1000
  error_rate_threshold_warning  = 3
  error_rate_threshold_critical = 7
  duration_threshold_warning  = 15
  duration_threshold_critical = 30

  notification_channels = ["@slack-alerts", "@pagerduty-notification-service"]
  monitor_tags         = ["team:backend", "critical:medium", "service_type:notification"]
}
