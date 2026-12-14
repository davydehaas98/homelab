module "radarr" {
  source = "./modules/radarr"

  category             = "movies"
  custom_formats       = local.custom_formats
  discord_web_hook_url = var.radarr_discord_web_hook_url
  media_path           = "/data/movies"
  qualities            = local.qualities
  quality_definitions  = local.radarr_quality_definitions
  quality_profiles     = local.quality_profiles
  sabnzbd_api_key      = var.sabnzbd_api_key
}

module "radarr_4k" {
  source = "./modules/radarr"

  providers = {
    radarr = radarr.uhd
  }

  category             = "movies-4k"
  custom_formats       = local.custom_formats
  discord_web_hook_url = var.radarr_discord_web_hook_url
  media_path           = "/data/movies-4k"
  qualities            = local.qualities
  quality_definitions  = local.radarr_quality_definitions
  quality_profiles     = { uhd = local.quality_profiles.uhd }
  sabnzbd_api_key      = var.sabnzbd_api_key
}
