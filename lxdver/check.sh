#!/bin/bash
# clean_install.sh
# Performs a clean installation of LXD via Snap to ensure CRIU compatibility.

set -e

echo "--- 1. CLEANUP: Removing old LXD and CRIU packages ---"

# Stop all containers first
echo "Stopping all running containers..."
lxc list --format csv --columns n | grep -v '^$' | xargs -r -I {} lxc stop {} --force || true
lxc stop --all || true

# Aggressively stop, disable, and mask old LXD systemd services (if installed via apt)
echo "Stopping and masking old LXD systemd services to prevent conflicts..."
sudo systemctl stop lxd.service || true
sudo systemctl stop lxd.socket || true
sudo systemctl disable lxd.service || true
sudo systemctl disable lxd.socket || true
sudo systemctl mask lxd.service || true
sudo systemctl mask lxd.socket || true

# Remove all existing LXD containers, images, and profiles (DANGEROUS: ENSURE BACKUPS ARE MADE)
echo "Wiping out all LXD data. This is destructive and irreversible."
lxd init --auto --dump | lxd init --wipe-data || true
sudo snap remove lxd || true # Remove Snap LXD
sudo apt purge -y lxd lxc* criu || true # Purge Apt-installed packages
sudo apt autoremove -y

# echo "--- 2. INSTALLATION: Installing LXD via Snap ---"

# # The recommended way to install LXD, guaranteeing CRIU compatibility.
# echo "Installing LXD via Snap (Stable Channel)..."
# sudo snap install lxd --channel=latest/stable

# # Initialize LXD (using default settings is generally fine for a quick start)
# echo "Initializing LXD with default settings..."
# # We assume 'yes' to storage pool setup and using the default btrfs-backed pool.
# lxd init --auto

# echo "--- 3. VERIFICATION ---"

# # Add the current user to the lxd group (needed to run lxc commands without sudo)
# echo "Adding current user ($USER) to the lxd group. You may need to log out/in."
# sudo usermod -aG lxd $USER

# # Check if the CRIU requirements are now met by the Snap package
# echo "Checking LXD requirements for CRIU support (must say YES for checkpointing)."
# lxd check-requirements

# echo "--- Setup Complete ---"