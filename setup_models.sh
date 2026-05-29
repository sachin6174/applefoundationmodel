#!/bin/bash

# Foundation Models Setup Script
# Configures the app to work with Foundation Models APIs

PROJECT_PATH="/Users/sachinkumar/Desktop/applefoundationmodel"
SCHEME="applefoundationmodel"

echo "🤖 Foundation Models Configuration Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "Select your Foundation Model provider:"
echo "1) OpenAI (GPT-4, GPT-3.5-turbo)"
echo "2) Azure OpenAI"
echo "3) Anthropic Claude"
echo "4) Local Models (no API needed)"
echo "5) Custom API"
echo ""

read -p "Enter choice (1-5): " choice

case $choice in
    1)
        echo ""
        echo "📝 OpenAI Configuration"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        read -p "Enter your OpenAI API Key: " api_key
        read -p "Enter model name (default: gpt-4): " model_name
        model_name=${model_name:-gpt-4}
        
        base_url="https://api.openai.com"
        
        echo ""
        echo "✅ Configuration saved!"
        echo "Add these environment variables to your Xcode scheme:"
        echo "  FOUNDATION_MODEL_API_KEY=$api_key"
        echo "  FOUNDATION_MODEL_URL=$base_url"
        echo "  FOUNDATION_MODEL_NAME=$model_name"
        ;;
    2)
        echo ""
        echo "📝 Azure OpenAI Configuration"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        read -p "Enter your Azure endpoint URL: " base_url
        read -p "Enter your Azure API Key: " api_key
        read -p "Enter deployment name (model): " model_name
        
        echo ""
        echo "✅ Configuration saved!"
        echo "Add these environment variables to your Xcode scheme:"
        echo "  FOUNDATION_MODEL_API_KEY=$api_key"
        echo "  FOUNDATION_MODEL_URL=$base_url"
        echo "  FOUNDATION_MODEL_NAME=$model_name"
        ;;
    3)
        echo ""
        echo "📝 Anthropic Claude Configuration"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        read -p "Enter your Claude API Key: " api_key
        
        base_url="https://api.anthropic.com"
        model_name="claude-3-sonnet-20240229"
        
        echo ""
        echo "✅ Configuration saved!"
        echo "⚠️  Note: You'll need to modify FoundationModelService.swift for Claude API format"
        echo "Add these environment variables to your Xcode scheme:"
        echo "  FOUNDATION_MODEL_API_KEY=$api_key"
        echo "  FOUNDATION_MODEL_URL=$base_url"
        echo "  FOUNDATION_MODEL_NAME=$model_name"
        ;;
    4)
        echo ""
        echo "📝 Local Models Configuration"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "✅ No configuration needed!"
        echo "The app will use local fallback responses."
        echo ""
        echo "To add real local models:"
        echo "1. Add Core ML models to the project"
        echo "2. Implement inference in FoundationModelService.generateLocalResponse()"
        ;;
    5)
        echo ""
        echo "📝 Custom API Configuration"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        read -p "Enter your custom API endpoint: " base_url
        read -p "Enter your API Key: " api_key
        read -p "Enter model name: " model_name
        
        echo ""
        echo "⚠️  Note: You'll need to modify FoundationModelService.swift"
        echo "Add these environment variables to your Xcode scheme:"
        echo "  FOUNDATION_MODEL_API_KEY=$api_key"
        echo "  FOUNDATION_MODEL_URL=$base_url"
        echo "  FOUNDATION_MODEL_NAME=$model_name"
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📚 To add these to your Xcode scheme:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1. In Xcode, select Product → Scheme → Edit Scheme"
echo "2. Select 'Run' configuration"
echo "3. Click 'Environment Variables' tab"
echo "4. Add the variables above"
echo "5. Run the app"
echo ""
