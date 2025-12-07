#!/bin/bash
POOL_FILE="/opt/lxc_btrfs.img"
sudo fallocate -l 20G $POOL_FILE
sudo mkfs.btrfs -L LXD_POOL $POOL_FILE


POOL_MOUNT_POINT="/var/lib/lxd/storage-pools/lxd-pool"
sudo mkdir -p $POOL_MOUNT_POINT
sudo mount -o loop $POOL_FILE $POOL_MOUNT_POINT


