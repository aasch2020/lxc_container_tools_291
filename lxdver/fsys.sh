#!/bin/bash
# btrfs_pool_creator.sh
# Creates the specific Btrfs storage pool required for the merging workflow.
# LXD handles the formatting of the sparse image file.

set -e

POOL_NAME="lxd-btrfs-pool"
POOL_DEVICE="/var/snap/lxd/common/lxd/disks/${POOL_NAME}.img"
POOL_SIZE="20GB" # Increased size based on previous successful mkfs output

echo "--- 1. Checking for existing LXD Btrfs pool: $POOL_NAME ---"

# Check if the pool already exists
if lxc storage show "$POOL_NAME" &> /dev/null; then
    echo "[OK] LXD pool '$POOL_NAME' already exists. Skipping creation."
else
    echo "[ERROR] LXD pool '$POOL_NAME' not found. Creating a sparse file and the pool..."

    # Create a sparse file for the Btrfs loop device
    mkdir -p "$(dirname "$POOL_DEVICE")"
    if [ ! -f "$POOL_DEVICE" ]; then
        echo "   Creating sparse image file at $POOL_DEVICE with size $POOL_SIZE..."
        # We must create the sparse file for LXD to use.
        truncate -s "$POOL_SIZE" "$POOL_DEVICE"
    fi
    
    # Add the storage pool to LXD. LXD will automatically handle the formatting 
    # of the sparse file into Btrfs.
    echo "   Adding storage pool '$POOL_NAME' to LXD (LXD will format the sparse file)..."
    lxc storage create "$POOL_NAME" btrfs source="$POOL_DEVICE"

    echo "[OK] LXD Btrfs pool '$POOL_NAME' created successfully."
fi

echo -e "\n--- Btrfs Pool Setup Complete ---"
echo "You can now launch containers into this pool using: ./lxd_btrfs_setup.sh"