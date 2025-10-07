#!/bin/bash

# Setup script for localhost.localdomain subdomain development
# This script adds the necessary entries to /etc/hosts for subdomain development

echo "Setting up localhost.localdomain subdomains for development..."

# Check if running on macOS or Linux
if [[ "$OSTYPE" == "darwin"* ]]; then
    HOSTS_FILE="/etc/hosts"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    HOSTS_FILE="/etc/hosts"
else
    echo "Unsupported operating system: $OSTYPE"
    exit 1
fi

# Backup the current hosts file
echo "Creating backup of $HOSTS_FILE..."
sudo cp "$HOSTS_FILE" "$HOSTS_FILE.backup.$(date +%Y%m%d_%H%M%S)"

# Check if entries already exist
if grep -q "localhost.localdomain" "$HOSTS_FILE"; then
    echo "localhost.localdomain entries already exist in $HOSTS_FILE"
    echo "Current entries:"
    grep "localhost.localdomain" "$HOSTS_FILE"
    echo ""
    read -p "Do you want to update them? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping hosts file update."
        exit 0
    fi

    # Remove existing localhost.localdomain entries
    echo "Removing existing localhost.localdomain entries..."
    sudo sed -i '' '/localhost\.localdomain/d' "$HOSTS_FILE"
fi

# Add new entries
echo "Adding localhost.localdomain entries to $HOSTS_FILE..."
sudo tee -a "$HOSTS_FILE" > /dev/null << EOF

# NotSoFAQs Development Subdomains
127.0.0.1 localhost.localdomain demo.localhost.localdomain sample.localhost.localdomain app.localhost.localdomain
::1 localhost.localdomain demo.localhost.localdomain sample.localhost.localdomain app.localhost.localdomain
EOF

echo "✅ Successfully added localhost.localdomain entries!"
echo ""
echo "You can now access your development environment at:"
echo "  - Demo tenant: http://demo.localhost.localdomain:5173"
echo "  - Sample tenant: http://sample.localhost.localdomain:5173"
echo "  - Admin dashboard: http://app.localhost.localdomain:5173"
echo "  - Rails API: http://localhost.localdomain:3000"
echo ""
echo "To test the setup, run:"
echo "  docker-compose up"
echo ""
echo "If you need to remove these entries later, run:"
echo "  sudo sed -i '' '/localhost\.localdomain/d' $HOSTS_FILE"
