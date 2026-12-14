resource "prowlarr_application_sonarr" "sonarr" {
  anime_sync_categories = [5070]
  api_key               = var.sonarr_api_key
  base_url              = "http://sonarr:8989"
  name                  = "Sonarr"
  prowlarr_url          = "http://prowlarr:9696"
  sync_categories       = [5000, 5010, 5020, 5030, 5040, 5045, 5050]
  sync_level            = "fullSync"
  tags                  = []
}

resource "prowlarr_application_sonarr" "sonarr_4k" {
  anime_sync_categories = [5070]
  api_key               = var.sonarr_4k_api_key
  base_url              = "http://sonarr-4k:8989"
  name                  = "Sonarr 4K"
  prowlarr_url          = "http://prowlarr:9696"
  sync_categories       = [5000, 5010, 5020, 5030, 5040, 5045, 5050]
  sync_level            = "fullSync"
  tags                  = []
}

resource "prowlarr_application_radarr" "radarr" {
  api_key         = var.radarr_api_key
  base_url        = "http://radarr:7878"
  name            = "Radarr"
  prowlarr_url    = "http://prowlarr:9696"
  sync_categories = [2000, 2010, 2020, 2030, 2040, 2045, 2050, 2060, 2070, 2080]
  sync_level      = "fullSync"
  tags            = []
}

resource "prowlarr_application_radarr" "radarr_4k" {
  api_key         = var.radarr_4k_api_key
  base_url        = "http://radarr-4k:7878"
  name            = "Radarr 4K"
  prowlarr_url    = "http://prowlarr:9696"
  sync_categories = [2000, 2010, 2020, 2030, 2040, 2045, 2050, 2060, 2070, 2080]
  sync_level      = "fullSync"
  tags            = []
}

resource "prowlarr_application_lidarr" "lidarr" {
  api_key         = var.lidarr_api_key
  base_url        = "http://lidarr:8686"
  name            = "Lidarr"
  prowlarr_url    = "http://prowlarr:9696"
  sync_categories = [3000, 3010, 3030, 3040, 3050, 3060]
  sync_level      = "fullSync"
  tags            = []
}
