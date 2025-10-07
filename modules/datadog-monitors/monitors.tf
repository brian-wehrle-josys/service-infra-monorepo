# Latency Monitor
resource "datadog_monitor" "latency" {
  depends_on = [null_resource.validate_service_exists]
  name               = "${var.service_name} - High Latency"
  type               = "metric alert"
  query              = "avg(last_5m):avg:${var.main_metric}.duration{service:${var.service_name}} by {service} > ${var.latency_threshold_critical}"
  message            = "High latency detected for ${var.service_name}. Current value: {{value}}ms. Threshold: ${var.latency_threshold_critical}ms. @${join(" @", var.notification_channels)}"
  escalation_message = "High latency escalation for ${var.service_name}. Current value: {{value}}ms. Threshold: ${var.latency_threshold_critical}ms. @${join(" @", var.notification_channels)}"

  monitor_thresholds {
    warning  = var.latency_threshold_warning
    critical = var.latency_threshold_critical
  }

  tags = concat([
    "service:${var.service_name}",
    "environment:${var.environment}",
    "monitor_type:latency"
  ], var.monitor_tags)

  notify_no_data    = false
  new_host_delay    = 300
  new_group_delay   = 300
  renotify_interval = 0
  require_full_window = true
  timeout_h         = 24
}

# Error Rate Monitor
resource "datadog_monitor" "error_rate" {
  depends_on = [null_resource.validate_service_exists]
  name               = "${var.service_name} - High Error Rate"
  type               = "metric alert"
  query              = "avg(last_5m):( sum:${var.main_metric}.error{service:${var.service_name}} by {service} / sum:${var.main_metric}.hits{service:${var.service_name}} by {service} ) * 100 > ${var.error_rate_threshold_critical}"
  message            = "High error rate detected for ${var.service_name}. Current value: {{value}}%. Threshold: ${var.error_rate_threshold_critical}%. @${join(" @", var.notification_channels)}"
  escalation_message = "High error rate escalation for ${var.service_name}. Current value: {{value}}%. Threshold: ${var.error_rate_threshold_critical}%. @${join(" @", var.notification_channels)}"

  monitor_thresholds {
    warning  = var.error_rate_threshold_warning
    critical = var.error_rate_threshold_critical
  }

  tags = concat([
    "service:${var.service_name}",
    "environment:${var.environment}",
    "monitor_type:error_rate"
  ], var.monitor_tags)

  notify_no_data    = false
  new_host_delay    = 300
  new_group_delay   = 300
  renotify_interval = 0
  require_full_window = true
  timeout_h         = 24
}

# Duration Monitor (for long-running requests)
resource "datadog_monitor" "duration" {
  depends_on = [null_resource.validate_service_exists]
  name               = "${var.service_name} - Long Duration"
  type               = "metric alert"
  query              = "avg(last_5m):avg:${var.main_metric}.duration{service:${var.service_name}} by {service} > ${var.duration_threshold_critical}"
  message            = "Long duration detected for ${var.service_name}. Current value: {{value}}s. Threshold: ${var.duration_threshold_critical}s. @${join(" @", var.notification_channels)}"
  escalation_message = "Long duration escalation for ${var.service_name}. Current value: {{value}}s. Threshold: ${var.duration_threshold_critical}s. @${join(" @", var.notification_channels)}"

  monitor_thresholds {
    warning  = var.duration_threshold_warning
    critical = var.duration_threshold_critical
  }

  tags = concat([
    "service:${var.service_name}",
    "environment:${var.environment}",
    "monitor_type:duration"
  ], var.monitor_tags)

  notify_no_data    = false
  new_host_delay    = 300
  new_group_delay   = 300
  renotify_interval = 0
  require_full_window = true
  timeout_h         = 24
}

# Additional monitor for 4xx/5xx HTTP status codes
resource "datadog_monitor" "http_errors" {
  depends_on = [null_resource.validate_service_exists]
  name               = "${var.service_name} - HTTP Errors"
  type               = "metric alert"
  query              = "avg(last_5m):( sum:${var.main_metric}.error{service:${var.service_name},status_code:4* OR status_code:5*} by {service} / sum:${var.main_metric}.hits{service:${var.service_name}} by {service} ) * 100 > ${var.error_rate_threshold_critical}"
  message            = "HTTP errors detected for ${var.service_name}. Current value: {{value}}%. Threshold: ${var.error_rate_threshold_critical}%. @${join(" @", var.notification_channels)}"
  escalation_message = "HTTP errors escalation for ${var.service_name}. Current value: {{value}}%. Threshold: ${var.error_rate_threshold_critical}%. @${join(" @", var.notification_channels)}"

  monitor_thresholds {
    warning  = var.error_rate_threshold_warning
    critical = var.error_rate_threshold_critical
  }

  tags = concat([
    "service:${var.service_name}",
    "environment:${var.environment}",
    "monitor_type:http_errors"
  ], var.monitor_tags)

  notify_no_data    = false
  new_host_delay    = 300
  new_group_delay   = 300
  renotify_interval = 0
  require_full_window = true
  timeout_h         = 24
}
