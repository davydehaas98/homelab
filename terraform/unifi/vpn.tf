# Remote access to the home network. Replacing the server makes a new key, which disconnects every device until it gets
# a new config.
resource "unifi_vpn_server" "wireguard" {
  name           = "WireGuard Server"
  subnet         = "192.168.3.1/24"
  client_address = "vpn.davydehaas.nl"

  wireguard = {
    port = 51820
  }

  lifecycle {
    prevent_destroy = true
  }
}

locals {
  # A device makes its own key pair; only the public key goes here
  wireguard_peers = {
    iphone = {
      name       = "iPhone 18 Pro Max"
      ip         = "192.168.3.2"
      public_key = "Puy2ufMCU+LW+JZ186auQuEyI2s2Vvov3tOwNpLmKws="
    }
    macbook = {
      name       = "Macbook Air 2022"
      ip         = "192.168.3.3"
      public_key = "deWZ160zLwSvXECGumE9XFEaBk8CTIfwc/aUn5Xv7AI="
    }
  }
}

resource "unifi_wireguard_peer" "device" {
  for_each = local.wireguard_peers

  name         = each.value.name
  network_id   = unifi_vpn_server.wireguard.id
  interface_ip = each.value.ip
  public_key   = each.value.public_key
}