resource "lidarr_root_folder" "this" {
  metadata_profile_id     = 1 # Standard
  monitor_option          = "all"
  name                    = "music"
  new_item_monitor_option = "all"
  path                    = "/data/music/library"
  quality_profile_id      = lidarr_quality_profile.lossless.id
  tags                    = []
}

resource "lidarr_naming" "this" {
  artist_folder_format       = "{Artist Name}"
  multi_disc_track_format    = "{Album Title} ({Release Year})/{Medium Format} {medium:00}/{Artist Name} - {Album Title} - {track:00} - {Track Title}"
  rename_tracks              = true
  replace_illegal_characters = true
  standard_track_format      = "{Album Title} ({Release Year})/{Artist Name} - {Album Title} - {track:00} - {Track Title}"
}

resource "lidarr_media_management" "this" {
  allow_fingerprinting     = "newFiles"
  chmod_folder             = "755"
  chown_group              = ""
  create_empty_folders     = false
  delete_empty_folders     = true
  download_propers_repacks = "preferAndUpgrade"
  extra_file_extensions    = "lrc"
  file_date                = "none"
  hardlinks_copy           = true
  # Keeps the lyrics that come with a release
  import_extra_files = true
  minimum_free_space = 100
  recycle_bin_days   = 7
  # Next to the library, so Plex and Jellyfin do not see it; emptied after recycle_bin_days
  recycle_bin_path          = "/data/music/recycle"
  rescan_after_refresh      = "always"
  set_permissions           = false
  skip_free_space_check     = false
  unmonitor_previous_tracks = false
  watch_library_for_changes = true
}
