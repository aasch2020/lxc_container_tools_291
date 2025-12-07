#!/bin/bash
# lxd_btrfs_setup.sh
# Launches a container into a pre-existing Btrfs storage pool.
# Usage: ./lxd_btrfs_setup.sh <container_name> [image_name]

set -e

CONTAINER_NAME=$1
IMAGE_NAME=${2:-ubuntu:22.04}
POOL_NAME="lxd-btrfs-pool"

if [ -z "$CONTAINER_NAME" ]; then
    echo "Usage: $0 <container_name> [image_name]"
    echo "NOTE: Assumes LXD storage pool '$POOL_NAME' already exists."
    exit 1
fi

echo "--- Launching container '$CONTAINER_NAME' into existing pool '$POOL_NAME' ---"

if lxc info "$CONTAINER_NAME" &> /dev/null; then
    echo "'$CONTAINER_NAME' already exists."
else
    # Launch the container using the specified pool
    lxc launch "$IMAGE_NAME" "$CONTAINER_NAME" -s "$POOL_NAME"

    echo "Waiting for container to start..."
    lxc exec "$CONTAINER_NAME" -- cloud-init status --wait > /dev/null

    echo "'$CONTAINER_NAME' launched and ready."
    echo "To access it: lxc exec $CONTAINER_NAME -- bash"
    echo "To test differential copy, launch a second container with:"
    echo "./lxd_btrfs_setup.sh <second_name> $IMAGE_NAME"
fi

echo -e "\n--- Launch Complete ---"