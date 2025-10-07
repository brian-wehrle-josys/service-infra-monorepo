# Multi-Service Outputs
output "all_services" {
  description = "Information about all service monitors"
  value = {
    demo_user = module.demo_user_monitors.demo_user_monitors
    api_gateway = module.api_gateway_monitors.api_gateway_monitors
    payment_service = module.payment_service_monitors.payment_service_monitors
    analytics_service = module.analytics_service_monitors.analytics_service_monitors
  }
}

output "total_monitors_created" {
  description = "Total number of monitors created across all services"
  value = length(module.demo_user_monitors.demo_user_monitors.all_monitor_ids) +
          length(module.api_gateway_monitors.api_gateway_monitors.all_monitor_ids) +
          length(module.payment_service_monitors.payment_service_monitors.all_monitor_ids) +
          length(module.analytics_service_monitors.analytics_service_monitors.all_monitor_ids)
}

output "services_summary" {
  description = "Summary of all services and their monitor status"
  value = {
    demo_user = {
      service_name = module.demo_user_monitors.demo_user_monitors.service_name
      monitor_count = length(module.demo_user_monitors.demo_user_monitors.all_monitor_ids)
      validation_status = module.demo_user_monitors.demo_user_monitors.validation_status
    }
    api_gateway = {
      service_name = module.api_gateway_monitors.api_gateway_monitors.service_name
      monitor_count = length(module.api_gateway_monitors.api_gateway_monitors.all_monitor_ids)
      validation_status = module.api_gateway_monitors.api_gateway_monitors.validation_status
    }
    payment_service = {
      service_name = module.payment_service_monitors.payment_service_monitors.service_name
      monitor_count = length(module.payment_service_monitors.payment_service_monitors.all_monitor_ids)
      validation_status = module.payment_service_monitors.payment_service_monitors.validation_status
    }
    analytics_service = {
      service_name = module.analytics_service_monitors.analytics_service_monitors.service_name
      monitor_count = length(module.analytics_service_monitors.analytics_service_monitors.all_monitor_ids)
      validation_status = module.analytics_service_monitors.analytics_service_monitors.validation_status
    }
  }
}
