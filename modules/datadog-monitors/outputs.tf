output "latency_monitor_id" {
  description = "ID of the latency monitor"
  value       = datadog_monitor.latency.id
}

output "latency_monitor_name" {
  description = "Name of the latency monitor"
  value       = datadog_monitor.latency.name
}

output "error_rate_monitor_id" {
  description = "ID of the error rate monitor"
  value       = datadog_monitor.error_rate.id
}

output "error_rate_monitor_name" {
  description = "Name of the error rate monitor"
  value       = datadog_monitor.error_rate.name
}

output "duration_monitor_id" {
  description = "ID of the duration monitor"
  value       = datadog_monitor.duration.id
}

output "duration_monitor_name" {
  description = "Name of the duration monitor"
  value       = datadog_monitor.duration.name
}

output "http_errors_monitor_id" {
  description = "ID of the HTTP errors monitor"
  value       = datadog_monitor.http_errors.id
}

output "http_errors_monitor_name" {
  description = "Name of the HTTP errors monitor"
  value       = datadog_monitor.http_errors.name
}

output "all_monitor_ids" {
  description = "List of all monitor IDs"
  value = [
    datadog_monitor.latency.id,
    datadog_monitor.error_rate.id,
    datadog_monitor.duration.id,
    datadog_monitor.http_errors.id
  ]
}

output "service_name" {
  description = "Name of the monitored service"
  value       = var.service_name
}

output "main_metric" {
  description = "Main metric being monitored"
  value       = var.main_metric
}

output "service_validation_status" {
  description = "Status of service validation"
  value       = local.service_exists ? "Service exists and validated" : "Service validation failed"
}

output "service_metrics_found" {
  description = "Number of metrics found for the service"
  value       = length(data.datadog_metrics.service_metrics.metrics)
}
