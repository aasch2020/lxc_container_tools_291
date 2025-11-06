#!/bin/bash
# merge_to_host.sh
# Merge changes from a container upperdir back to the host filesystem
# Usage: ./merge_to_host.sh <container_name>

if [ -z "$1" ]; then
    echo "Usage: $0 <container_name>"
    exit 1
fi

CONTAINER="$1"
UPPER="/var/lib/lxc/$CONTAINER/upper"

if [ ! -d "$UPPER" ]; then
    echo "Error: Container upperdir $UPPER does not exist."
    exit 1
fi

echo "Performing dry-run merge from $UPPER to /"
sudo rsync -aAXHv --dry-run $UPPER/ /

read -p "Proceed with actual merge to host? [y/N] " choice
if [[ "$choice" =~ ^[Yy]$ ]]; then
    sudo rsync -aAXHv $UPPER/ /
    echo "Merge complete."
else
    echo "Merge canceled."
fi
