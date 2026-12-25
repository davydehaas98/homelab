# Adopts the settings on the apps, so a lost state is rebuilt without duplicates; the IDs are those in the apps' API

import {
  to = module.sonarr.sonarr_root_folder.this
  id = "2"
}

import {
  to = module.sonarr.sonarr_naming.this
  id = "1"
}

import {
  to = module.sonarr.sonarr_media_management.this
  id = "1"
}

import {
  to = module.sonarr.sonarr_download_client_sabnzbd.sabnzbd
  id = "2"
}

import {
  to = module.sonarr.sonarr_delay_profile.default
  id = "1"
}

import {
  to = module.sonarr.sonarr_notification_discord.discord
  id = "1"
}

import {
  to = module.sonarr.sonarr_metadata.plex
  id = "4"
}

import {
  to = module.radarr.radarr_root_folder.this
  id = "2"
}

import {
  to = module.radarr.radarr_naming.this
  id = "1"
}

import {
  to = module.radarr.radarr_media_management.this
  id = "1"
}

import {
  to = module.radarr.radarr_download_client_sabnzbd.sabnzbd
  id = "2"
}

import {
  to = module.radarr.radarr_delay_profile.default
  id = "1"
}

import {
  to = module.radarr.radarr_notification_discord.discord
  id = "1"
}

import {
  to = module.lidarr.lidarr_root_folder.this
  id = "2"
}

import {
  to = module.lidarr.lidarr_quality_profile.lossless
  id = "2"
}

import {
  to = module.lidarr.lidarr_naming.this
  id = "1"
}

import {
  to = module.lidarr.lidarr_media_management.this
  id = "1"
}

import {
  to = module.lidarr.lidarr_notification_discord.discord
  id = "1"
}

import {
  to = module.prowlarr.prowlarr_application_sonarr.sonarr
  id = "2"
}

import {
  to = module.prowlarr.prowlarr_application_radarr.radarr
  id = "1"
}

import {
  to = module.prowlarr.prowlarr_application_lidarr.lidarr
  id = "3"
}

import {
  to = module.prowlarr.prowlarr_application_sonarr.sonarr_4k
  id = "5"
}

import {
  to = module.prowlarr.prowlarr_application_radarr.radarr_4k
  id = "6"
}

import {
  to = module.prowlarr.prowlarr_sync_profile.usenet
  id = "2"
}

import {
  to = module.prowlarr.prowlarr_indexer.nzbgeek
  id = "6"
}

import {
  for_each = {
    hevc                  = 1
    avc                   = 2
    surround_sound        = 3
    ten_bit               = 4
    hdr                   = 5
    dv_without_hdr        = 6
    low_quality           = 7
    br_disk               = 8
    three_d               = 9
    not_original_language = 10
    av1                   = 11
    upscaled              = 12
    sdr                   = 13
    repack_proper         = 14
    multi_audio           = 15
  }

  to = module.sonarr.sonarr_custom_format.this[each.key]
  id = each.value
}

import {
  for_each = {
    hd  = 4
    uhd = 5
  }

  to = module.sonarr.sonarr_quality_profile.this[each.key]
  id = each.value
}

import {
  for_each = local.sonarr_quality_definitions

  to = module.sonarr.sonarr_quality_definition.this[each.key]
  id = each.value.id
}

import {
  for_each = {
    ten_bit               = 2
    hevc                  = 3
    surround_sound        = 4
    avc                   = 5
    hdr                   = 6
    br_disk               = 7
    dv_without_hdr        = 8
    av1                   = 9
    low_quality           = 10
    three_d               = 11
    upscaled              = 12
    sdr                   = 13
    repack_proper         = 14
    not_original_language = 15
    multi_audio           = 16
  }

  to = module.radarr.radarr_custom_format.this[each.key]
  id = each.value
}

import {
  for_each = {
    hd  = 4
    uhd = 7
  }

  to = module.radarr.radarr_quality_profile.this[each.key]
  id = each.value
}

import {
  for_each = local.radarr_quality_definitions

  to = module.radarr.radarr_quality_definition.this[each.key]
  id = each.value.id
}

import {
  to = module.radarr_4k.radarr_root_folder.this
  id = "1"
}

import {
  to = module.radarr_4k.radarr_download_client_sabnzbd.sabnzbd
  id = "1"
}

import {
  to = module.radarr_4k.radarr_notification_discord.discord
  id = "1"
}

import {
  for_each = {
    hevc                  = 1
    upscaled              = 2
    av1                   = 3
    br_disk               = 4
    surround_sound        = 5
    low_quality           = 6
    multi_audio           = 7
    avc                   = 8
    three_d               = 9
    hdr                   = 10
    dv_without_hdr        = 11
    not_original_language = 12
    ten_bit               = 13
    sdr                   = 14
    repack_proper         = 15
  }

  to = module.radarr_4k.radarr_custom_format.this[each.key]
  id = each.value
}

import {
  to = module.radarr_4k.radarr_quality_profile.this["uhd"]
  id = "7"
}

import {
  to = module.radarr_4k.radarr_naming.this
  id = "1"
}

import {
  to = module.radarr_4k.radarr_media_management.this
  id = "1"
}

import {
  to = module.radarr_4k.radarr_delay_profile.default
  id = "1"
}

import {
  for_each = local.radarr_quality_definitions

  to = module.radarr_4k.radarr_quality_definition.this[each.key]
  id = each.value.id
}

import {
  to = module.sonarr_4k.sonarr_root_folder.this
  id = "1"
}

import {
  to = module.sonarr_4k.sonarr_download_client_sabnzbd.sabnzbd
  id = "1"
}

import {
  to = module.sonarr_4k.sonarr_notification_discord.discord
  id = "1"
}

import {
  for_each = {
    multi_audio           = 1
    low_quality           = 2
    av1                   = 3
    hevc                  = 4
    br_disk               = 5
    surround_sound        = 6
    ten_bit               = 7
    sdr                   = 8
    avc                   = 9
    upscaled              = 10
    not_original_language = 11
    three_d               = 12
    dv_without_hdr        = 13
    hdr                   = 14
    repack_proper         = 15
  }

  to = module.sonarr_4k.sonarr_custom_format.this[each.key]
  id = each.value
}

import {
  to = module.sonarr_4k.sonarr_quality_profile.this["uhd"]
  id = "7"
}

import {
  to = module.sonarr_4k.sonarr_naming.this
  id = "1"
}

import {
  to = module.sonarr_4k.sonarr_media_management.this
  id = "1"
}

import {
  to = module.sonarr_4k.sonarr_delay_profile.default
  id = "1"
}

import {
  to = module.sonarr_4k.sonarr_metadata.plex
  id = "4"
}

import {
  for_each = local.sonarr_4k_quality_definitions

  to = module.sonarr_4k.sonarr_quality_definition.this[each.key]
  id = each.value.id
}
