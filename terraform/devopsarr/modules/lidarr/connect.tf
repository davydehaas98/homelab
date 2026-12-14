resource "lidarr_notification_discord" "discord" {
  grab_fields             = [0, 1, 2, 3, 5, 6, 7, 8, 9]
  import_fields           = [0, 1, 2, 3, 5, 6, 7, 8, 9]
  include_health_warnings = true
  name                    = "Discord"
  on_album_delete         = false
  on_application_update   = false
  on_artist_delete        = false
  on_download_failure     = true
  on_grab                 = true
  on_health_issue         = true
  on_health_restored      = false
  on_import_failure       = true
  on_release_import       = true
  on_rename               = true
  on_track_retag          = true
  on_upgrade              = true
  tags                    = []
  web_hook_url            = var.discord_web_hook_url
}
