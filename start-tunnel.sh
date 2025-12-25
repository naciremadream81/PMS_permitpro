#!/bin/bash

# Cloudflare Tunnel Startup Script
# This script starts the Cloudflare tunnel for permit.permitpro.icu

echo "🌐 Starting Cloudflare Tunnel..."

# Check if cloudflared is installed
if ! command -v cloudflared &> /dev/null; then
    echo "❌ Error: cloudflared is not installed"
    echo "📦 Install it with: brew install cloudflare/cloudflare/cloudflared"
    exit 1
fi

# Check if tunnel exists
if ! cloudflared tunnel list | grep -q "permitpro-local"; then
    echo "❌ Error: Tunnel 'permitpro-local' does not exist"
    echo "🔧 Create it with: cloudflared tunnel create permitpro-local"
    exit 1
fi

# Check if local app is running
if ! curl -s http://localhost:8000/api/permits > /dev/null 2>&1; then
    echo "⚠️  Warning: Local application not responding on port 8000"
    echo "🚀 Start your app first with: ./deploy.sh"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "✅ Starting tunnel for permit.permitpro.icu..."
echo "📍 Your app will be available at: https://permit.permitpro.icu"
echo "🛑 Press Ctrl+C to stop the tunnel"
echo ""

# Start the tunnel
cloudflared tunnel run permitpro-local
