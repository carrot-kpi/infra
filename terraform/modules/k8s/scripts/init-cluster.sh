#!/bin/sh

user=ipfs

if [ ! -f /data/ipfs-cluster/service.json ]; then
    CLUSTER_SECRET="${secret}" ipfs-cluster-service init
fi

if [ "$(cat /proc/sys/kernel/hostname)" == "ipfs-node-0" ]; then
    CLUSTER_ID="${bootstrap_peer_id}" CLUSTER_PRIVATEKEY="${bootstrap_peer_private_key}" ipfs-cluster-service daemon --upgrade --leave
else
    exec ipfs-cluster-service daemon --upgrade --bootstrap /dns4/ipfs-node-0-swarm.api.svc.cluster.local/tcp/9096/ipfs/${bootstrap_peer_id} --leave
fi
