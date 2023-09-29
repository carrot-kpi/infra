#!/bin/sh

if [ -f /data/ipfs/repo.lock ]; then
  echo "removing ipfs repo lock file"
  rm /data/ipfs/repo.lock
fi

json_config_location="/data/ipfs/config"

echo "installing jq"
apk add --no-cache jq

echo "setting identity data"
if [ "$(cat /proc/sys/kernel/hostname)" == "ipfs-node-0" ]; then
  jq '.Identity.PeerId = "${ipfs_node_0_peer_id}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
  jq '.Identity.PrivKey = "${ipfs_node_0_peer_private_key}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
else
  jq '.Identity.PeerId = "${ipfs_node_1_peer_id}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
  jq '.Identity.PrivKey = "${ipfs_node_1_peer_private_key}"' $json_config_location >tmp.json && mv tmp.json $json_config_location
fi

echo "done"
exit 0
