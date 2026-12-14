module "sonarr" {
  source = "./modules/sonarr"

  category             = "series"
  custom_formats       = local.custom_formats
  discord_web_hook_url = var.sonarr_discord_web_hook_url
  media_path           = "/data/series"
  qualities            = local.qualities
  quality_definitions  = local.sonarr_quality_definitions
  quality_profiles     = local.quality_profiles
  sabnzbd_api_key      = var.sabnzbd_api_key
}

module "sonarr_4k" {
  source = "./modules/sonarr"

  providers = {
    sonarr = sonarr.uhd
  }

  category             = "series-4k"
  custom_formats       = local.custom_formats
  discord_web_hook_url = var.sonarr_discord_web_hook_url
  media_path           = "/data/series-4k"
  qualities            = local.qualities
  quality_definitions  = local.sonarr_4k_quality_definitions
  quality_profiles     = { uhd = local.quality_profiles.uhd }
  sabnzbd_api_key      = var.sabnzbd_api_key
}
