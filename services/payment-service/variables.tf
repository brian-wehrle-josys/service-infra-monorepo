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
  default     = ["@slack-alerts", "@pagerduty-payment-service", "@oncall-payments", "@executive-alerts"]
}

variable "additional_tags" {
  description = "Additional tags to add to all monitors"
  type        = list(string)
  default     = []
}
