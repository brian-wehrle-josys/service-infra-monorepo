# Multi-Service DataDog Monitors Repository

This repository contains DataDog monitor configurations for multiple services in a microservices architecture. Each service has its own monitoring configuration with service-specific thresholds and alerting rules.

## Features

- **Multi-Service Architecture**: Each service has its own monitoring configuration
- **Service-Specific Thresholds**: Different alert thresholds based on service criticality
- **Reusable Module**: Consistent monitoring patterns across all services
- **Latency Monitoring**: Tracks response times and alerts when thresholds are exceeded
- **Error Rate Monitoring**: Monitors error rates and alerts on high error percentages
- **Duration Monitoring**: Tracks long-running requests
- **HTTP Error Monitoring**: Specifically monitors 4xx/5xx HTTP status codes
- **Environment Tagging**: Automatic tagging for environment and service identification
- **Service Validation**: Automatically validates that services exist in DataDog before creating monitors
- **Management Scripts**: Easy deployment and management of individual or all services

## Prerequisites

- Terraform >= 1.0
- DataDog account with API and App keys
- DataDog Terraform provider
- **Service must exist in DataDog**: The service must be sending metrics to DataDog with the specified service name and metric before running Terraform

## Usage

### 1. Clone and Initialize

```bash
git clone <repository-url>
cd microservice-infra
terraform init
```

### 2. Configure Variables

Copy the example variables file and customize it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your configuration:

```hcl
# DataDog API Configuration
datadog_api_key = "your-datadog-api-key-here"
datadog_app_key = "your-datadog-app-key-here"

# Service Configuration
service_name = "my-web-service"
main_metric  = "web.request"
environment  = "production"

# Notification Channels (optional)
notification_channels = ["@slack-my-channel", "@pagerduty-my-service"]

# Thresholds
latency_threshold_warning  = 500
latency_threshold_critical = 1000
error_rate_threshold_warning  = 5
error_rate_threshold_critical = 10
duration_threshold_warning  = 30
duration_threshold_critical = 60
```

### 3. Deploy

```bash
terraform plan
terraform apply
```

## Configuration

### Required Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `datadog_api_key` | DataDog API key | `string` | - |
| `datadog_app_key` | DataDog Application key | `string` | - |

### Optional Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `service_name` | Name of the service to monitor | `string` | `"my-service"` |
| `main_metric` | Main metric name for monitoring | `string` | `"web.request"` |
| `environment` | Environment name | `string` | `"production"` |
| `notification_channels` | List of notification channels | `list(string)` | `[]` |
| `latency_threshold_warning` | Latency warning threshold (ms) | `number` | `500` |
| `latency_threshold_critical` | Latency critical threshold (ms) | `number` | `1000` |
| `error_rate_threshold_warning` | Error rate warning threshold (%) | `number` | `5` |
| `error_rate_threshold_critical` | Error rate critical threshold (%) | `number` | `10` |
| `duration_threshold_warning` | Duration warning threshold (s) | `number` | `30` |
| `duration_threshold_critical` | Duration critical threshold (s) | `number` | `60` |

## Monitors Created

This module creates the following DataDog monitors:

1. **Latency Monitor**: `{service_name} - High Latency`
   - Monitors: `avg:web.request.duration{service:service_name}`
   - Alerts when average latency exceeds thresholds

2. **Error Rate Monitor**: `{service_name} - High Error Rate`
   - Monitors: Error rate percentage based on error vs total hits
   - Alerts when error rate exceeds thresholds

3. **Duration Monitor**: `{service_name} - Long Duration`
   - Monitors: `avg:web.request.duration{service:service_name}`
   - Alerts when request duration exceeds thresholds

4. **HTTP Errors Monitor**: `{service_name} - HTTP Errors`
   - Monitors: 4xx/5xx HTTP status code error rate
   - Alerts when HTTP error rate exceeds thresholds

## Outputs

| Output | Description |
|--------|-------------|
| `latency_monitor_id` | ID of the latency monitor |
| `error_rate_monitor_id` | ID of the error rate monitor |
| `duration_monitor_id` | ID of the duration monitor |
| `http_errors_monitor_id` | ID of the HTTP errors monitor |
| `all_monitor_ids` | List of all monitor IDs |
| `service_name` | Name of the monitored service |
| `main_metric` | Main metric being monitored |
| `service_validation_status` | Status of service validation |
| `service_metrics_found` | Number of metrics found for the service |

## Repository Structure

```
├── services/                    # Individual service configurations
│   ├── demo-user/              # Demo user service monitors
│   ├── api-gateway/            # API Gateway service monitors
│   ├── payment-service/        # Payment service monitors
│   └── analytics-service/      # Analytics service monitors
├── modules/                    # Reusable Terraform modules
│   └── datadog-monitors/       # Core monitoring module
├── scripts/                    # Management scripts
│   ├── deploy-service.sh       # Deploy specific service
│   ├── deploy-all.sh          # Deploy all services
│   ├── list-services.sh       # List available services
│   └── add-service.sh         # Add new service
└── examples/                   # Usage examples
```

## Quick Start

### Deploy All Services
```bash
# Deploy all services with API keys
./scripts/deploy-all.sh YOUR_API_KEY YOUR_APP_KEY

# Or create terraform.tfvars and deploy
./scripts/deploy-all.sh
```

### Deploy Specific Service
```bash
# Deploy demo-user service
./scripts/deploy-service.sh demo-user YOUR_API_KEY YOUR_APP_KEY

# Deploy payment service (most critical)
./scripts/deploy-service.sh payment-service YOUR_API_KEY YOUR_APP_KEY
```

### List Available Services
```bash
./scripts/list-services.sh
```

### Add New Service
```bash
./scripts/add-service.sh my-new-service
```

## Services Overview

### Demo User Service
- **Criticality**: Medium
- **Latency**: 200ms warning, 500ms critical
- **Error Rate**: 2% warning, 5% critical
- **Team**: Backend
- **Tags**: `team:backend`, `critical:medium`

### API Gateway Service
- **Criticality**: High
- **Latency**: 100ms warning, 200ms critical
- **Error Rate**: 1% warning, 2% critical
- **Team**: Platform
- **Tags**: `team:platform`, `critical:true`, `tier:gateway`

### Payment Service
- **Criticality**: Critical
- **Latency**: 50ms warning, 100ms critical
- **Error Rate**: 0.1% warning, 0.5% critical
- **Team**: Payments
- **Tags**: `team:payments`, `critical:true`, `compliance:pci`, `tier:payment`

### Analytics Service
- **Criticality**: Low
- **Latency**: 2000ms warning, 5000ms critical
- **Error Rate**: 10% warning, 20% critical
- **Team**: Data
- **Tags**: `team:data`, `critical:false`, `tier:analytics`

## Module Usage

### Using the Module Directly

```hcl
module "my_service_monitors" {
  source = "./modules/datadog-monitors"

  # Service Configuration
  service_name = "my-api"
  main_metric  = "api.request"
  environment  = "production"

  # Thresholds
  latency_threshold_warning  = 200
  latency_threshold_critical = 500
  error_rate_threshold_warning  = 2
  error_rate_threshold_critical = 5
  duration_threshold_warning  = 10
  duration_threshold_critical = 30

  # Notifications
  notification_channels = ["@slack-alerts", "@pagerduty-my-service"]
  monitor_tags         = ["team:backend", "critical:true"]
}
```

### Multiple Services Example

```hcl
# User Service
module "user_service_monitors" {
  source = "./modules/datadog-monitors"
  
  service_name = "user-service"
  main_metric  = "web.request"
  environment  = "production"
  
  latency_threshold_warning  = 200
  latency_threshold_critical = 400
  error_rate_threshold_warning  = 1
  error_rate_threshold_critical = 3
  
  notification_channels = ["@slack-alerts", "@pagerduty-user-service"]
  monitor_tags         = ["team:backend", "critical:true"]
}

# Payment Service
module "payment_service_monitors" {
  source = "./modules/datadog-monitors"
  
  service_name = "payment-service"
  main_metric  = "web.request"
  environment  = "production"
  
  # More strict thresholds for payment service
  latency_threshold_warning  = 100
  latency_threshold_critical = 200
  error_rate_threshold_warning  = 0.5
  error_rate_threshold_critical = 1
  
  notification_channels = ["@slack-alerts", "@pagerduty-payment-service", "@oncall-payment"]
  monitor_tags         = ["team:backend", "critical:true", "compliance:pci"]
}
```

### Advanced Usage with Custom Thresholds

```hcl
module "datadog_monitors" {
  source = "./"

  datadog_api_key = var.datadog_api_key
  datadog_app_key = var.datadog_app_key
  
  service_name = "my-api"
  main_metric  = "api.request"
  environment  = "production"
  
  notification_channels = ["@slack-alerts", "@pagerduty-critical"]
  
  latency_threshold_warning  = 200
  latency_threshold_critical = 500
  
  error_rate_threshold_warning  = 2
  error_rate_threshold_critical = 5
  
  duration_threshold_warning  = 10
  duration_threshold_critical = 30
}
```

## Service Validation

This module includes built-in validation to ensure the service exists in DataDog before creating monitors:

1. **Pre-flight Check**: Terraform queries DataDog to verify that metrics exist for the specified service name and metric
2. **Validation Failure**: If no metrics are found, Terraform will fail with a clear error message
3. **Provider Validation**: The DataDog provider is configured with `validate = true` to catch query errors during the plan phase

### Validation Requirements

Before running `terraform apply`, ensure your service is:
- Sending metrics to DataDog with the correct service name tag
- Using the specified metric name (default: `web.request`)
- Has been running long enough to generate metric data

### Validation Error Example

If the service doesn't exist, you'll see an error like:
```
Error: Service 'my-service' with metric 'web.request' does not exist in DataDog. 
Please ensure the service is sending metrics before creating monitors.
```

## DataDog Metric Requirements

This module assumes your application is sending the following metrics to DataDog:

- `web.request.duration` - Request duration in milliseconds
- `web.request.hits` - Total number of requests
- `web.request.error` - Number of error requests
- `web.request.error` with `status_code` tags for 4xx/5xx errors

**Important**: These metrics must exist in DataDog before running Terraform, or the validation will fail.

## Security Notes

- Store your DataDog API keys securely (e.g., using Terraform Cloud, AWS Secrets Manager, or similar)
- Never commit `terraform.tfvars` files with real credentials to version control
- Consider using environment variables for sensitive data

## Troubleshooting

### Common Issues

1. **Authentication Errors**: Verify your DataDog API and App keys are correct
2. **Metric Not Found**: Ensure your application is sending the expected metrics to DataDog
3. **Monitor Not Triggering**: Check that the metric names and tags match your application's implementation

### Validation

You can validate your configuration by running:

```bash
terraform validate
```

## Examples

This project includes several examples to help you get started:

### Single Service Example
```bash
cd examples/single-service
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your API keys
terraform init
terraform plan
terraform apply
```

### Multiple Services Example
```bash
cd examples/multiple-services
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your API keys
terraform init
terraform plan
terraform apply
```

## Management Scripts

This repository includes several management scripts:

- `scripts/deploy-service.sh` - Deploy monitors for a specific service
- `scripts/deploy-all.sh` - Deploy monitors for all services
- `scripts/list-services.sh` - List all available services and their status
- `scripts/add-service.sh` - Add a new service to the repository
- `deploy.sh` - Legacy deployment script (for backward compatibility)
- `test-config.sh` - Configuration validation script
- `run.sh` - Interactive setup script

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with `terraform plan`
5. Submit a pull request

## License

This project is licensed under the MIT License.
