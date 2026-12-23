# Cilium

Source: [`kubernetes/core/cilium/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/core/cilium)

The network of the cluster (CNI), in place of kube-proxy too, with Hubble to watch the traffic at
<https://hubble.davydehaas.dev>. It is installed by hand on a new cluster, see [Talos](../talos.md#before-gitops).

## LoadBalancer addresses

- `192.168.200.0/24` is announced over BGP to the UniFi gateway by every node on the Servers VLAN. The gateway's side is
  `terraform/unifi/bgp.conf`.
- `192.168.10.56` is announced over L2, only for the port forward to [Envoy Gateway](envoy-gateway.md), as the gateway
  does not forward to an address outside its own networks.

## Changing it

The app is synced by hand, as a bad change takes down the network. The agents and proxies restart one node at a time.
Before an upgrade, read its upgrade notes and check that it supports the Kubernetes version of the cluster.
