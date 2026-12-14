resource "radarr_notification_discord" "discord" {
  grab_fields                      = [0, 1, 2, 3, 5, 6, 7, 8, 9]
  import_fields                    = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12]
  include_health_warnings          = true
  name                             = "Discord"
  on_application_update            = false
  on_download                      = true
  on_grab                          = true
  on_health_issue                  = true
  on_health_restored               = false
  on_manual_interaction_required   = false
  on_movie_delete                  = true
  on_movie_file_delete             = true
  on_movie_file_delete_for_upgrade = true
  on_rename                        = true
  on_upgrade                       = true
  tags                             = []
  web_hook_url                     = var.discord_web_hook_url
}
