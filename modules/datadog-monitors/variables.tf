variable "service_name" {
  description = "Name of the service to monitor"
  type        = string
}

variable "main_metric" {
  description = "Main metric name for monitoring"
  type        = string
  default     = "web.request"
}

variable "environment" {
  description = "Environment name (e.g., production, staging, development)"
  type        = string
  default     = "production"
}

variable "latency_threshold_warning" {
  description = "Latency threshold for warning alert (in milliseconds)"
  type        = number
  default     = 500
}

variable "latency_threshold_critical" {
  description = "Latency threshold for critical alert (in milliseconds)"
  type        = number
  default     = 1000
}

variable "error_rate_threshold_warning" {
  description = "Error rate threshold for warning alert (percentage)"
  type        = number
  default     = 5
}

variable "error_rate_threshold_critical" {
  description = "Error rate threshold for critical alert (percentage)"
  type        = number
  default     = 10
}

variable "duration_threshold_warning" {
  description = "Duration threshold for warning alert (in seconds)"
  type        = number
  default     = 30
}

variable "duration_threshold_critical" {
  description = "Duration threshold for critical alert (in seconds)"
  type        = number
  default     = 60
}

variable "notification_channels" {
  description = "List of notification channels for alerts"
  type        = list(string)
  default     = []
}

variable "monitor_tags" {
  description = "Additional tags to add to all monitors"
  type        = list(string)
  default     = []
}
