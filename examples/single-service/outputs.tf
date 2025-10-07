output "user_service_monitors" {
  description = "Information about the user service monitors"
  value = {
    service_name = module.user_service_monitors.service_name
    all_monitor_ids = module.user_service_monitors.all_monitor_ids
    validation_status = module.user_service_monitors.service_validation_status
  }
}
