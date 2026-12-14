resource "sonarr_download_client_sabnzbd" "sabnzbd" {
  api_key                    = var.sabnzbd_api_key
  enable                     = true
  host                       = "sabnzbd"
  name                       = "SABnzbd"
  older_tv_priority          = 0
  port                       = 8080
  priority                   = 1
  recent_tv_priority         = 1
  remove_completed_downloads = true
  remove_failed_downloads    = true
  tags                       = []
  tv_category                = var.category
  use_ssl                    = false
}

resource "sonarr_delay_profile" "default" {
  bypass_if_above_custom_format_score = false
  bypass_if_highest_quality           = false
  enable_torrent                      = false
  enable_usenet                       = true
  minimum_custom_format_score         = 0
  order                               = 2147483647
  preferred_protocol                  = "usenet"
  tags                                = []
  torrent_delay                       = 0
  usenet_delay                        = 0
}
