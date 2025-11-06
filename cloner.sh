#!/bin/bash
# live_root_clone.sh
# Creates a new LXC container with host root as live lowerdir
# Usage: ./live_root_clone.sh <container_name>

if [ -z "$1" ]; then
    echo "Usage: $0 <container_name>"
    exit 1
fi

CONTAINER="$1"
BASE_DIR=/var/lib/lxc
LOWER=/        # live host root as lowerdir

UPPER=$BASE_DIR/$CONTAINER/upper
WORK=$BASE_DIR/$CONTAINER/work
MERGED=$BASE_DIR/$CONTAINER/merged

# Create necessary directories
sudo mkdir -p $UPPER $WORK $MERGED

# Mount OverlayFS
sudo mount -t overlay overlay \
  -o lowerdir=$LOWER,upperdir=$UPPER,workdir=$WORK \
  $MERGED

# Bind mount special filesystems
sudo mount --bind /proc $MERGED/proc
sudo mount --bind /sys $MERGED/sys
sudo mount --bind /dev $MERGED/dev

# Create minimal LXC config
CONFIG=$BASE_DIR/$CONTAINER/config
cat << EOF | sudo tee $CONFIG
lxc.uts.name = $CONTAINER
lxc.rootfs.path = dir:$MERGED
lxc.include = /usr/share/lxc/config/common.conf
lxc.tty.max = 4
lxc.autodev = 1
lxc.net.0.type = veth
lxc.net.0.link = lxcbr0
lxc.init.cmd = /bin/bash
EOF

echo "Container $CONTAINER created."
echo "Start it with: sudo lxc-start -n $CONTAINER -d"
