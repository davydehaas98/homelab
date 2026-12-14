# Terraform

One stack per directory, each with its own README.

- [`aws-bootstrap`](aws-bootstrap/README.md): the S3 state bucket, the AWS cost budget and the CI roles of the other
  stacks, applied by hand.
- [`cloudflare/davydehaas.dev`](cloudflare/davydehaas.dev/README.md) and
  [`cloudflare/davydehaas.nl`](cloudflare/davydehaas.nl/README.md): DNS records of the two domains, each with its own
  state, applied by CI on a merge to `main`.
- [`devopsarr`](devopsarr/README.md): settings of Sonarr, Radarr, Lidarr and Prowlarr, applied by hand.
- [`oci-bootstrap`](oci-bootstrap/README.md): the compartment, state bucket, CI user and quota of Oracle Cloud,
  applied by hand.
- [`oci`](oci/README.md): what runs on the Always Free tier of Oracle Cloud, applied by CI on a merge to `main`.
- [`unifi`](unifi/README.md): the networks, Wi-Fi, switch ports, firewall, port forwards and BGP of the UniFi
  gateway, applied by hand.
