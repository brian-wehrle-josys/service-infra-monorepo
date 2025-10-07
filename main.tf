terraform {
  required_version = ">= 1.0"
  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = "~> 3.0"
    }
  }
}

provider "datadog" {
  api_key  = var.datadog_api_key
  app_key  = var.datadog_app_key
  validate = true
}

# Multi-Service DataDog Monitors
# This configuration creates monitors for all services in the repository

# Demo User Service
module "demo_user_monitors" {
  source = "./services/demo-user"

  datadog_api_key = var.datadog_api_key
  datadog_app_key = var.datadog_app_key
  environment     = var.environment
  notification_channels = var.notification_channels
  additional_tags = var.additional_tags
}

# API Gateway Service
module "api_gateway_monitors" {
  source = "./services/api-gateway"

  datadog_api_key = var.datadog_api_key
  datadog_app_key = var.datadog_app_key
  environment     = var.environment
  notification_channels = var.notification_channels
  additional_tags = var.additional_tags
}

# Payment Service
module "payment_service_monitors" {
  source = "./services/payment-service"

  datadog_api_key = var.datadog_api_key
  datadog_app_key = var.datadog_app_key
  environment     = var.environment
  notification_channels = var.notification_channels
  additional_tags = var.additional_tags
}

# Analytics Service
module "analytics_service_monitors" {
  source = "./services/analytics-service"

  datadog_api_key = var.datadog_api_key
  datadog_app_key = var.datadog_app_key
  environment     = var.environment
  notification_channels = var.notification_channels
  additional_tags = var.additional_tags
}
