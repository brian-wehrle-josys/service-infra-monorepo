output "demo_user_monitors" {
  description = "Information about the demo-user service monitors"
  value = {
    service_name = module.demo_user_monitors.service_name
    all_monitor_ids = module.demo_user_monitors.all_monitor_ids
    validation_status = module.demo_user_monitors.service_validation_status
    metrics_found = module.demo_user_monitors.service_metrics_found
  }
}

output "monitor_details" {
  description = "Detailed information about each monitor"
  value = {
    latency = {
      id = module.demo_user_monitors.latency_monitor_id
      name = module.demo_user_monitors.latency_monitor_name
    }
    error_rate = {
      id = module.demo_user_monitors.error_rate_monitor_id
      name = module.demo_user_monitors.error_rate_monitor_name
    }
    duration = {
      id = module.demo_user_monitors.duration_monitor_id
      name = module.demo_user_monitors.duration_monitor_name
    }
    http_errors = {
      id = module.demo_user_monitors.http_errors_monitor_id
      name = module.demo_user_monitors.http_errors_monitor_name
    }
  }
}
