resource "cloudflare_dns_record" "wireguard" {
  name    = "wireguard.davydehaas.dev"
  ttl     = 1
  type    = "CNAME"
  zone_id = var.zone_id

  content = "davydehaas.dev"
  proxied = false
}

resource "cloudflare_dns_record" "spf1" {
  name    = "davydehaas.dev"
  ttl     = 1
  type    = "TXT"
  zone_id = var.zone_id

  comment = "SPF record to prevent email spoofing"
  content = "\"v=spf1 -all\""
}

resource "cloudflare_dns_record" "dmarc" {
  name    = "_dmarc.davydehaas.dev"
  ttl     = 1
  type    = "TXT"
  zone_id = var.zone_id

  comment = "DMARC record to prevent email spoofing"
  content = "\"v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s;\""
}

resource "cloudflare_dns_record" "dkim1" {
  name    = "*._domainkey.davydehaas.dev"
  ttl     = 1
  type    = "TXT"
  zone_id = var.zone_id

  comment = "DKIM record to prevent email spoofing"
  content = "\"v=DKIM1; p=\""
}

locals {
  kubernetes_apps = [
    "actual",
    "adguard",
    "airtrail",
    "argocd",
    "auth",
    "bazarr",
    "dispatcharr",
    "gatus",
    "grafana",
    "headlamp",
    "home-assistant",
    "homepage",
    "hubble",
    "immich",
    "it-tools",
    "jellyfin",
    "lazylibrarian",
    "lidarr",
    "memos",
    "nextcloud",
    "ntfy",
    "omni-tools",
    "policy",
    "prometheus",
    "prowlarr",
    "radarr",
    "radarr-4k",
    "sabnzbd",
    "seerr",
    "sonarr",
    "sonarr-4k",
    "tautulli",
    "tracearr",
    "www",
    "zigbee",
  ]

  # Private gateway, only on the home network
  kubernetes_private_apps = [
    "grafana.mcp",
    "lidarr.lan",
    "prowlarr.lan",
    "radarr-4k.lan",
    "radarr.lan",
    "sabnzbd.lan",
    "sonarr-4k.lan",
    "sonarr.lan",
    "tautulli.lan",
    "tracearr.lan",
  ]

  # `route.aliases`
  kubernetes_aliases = [
    "adguardhome",
    "authentik",
    "books",
    "budget",
    "drive",
    "dvr",
    "hass",
    "home",
    "movies",
    "music",
    "request",
    "requests",
    "series",
    "status",
    "subtitles",
    "usenet",
  ]

  # The LoadBalancer addresses in kubernetes/games
  game_servers = {
    factorio   = "192.168.200.58"
    minecraft  = "192.168.200.62"
    arachne    = "192.168.200.63"
    arthalos   = "192.168.200.64"
    better     = "192.168.200.65"
    ftb        = "192.168.200.66"
    skyfactory = "192.168.200.67"
    vanilla    = "192.168.200.68"
  }
}

# Not proxied, as Cloudflare forbids streaming
resource "cloudflare_dns_record" "kubernetes_app" {
  for_each = toset(concat(local.kubernetes_apps, local.kubernetes_aliases))

  name    = "${each.value}.davydehaas.dev"
  ttl     = 1
  type    = "A"
  zone_id = var.zone_id

  comment = "Public Kubernetes gateway"
  content = var.ipv4_address
  proxied = false
}

# A private address, not forwarded by the UniFi gateway
resource "cloudflare_dns_record" "kubernetes_private_app" {
  for_each = toset(local.kubernetes_private_apps)

  name    = "${each.value}.davydehaas.dev"
  ttl     = 1
  type    = "A"
  zone_id = var.zone_id

  comment = "Private Kubernetes gateway"
  content = "192.168.200.61"
  proxied = false
}

# Other names get the gateway's 404 page instead of a DNS error
resource "cloudflare_dns_record" "wildcard" {
  name    = "*.davydehaas.dev"
  ttl     = 1
  type    = "A"
  zone_id = var.zone_id

  comment = "Public Kubernetes gateway, for its 404 page"
  content = var.ipv4_address
  proxied = false
}

# Private addresses, not forwarded by the UniFi gateway
resource "cloudflare_dns_record" "game_server" {
  for_each = local.game_servers

  name    = "${each.key}.davydehaas.dev"
  ttl     = 1
  type    = "A"
  zone_id = var.zone_id

  comment = "Game server, home network only"
  content = each.value
  proxied = false
}
