output "analytics_service_monitors" {
  description = "Information about the Analytics service monitors"
  value = {
    service_name = module.analytics_service_monitors.service_name
    all_monitor_ids = module.analytics_service_monitors.all_monitor_ids
    validation_status = module.analytics_service_monitors.service_validation_status
    metrics_found = module.analytics_service_monitors.service_metrics_found
  }
}
