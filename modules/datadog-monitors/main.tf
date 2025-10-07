# DataDog Monitors Module
# This module creates DataDog monitors for a service

# Data source to check if service metrics exist
data "datadog_metrics" "service_metrics" {
  name = "${var.main_metric}.duration"
  tags = ["service:${var.service_name}"]
}

# Local validation to check if service exists
locals {
  service_exists = length(data.datadog_metrics.service_metrics.metrics) > 0
}

# Validation resource that will fail if service doesn't exist
resource "null_resource" "validate_service_exists" {
  count = local.service_exists ? 0 : 1

  provisioner "local-exec" {
    command = "echo 'ERROR: Service '${var.service_name}' with metric '${var.main_metric}' does not exist in DataDog. Please ensure the service is sending metrics before creating monitors.' && exit 1"
  }
}
