#!/bin/bash
# destroy_live_root_clone.sh
# Cleans up and destroys a live_root_clone LXC container
# Usage: ./destroy_live_root_clone.sh <container_name>

if [ -z "$1" ]; then
    echo "Usage: $0 <container_name>"
    exit 1
fi

CONTAINER="$1"
BASE_DIR=/var/lib/lxc
MERGED=$BASE_DIR/$CONTAINER/merged

# Stop container if running
if sudo lxc-info -n "$CONTAINER" 2>/dev/null | grep -q RUNNING; then
    echo "Stopping container $CONTAINER..."
    sudo lxc-stop -n "$CONTAINER"
fi

# Unmount bound filesystems (in reverse order)
for fs in dev sys proc; do
    if mountpoint -q "$MERGED/$fs"; then
        echo "Unmounting $MERGED/$fs..."
        sudo umount -lf "$MERGED/$fs"
    fi
done

sudo rm -rf $BASE_DIR/upper

sudo rm -rf $BASE_DIR/work

# # Unmount overlay
# if mountpoint -q "$MERGED"; then
    echo "Unmounting overlay at $MERGED..."
    sudo umount -lf "$MERGED"
# fi

# Remove directories
echo "Removing container directories..."
sudo rm -rf "$BASE_DIR/$CONTAINER"

echo "Container $CONTAINER destroyed."
