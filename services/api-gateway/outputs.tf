output "api_gateway_monitors" {
  description = "Information about the API Gateway service monitors"
  value = {
    service_name = module.api_gateway_monitors.service_name
    all_monitor_ids = module.api_gateway_monitors.all_monitor_ids
    validation_status = module.api_gateway_monitors.service_validation_status
    metrics_found = module.api_gateway_monitors.service_metrics_found
  }
}
