module "prowlarr" {
  source = "./modules/prowlarr"

  lidarr_api_key    = var.lidarr_api_key
  nzbgeek_api_key   = var.nzbgeek_api_key
  radarr_4k_api_key = var.radarr_4k_api_key
  radarr_api_key    = var.radarr_api_key
  sonarr_4k_api_key = var.sonarr_4k_api_key
  sonarr_api_key    = var.sonarr_api_key
}
