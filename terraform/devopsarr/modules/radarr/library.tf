resource "radarr_root_folder" "this" {
  path = "${var.media_path}/library"
}

resource "radarr_naming" "this" {
  colon_replacement_format   = "spaceDashSpace"
  movie_folder_format        = "{Movie Title} {(Release Year)} {[ImdbId]}"
  rename_movies              = true
  replace_illegal_characters = true
  standard_movie_format      = "{Movie Title} {(Release Year)} {Edition Tags} {[Quality Full]}{[MediaInfo 3D]}{[MediaInfo VideoDynamicRangeType]}{[MediaInfo AudioCodec}{ MediaInfo AudioChannels]}{[MediaInfo VideoCodec]}{-Release Group}"
}

resource "radarr_media_management" "this" {
  # Renames a folder when its movie's title, year or IMDb id changes
  auto_rename_folders                         = true
  auto_unmonitor_previously_downloaded_movies = false
  chmod_folder                                = "755"
  chown_group                                 = ""
  copy_using_hardlinks                        = true
  create_empty_movie_folders                  = false
  delete_empty_folders                        = true
  download_propers_and_repacks                = "doNotPrefer"
  enable_media_info                           = true
  extra_file_extensions                       = "srt"
  file_date                                   = "none"
  # Keeps the subtitles that come with a release, forced ones included; Bazarr fills in the rest
  import_extra_files                = true
  minimum_free_space_when_importing = 100
  paths_default_static              = false
  # Next to the library, so Plex and Jellyfin do not see it; emptied after recycle_bin_cleanup_days
  recycle_bin                          = "${var.media_path}/recycle"
  recycle_bin_cleanup_days             = 7
  rescan_after_refresh                 = "always"
  script_import_path                   = ""
  set_permissions_linux                = false
  skip_free_space_check_when_importing = false
  use_script_import                    = false
}
