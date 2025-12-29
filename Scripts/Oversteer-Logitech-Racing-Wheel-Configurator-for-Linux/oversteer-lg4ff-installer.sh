#!/bin/bash

# Script to install new-lg4ff kernel module + Oversteer on Kubuntu/Ubuntu 24.04 LTS
# Sources:
# - new-lg4ff: https://github.com/berarma/new-lg4ff
# - Oversteer: https://github.com/berarma/oversteer (Flatpak recommended)
# Run with: sudo bash this_script.sh

set -e  # Exit on any error

echo "Updating package list..."
apt update

echo "Installing required base packages: dkms, git, linux-headers, flatpak..."
apt install -y --allow-downgrades dkms git linux-headers-$(uname -r) flatpak

echo "Adding Flathub repository (if not already added)..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "=== Installing new-lg4ff kernel module via DKMS ==="
if [ -d "/usr/src/new-lg4ff" ]; then
    echo "Removing existing /usr/src/new-lg4ff for a clean install..."
    rm -rf /usr/src/new-lg4ff
fi
git clone https://github.com/berarma/new-lg4ff /usr/src/new-lg4ff
dkms install /usr/src/new-lg4ff

echo "Updating initramfs..."
update-initramfs -u

echo "=== Installing Oversteer via Flatpak ==="
flatpak install -y flathub io.github.berarma.Oversteer

echo "=== Configuring udev permission rules for steering wheels ==="
echo "Oversteer requires special permissions for full access to your wheel."
echo "These rules grant user-level access without needing root."
echo ""
echo "Select your wheel brand (only one option allowed):"
echo "1) Logitech"
echo "2) Fanatec"
echo "3) Thrustmaster"
echo "4) None (skip - not recommended if using Oversteer)"
read -p "Enter your choice (1-4): " choice

case $choice in
    1)
        echo "Installing Logitech wheel permissions..."
        sudo wget -q https://github.com/berarma/oversteer/raw/master/data/udev/99-logitech-wheel-perms.rules -O /usr/lib/udev/rules.d/99-logitech-wheel-perms.rules
        rules_installed=true
        ;;
    2)
        echo "Installing Fanatec wheel permissions..."
        sudo wget -q https://github.com/berarma/oversteer/raw/master/data/udev/99-fanatec-wheel-perms.rules -O /usr/lib/udev/rules.d/99-fanatec-wheel-perms.rules
        rules_installed=true
        ;;
    3)
        echo "Installing Thrustmaster wheel permissions..."
        sudo wget -q https://github.com/berarma/oversteer/raw/master/data/udev/99-thrustmaster-wheel-perms.rules -O /usr/lib/udev/rules.d/99-thrustmaster-wheel-perms.rules
        rules_installed=true
        ;;
    4)
        echo "Skipping udev rules installation."
        rules_installed=false
        ;;
    *)
        echo "Invalid choice. Defaulting to Logitech (most common for new-lg4ff users)."
        sudo wget -q https://github.com/berarma/oversteer/raw/master/data/udev/99-logitech-wheel-perms.rules -O /usr/lib/udev/rules.d/99-logitech-wheel-perms.rules
        rules_installed=true
        ;;
esac

# Reload udev only if rules were installed
if [ "$rules_installed" = true ]; then
    echo "Reloading udev rules..."
    sudo udevadm control --reload-rules && sudo udevadm trigger
    echo "Udev rules applied. You may need to reconnect your wheel or reboot."
else
    echo "No udev rules installed."
fi


echo "Installation complete!"
echo ""
echo "IMPORTANT: Reboot your system now for all changes to take effect."
echo "After reboot:"
echo "  - Run Oversteer with: flatpak run io.github.berarma.Oversteer"
echo "  - Or search for 'Oversteer' in your application menu."
echo "  - Connect your wheel and test in Oversteer (it should detect it with full permissions)."
echo ""
echo "Verify new-lg4ff module: dmesg | grep logitech"
echo "You should see: 'Force feedback support for Logitech Gaming Wheels'"
echo ""
echo "Uninstall notes:"
echo "  - Remove new-lg4ff: sudo dkms remove new-lg4ff/$(grep '^PACKAGE_VERSION=' /usr/src/new-lg4ff/dkms.conf | cut -d= -f2 | tr -d '"') --all && sudo rm -rf /usr/src/new-lg4ff"
echo "  - Remove Oversteer: flatpak uninstall io.github.berarma.Oversteer"
echo "  - Remove udev rules: sudo rm /usr/lib/udev/rules.d/99-*-wheel-perms.rules"