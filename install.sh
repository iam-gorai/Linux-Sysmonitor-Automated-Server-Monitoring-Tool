#!/bin/bash
# Install script for Linux Sysmonitor

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Setting up Linux Sysmonitor..."

# Make monitor.sh executable
chmod +x "$SCRIPT_DIR/monitor.sh"

# Create log directory (requires sudo)
sudo mkdir -p /var/log/sysmonitor
sudo chown "$USER":"$USER" /var/log/sysmonitor

echo "Install complete."
echo ""
echo "To run manually:"
echo "  ./monitor.sh"
echo ""
echo "To schedule every 5 minutes via cron, run:"
echo "  crontab -e"
echo "and add this line:"
echo "  */5 * * * * $SCRIPT_DIR/monitor.sh"
echo ""
echo "OR use the systemd timer (recommended) - see README.md"
