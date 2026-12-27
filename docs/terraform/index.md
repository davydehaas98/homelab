# Terraform

One stack per directory, each with its own page.

- [`aws-bootstrap`](aws-bootstrap.md): the S3 state bucket, the AWS cost budget and the CI roles of the other
  stacks, applied by hand.
- [`aws`](aws.md): an email when the home goes quiet, applied by CI on a merge to `main`.
- [`cloudflare/davydehaas.dev`](cloudflare-davydehaas-dev.md) and
  [`cloudflare/davydehaas.nl`](cloudflare-davydehaas-nl.md): DNS records of the two domains, each with its own
  state, applied by CI on a merge to `main`.
- [`devopsarr`](devopsarr.md): settings of Sonarr, Radarr, Lidarr and Prowlarr, applied by hand.
- [`oci-bootstrap`](oci-bootstrap.md): the compartment, state bucket, CI user and quota of Oracle Cloud,
  applied by hand.
- [`oci`](oci.md): what runs on the Always Free tier of Oracle Cloud, applied by CI on a merge to `main`.
- [`unifi`](unifi.md): the networks, Wi-Fi, switch ports, firewall, port forwards, VPN and BGP of the UniFi
  gateway, applied by hand.
