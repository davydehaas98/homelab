resource "sonarr_root_folder" "this" {
  path = "${var.media_path}/library"
}

resource "sonarr_naming" "this" {
  anime_episode_format       = "{Series TitleYear} - S{season:00}E{episode:00} - {absolute:000} - {Episode CleanTitle} [{Quality Full}]{[MediaInfo VideoDynamicRangeType]}[{MediaInfo VideoBitDepth}bit]{[MediaInfo VideoCodec]}[{Mediainfo AudioCodec} { Mediainfo AudioChannels}]{MediaInfo AudioLanguages}{-Release Group}"
  colon_replacement_format   = 3
  daily_episode_format       = "{Series TitleYear} - {Air-Date} - {Episode CleanTitle} [{Quality Full}]{[MediaInfo VideoDynamicRangeType]}{[Mediainfo AudioCodec}{ Mediainfo AudioChannels]}{MediaInfo AudioLanguages}{[MediaInfo VideoCodec]}{-Release Group}"
  multi_episode_style        = 5
  rename_episodes            = true
  replace_illegal_characters = true
  season_folder_format       = "Season {season:00}"
  series_folder_format       = "{Series TitleYear} {[ImdbId]}"
  specials_folder_format     = "Specials"
  standard_episode_format    = "{Series TitleYear} - S{season:00}E{episode:00} - {Episode CleanTitle} [{Quality Full}]{[MediaInfo VideoDynamicRangeType]}{[Mediainfo AudioCodec}{ Mediainfo AudioChannels]}{MediaInfo AudioLanguages}{[MediaInfo VideoCodec]}{-Release Group}"
}

resource "sonarr_media_management" "this" {
  chmod_folder             = "755"
  chown_group              = ""
  create_empty_folders     = false
  delete_empty_folders     = true
  download_propers_repacks = "doNotPrefer"
  enable_media_info        = true
  episode_title_required   = "bulkSeasonReleases"
  extra_file_extensions    = "srt"
  file_date                = "none"
  hardlinks_copy           = true
  # Keeps the subtitles that come with a release, forced ones included; Bazarr fills in the rest
  import_extra_files = true
  minimum_free_space = 100
  recycle_bin_days   = 7
  # Next to the library, so Plex and Jellyfin do not see it; emptied after recycle_bin_days
  recycle_bin_path            = "${var.media_path}/recycle"
  rescan_after_refresh        = "always"
  set_permissions             = false
  skip_free_space_check       = false
  unmonitor_previous_episodes = false
}
