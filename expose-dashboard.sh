#!/bin/bash
# Expose the dashboard via Tailscale Funnel

set -e

echo "Setting up Tailscale Funnel for dashboard access..."
echo ""

# Check if tailscale is installed
TAILSCALE_BIN="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
if [ ! -f "$TAILSCALE_BIN" ]; then
    # Try command line version
    if command -v tailscale &> /dev/null; then
        TAILSCALE_BIN="tailscale"
    else
        echo "ERROR: Tailscale is not installed"
        echo "Install from: https://tailscale.com/download"
        exit 1
    fi
fi

# Check if tailscale is running
if ! "$TAILSCALE_BIN" status &> /dev/null; then
    echo "ERROR: Tailscale is not running"
    echo "Start Tailscale and authenticate first"
    exit 1
fi

# Get the tailscale hostname
TAILSCALE_NAME=$($TAILSCALE_BIN status --json | jq -r '.Self.DNSName' | sed 's/\.$//')

if [ -z "$TAILSCALE_NAME" ]; then
    echo "ERROR: Could not get Tailscale hostname"
    exit 1
fi

echo "Tailscale hostname: $TAILSCALE_NAME"
echo ""

# Set up Tailscale serve (local network access)
echo "Setting up Tailscale Serve for network access..."
"$TAILSCALE_BIN" serve --bg --https=443 http://localhost:3999

echo ""
echo "✅ Dashboard is now accessible at:"
echo ""
echo "   https://${TAILSCALE_NAME}"
echo ""
echo "This URL is accessible from any device on your Tailscale network!"
echo ""

# Offer to enable Funnel for internet access
read -p "Enable Funnel for public internet access? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Enabling Funnel..."
    "$TAILSCALE_BIN" funnel --bg --https=443 http://localhost:3999
    echo ""
    echo "✅ Dashboard is now publicly accessible at:"
    echo ""
    echo "   https://${TAILSCALE_NAME}"
    echo ""
    echo "⚠️  WARNING: Anyone with this URL can access your dashboard!"
    echo ""
fi

echo "To stop serving, run: $TAILSCALE_BIN serve reset"
echo ""
