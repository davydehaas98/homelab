resource "radarr_download_client_sabnzbd" "sabnzbd" {
  api_key                    = var.sabnzbd_api_key
  enable                     = true
  host                       = "sabnzbd"
  movie_category             = var.category
  name                       = "SABnzbd"
  older_movie_priority       = 0
  port                       = 8080
  priority                   = 1
  recent_movie_priority      = 1
  remove_completed_downloads = true
  remove_failed_downloads    = true
  tags                       = []
  use_ssl                    = false
}

resource "radarr_delay_profile" "default" {
  bypass_if_highest_quality = true
  enable_torrent            = false
  enable_usenet             = true
  order                     = 2147483647
  preferred_protocol        = "usenet"
  tags                      = []
  torrent_delay             = 0
  usenet_delay              = 0
}
