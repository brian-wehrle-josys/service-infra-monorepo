#!/bin/bash

# List all available services and their status
# Usage: ./scripts/list-services.sh

set -e

echo "📋 Available Services"
echo "===================="
echo ""

for service_dir in services/*/; do
    if [[ -d "$service_dir" ]]; then
        service_name=$(basename "$service_dir")
        echo "🔧 Service: $service_name"
        
        # Check if service has terraform files
        if [[ -f "$service_dir/main.tf" ]]; then
            echo "   ✅ Terraform configuration found"
        else
            echo "   ❌ No Terraform configuration"
        fi
        
        # Check if service has variables
        if [[ -f "$service_dir/variables.tf" ]]; then
            echo "   ✅ Variables defined"
        else
            echo "   ❌ No variables file"
        fi
        
        # Check if service has example config
        if [[ -f "$service_dir/terraform.tfvars.example" ]]; then
            echo "   ✅ Example configuration available"
        else
            echo "   ❌ No example configuration"
        fi
        
        echo ""
    fi
done

echo "📊 Service Statistics:"
echo "  Total services: $(ls services/ | wc -l)"
echo "  Configured services: $(find services/ -name "main.tf" | wc -l)"
echo "  Services with examples: $(find services/ -name "terraform.tfvars.example" | wc -l)"
echo ""

echo "🚀 Quick Deploy Commands:"
echo "  Deploy all services: ./scripts/deploy-all.sh"
echo "  Deploy specific service: ./scripts/deploy-service.sh SERVICE_NAME"
echo "  Deploy with API keys: ./scripts/deploy-service.sh SERVICE_NAME API_KEY APP_KEY"
echo ""

echo "📁 Service Directories:"
ls -la services/ | grep "^d" | awk '{print "  " $9}' | grep -v "^  $"
