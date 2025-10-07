# Payment Service Monitors
# This configuration creates DataDog monitors for the Payment service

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
module "payment_service_monitors" {
  source = "../../modules/datadog-monitors"

  # Service Configuration
  service_name = "payment-service"
  main_metric  = "web.request"
  environment  = var.environment

  # Thresholds - Payment service is very critical, so very strict thresholds
  latency_threshold_warning  = 50
  latency_threshold_critical = 100
  error_rate_threshold_warning  = 0.1
  error_rate_threshold_critical = 0.5
  duration_threshold_warning  = 2
  duration_threshold_critical = 5

  # Notifications
  notification_channels = var.notification_channels
  monitor_tags         = concat([
    "team:payments",
    "service:payment-service",
    "critical:true",
    "compliance:pci",
    "tier:payment"
  ], var.additional_tags)
}
