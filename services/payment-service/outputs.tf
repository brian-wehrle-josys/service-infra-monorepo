output "payment_service_monitors" {
  description = "Information about the Payment service monitors"
  value = {
    service_name = module.payment_service_monitors.service_name
    all_monitor_ids = module.payment_service_monitors.all_monitor_ids
    validation_status = module.payment_service_monitors.service_validation_status
    metrics_found = module.payment_service_monitors.service_metrics_found
  }
}
