PODMAN_ROOT="/mnt/podman-btrfs/btrfs/subvolumes"

BASENAME="$1"
FORKCONTAINER="$2"
FORK2CONTAINER="$3"

BASEIMAGEID=$(sudo podman inspect $BASENAME | grep '"Id"' | sed -E 's/.*"Id": ?"([^"]+)".*/\1/')

echo $BASEIMAGEID


BASELAYER=$(sudo jq -r --arg id "$BASEIMAGEID" '.[] | select(.id==$id) | .layer' /mnt/podman-btrfs/btrfs-images/images.json)
echo "$BASELAYER"
## gets the base layer for base image
CONTAINERS_JSON="/mnt/podman-btrfs/btrfs-containers/containers.json"

# Extract layer IDs using jq
WRITE_LAYER_A_ID=$(jq -r --arg name "$FORKCONTAINER" '.[] | select(.names[] == $name) | .layer' "$CONTAINERS_JSON")
WRITE_LAYER_B_ID=$(jq -r --arg name "$FORK2CONTAINER" '.[] | select(.names[] == $name) | .layer' "$CONTAINERS_JSON")

echo $WRITE_LAYER_A_ID
echo $WRITE_LAYER_B_ID
# BASE_LAYER_ID=sudo podman inspect $BASENAME
# WRITE_LAYER_A_ID="a0918669d33bcca325cf5e52c213d1661fd1d938131ac516fce30baef423799c"
# WRITE_LAYER_B_ID="f54df517e0b40bad23f97eb80f37bf20ec91ad11bce5630ab666a3411b3e7ccc"

SRC="$PODMAN_ROOT/$WRITE_LAYER_A_ID/"
DEST="$PODMAN_ROOT/$WRITE_LAYER_B_ID/"
echo "Checking for conflicts..."
sudo rsync -anHAX  --out-format="%n" "$SRC" "$DEST"

# echo $CONFLICTS

sudo rsync -aHAX  \
    "$PODMAN_ROOT/$WRITE_LAYER_A_ID/" \
    "$PODMAN_ROOT/$WRITE_LAYER_B_ID/"






