output "all_services_monitors" {
  description = "Information about all service monitors"
  value = {
    user_service = {
      service_name = module.user_service_monitors.service_name
      monitor_ids = module.user_service_monitors.all_monitor_ids
      validation_status = module.user_service_monitors.service_validation_status
    }
    payment_service = {
      service_name = module.payment_service_monitors.service_name
      monitor_ids = module.payment_service_monitors.all_monitor_ids
      validation_status = module.payment_service_monitors.service_validation_status
    }
    analytics_service = {
      service_name = module.analytics_service_monitors.service_name
      monitor_ids = module.analytics_service_monitors.all_monitor_ids
      validation_status = module.analytics_service_monitors.service_validation_status
    }
    notification_service = {
      service_name = module.notification_service_monitors.service_name
      monitor_ids = module.notification_service_monitors.all_monitor_ids
      validation_status = module.notification_service_monitors.service_validation_status
    }
  }
}

output "total_monitors_created" {
  description = "Total number of monitors created across all services"
  value = length(module.user_service_monitors.all_monitor_ids) +
          length(module.payment_service_monitors.all_monitor_ids) +
          length(module.analytics_service_monitors.all_monitor_ids) +
          length(module.notification_service_monitors.all_monitor_ids)
}
