sudo podman run -it --name testbase ubuntu:24.04 /bin/bash



## do necessary custom for baseimage with xpra support


podman commit testbase test-base-image



# run it as 
# podman run -it --name ubuntu-fork ubuntu-base-image /bin/bash   


sudo cat /mnt/podman-btrfs/btrfs-containers/containers.json


