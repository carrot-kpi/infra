#!/bin/sh

if [ -f /data/ipfs/repo.lock ]; then
  echo "removing ipfs repo lock file"
  rm /data/ipfs/repo.lock
fi

ipfs_path="/data/ipfs"
json_config_location="$ipfs_path/config"

echo "installing jq"
apk add --no-cache jq

echo "setting identity data"
if [ "$(cat /proc/sys/kernel/hostname)" == "ipfs-node-0" ]; then
  jq '.Identity.PeerID = "${ipfs_node_0_peer_id}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
  jq '.Identity.PrivKey = "${ipfs_node_0_peer_private_key}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
else
  jq '.Identity.PeerID = "${ipfs_node_1_peer_id}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
  jq '.Identity.PrivKey = "${ipfs_node_1_peer_private_key}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
fi

echo "giving ownership of folder to ipfs user"
adduser -D -h $ipfs_path -u 1000 -G users ipfs
chown -R ipfs:users $ipfs_path

echo "done"
exit 0
