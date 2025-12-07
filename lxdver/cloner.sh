#!/bin/bash
# cloner.sh
# Forks a running LXD container, including its live process state (stateful clone).
# The Btrfs pool handles the copy-on-write for the filesystem instantly.
#
# Usage: ./cloner.sh <source_container_name> <new_fork_name>
# Example: ./cloner.sh main-gui spec-branch-1

set -e

SOURCE_NAME=$1
NEW_NAME=$2

if [ -z "$SOURCE_NAME" ] || [ -z "$NEW_NAME" ]; then
    echo "Usage: $0 <source_container_name> <new_fork_name>"
    echo "Example: $0 main-gui spec-branch-1"
    exit 1
fi

echo "--- 1. Checking source container status ---"
STATUS=$(lxc info "$SOURCE_NAME" | grep "Status:" | awk '{print $2}')

if [ "$STATUS" != "RUNNING" ]; then
    echo "Error: Source container '$SOURCE_NAME' must be Running for a stateful clone."
    exit 1
fi

echo "--- 2. Forking '$SOURCE_NAME' to '$NEW_NAME' (Stateful Copy) ---"
echo "This clones the filesystem and checkpoints the live application state."

# The core of the fork: lxc copy handles the Btrfs snapshotting and CRIU checkpointing.
lxc copy "$SOURCE_NAME" "$NEW_NAME" --stateful

echo "--- 3. Starting the Forked Container ---"

# Start the new container, which automatically restores the checkpointed state
lxc start "$NEW_NAME"

echo "Forked '$NEW_NAME' is running and continues the session."
echo "Original container '$SOURCE_NAME' is still running."
echo "To merge filesystem changes back, you will use btrfs send/receive."

# To visualize the structure, this is conceptually what LXD does:
#