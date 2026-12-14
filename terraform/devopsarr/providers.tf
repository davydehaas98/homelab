# On the private gateway, so an apply needs the home network or the VPN
provider "lidarr" {
  url     = "https://lidarr.lan.davydehaas.dev"
  api_key = var.lidarr_api_key
}

provider "prowlarr" {
  url     = "https://prowlarr.lan.davydehaas.dev"
  api_key = var.prowlarr_api_key
}

provider "radarr" {
  url     = "https://radarr.lan.davydehaas.dev"
  api_key = var.radarr_api_key
}

provider "radarr" {
  alias   = "uhd"
  url     = "https://radarr-4k.lan.davydehaas.dev"
  api_key = var.radarr_4k_api_key
}

provider "sonarr" {
  url     = "https://sonarr.lan.davydehaas.dev"
  api_key = var.sonarr_api_key
}

provider "sonarr" {
  alias   = "uhd"
  url     = "https://sonarr-4k.lan.davydehaas.dev"
  api_key = var.sonarr_4k_api_key
}
