#!/bin/bash

# DataDog Monitors - Quick Run Script
# This script provides easy access to all deployment options

set -e

echo "🐕 DataDog Monitors for demo-user service"
echo "========================================"
echo ""

# Check if API keys are provided as environment variables
if [[ -n "$DD_API_KEY" && -n "$DD_APP_KEY" ]]; then
    echo "🔑 Using API keys from environment variables"
    echo "Running deployment with environment variables..."
    ./deploy.sh "$DD_API_KEY" "$DD_APP_KEY"
    exit 0
fi

# Show usage options
echo "Choose how you want to provide your DataDog API keys:"
echo ""
echo "1. Command line arguments (recommended for security)"
echo "2. Named arguments"
echo "3. Environment variables"
echo "4. Configuration file"
echo "5. Test configuration only"
echo ""

read -p "Enter your choice (1-5): " choice

case $choice in
    1)
        echo ""
        echo "Usage: ./deploy.sh YOUR_API_KEY YOUR_APP_KEY"
        echo ""
        read -p "Enter your DataDog API Key: " api_key
        read -p "Enter your DataDog App Key: " app_key
        echo ""
        ./deploy.sh "$api_key" "$app_key"
        ;;
    2)
        echo ""
        echo "Usage: ./deploy.sh --api-key YOUR_API_KEY --app-key YOUR_APP_KEY"
        echo ""
        read -p "Enter your DataDog API Key: " api_key
        read -p "Enter your DataDog App Key: " app_key
        echo ""
        ./deploy.sh --api-key "$api_key" --app-key "$app_key"
        ;;
    3)
        echo ""
        echo "Set environment variables and run:"
        echo "  export DD_API_KEY='your-api-key'"
        echo "  export DD_APP_KEY='your-app-key'"
        echo "  ./run.sh"
        echo ""
        echo "Or run directly:"
        echo "  DD_API_KEY='your-api-key' DD_APP_KEY='your-app-key' ./run.sh"
        ;;
    4)
        echo ""
        echo "Edit terraform.tfvars with your API keys, then run:"
        echo "  ./deploy.sh"
        echo ""
        echo "Or test first:"
        echo "  ./test-config.sh"
        ;;
    5)
        echo ""
        echo "Testing configuration only..."
        echo ""
        read -p "Enter your DataDog API Key: " api_key
        read -p "Enter your DataDog App Key: " app_key
        echo ""
        ./test-config.sh "$api_key" "$app_key"
        ;;
    *)
        echo "❌ Invalid choice. Please run the script again and choose 1-5."
        exit 1
        ;;
esac

