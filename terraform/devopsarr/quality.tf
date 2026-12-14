# Both apps use the same quality ids, but name the sources differently
locals {
  qualities = {
    bluray_720p  = { id = 6, name = "Bluray-720p", resolution = 720, source = "bluray" }
    webrip_720p  = { id = 14, name = "WEBRip-720p", resolution = 720, source = "webrip" }
    webdl_720p   = { id = 5, name = "WEBDL-720p", resolution = 720, source = "webdl" }
    hdtv_720p    = { id = 4, name = "HDTV-720p", resolution = 720, source = "tv" }
    bluray_1080p = { id = 7, name = "Bluray-1080p", resolution = 1080, source = "bluray" }
    webrip_1080p = { id = 15, name = "WEBRip-1080p", resolution = 1080, source = "webrip" }
    webdl_1080p  = { id = 3, name = "WEBDL-1080p", resolution = 1080, source = "webdl" }
    hdtv_1080p   = { id = 9, name = "HDTV-1080p", resolution = 1080, source = "tv" }
    bluray_2160p = { id = 19, name = "Bluray-2160p", resolution = 2160, source = "bluray" }
    webrip_2160p = { id = 17, name = "WEBRip-2160p", resolution = 2160, source = "webrip" }
    webdl_2160p  = { id = 18, name = "WEBDL-2160p", resolution = 2160, source = "webdl" }
    hdtv_2160p   = { id = 16, name = "HDTV-2160p", resolution = 2160, source = "tv" }
  }

  # Best to worst; named groups share a rank
  quality_groups = {
    hd = [
      { qualities = ["bluray_1080p"] },
      { id = 1002, name = "WEB 1080p", qualities = ["webrip_1080p", "webdl_1080p"] },
      { qualities = ["hdtv_1080p"] },
      { qualities = ["bluray_720p"] },
      { id = 1001, name = "WEB 720p", qualities = ["webrip_720p", "webdl_720p"] },
      { qualities = ["hdtv_720p"] },
    ]
    uhd = [
      { qualities = ["bluray_2160p"] },
      { id = 1003, name = "WEB 2160p", qualities = ["webrip_2160p", "webdl_2160p"] },
      { qualities = ["hdtv_2160p"] },
      { qualities = ["bluray_1080p"] },
      { id = 1002, name = "WEB 1080p", qualities = ["webrip_1080p", "webdl_1080p"] },
      { qualities = ["hdtv_1080p"] },
    ]
  }

  # Series stop at WEB, movies at Blu-ray
  quality_profiles = {
    hd = {
      name   = "1080p/720p"
      cutoff = { sonarr = 1002, radarr = 7 }
      groups = local.quality_groups.hd
    }
    uhd = {
      name   = "2160p"
      cutoff = { sonarr = 1003, radarr = 19 }
      groups = local.quality_groups.uhd
    }
  }

  # MB per minute against fake releases; the providers cannot leave the maximum empty
  radarr_quality_definitions = {
    "HDTV-720p"    = { id = 15, min_size = 5, preferred_size = 95, max_size = 100 }
    "WEBDL-720p"   = { id = 16, min_size = 5, preferred_size = 95, max_size = 100 }
    "WEBRip-720p"  = { id = 17, min_size = 5, preferred_size = 95, max_size = 100 }
    "Bluray-720p"  = { id = 18, min_size = 5, preferred_size = 95, max_size = 100 }
    "HDTV-1080p"   = { id = 19, min_size = 10, preferred_size = 45, max_size = 65 }
    "WEBDL-1080p"  = { id = 20, min_size = 10, preferred_size = 45, max_size = 65 }
    "WEBRip-1080p" = { id = 21, min_size = 10, preferred_size = 45, max_size = 65 }
    "Bluray-1080p" = { id = 22, min_size = 10, preferred_size = 45, max_size = 65 }
    "HDTV-2160p"   = { id = 24, min_size = 30, preferred_size = 250, max_size = 1000 }
    "WEBDL-2160p"  = { id = 25, min_size = 30, preferred_size = 250, max_size = 1000 }
    "WEBRip-2160p" = { id = 26, min_size = 30, preferred_size = 250, max_size = 1000 }
    "Bluray-2160p" = { id = 27, min_size = 30, preferred_size = 250, max_size = 1000 }
  }

  # Low for small HEVC encodes
  sonarr_quality_definitions = {
    "HDTV-720p"    = { id = 7, min_size = 3, preferred_size = 95, max_size = 125 }
    "WEBRip-720p"  = { id = 10, min_size = 3, preferred_size = 95, max_size = 130 }
    "WEBDL-720p"   = { id = 11, min_size = 3, preferred_size = 95, max_size = 130 }
    "Bluray-720p"  = { id = 12, min_size = 4, preferred_size = 95, max_size = 130 }
    "HDTV-1080p"   = { id = 8, min_size = 4, preferred_size = 30, max_size = 45 }
    "WEBRip-1080p" = { id = 13, min_size = 4, preferred_size = 30, max_size = 45 }
    "WEBDL-1080p"  = { id = 14, min_size = 4, preferred_size = 30, max_size = 45 }
    "Bluray-1080p" = { id = 15, min_size = 4, preferred_size = 30, max_size = 45 }
    "HDTV-2160p"   = { id = 17, min_size = 35, preferred_size = 250, max_size = 1000 }
    "WEBRip-2160p" = { id = 18, min_size = 35, preferred_size = 250, max_size = 1000 }
    "WEBDL-2160p"  = { id = 19, min_size = 35, preferred_size = 250, max_size = 1000 }
    "Bluray-2160p" = { id = 20, min_size = 35, preferred_size = 250, max_size = 1000 }
  }

  # Sonarr 4K numbers its qualities differently, being a newer install
  sonarr_4k_quality_ids = {
    "HDTV-720p"    = 8
    "WEBRip-720p"  = 11
    "WEBDL-720p"   = 12
    "Bluray-720p"  = 13
    "HDTV-1080p"   = 9
    "WEBRip-1080p" = 14
    "WEBDL-1080p"  = 15
    "Bluray-1080p" = 16
    "HDTV-2160p"   = 18
    "WEBRip-2160p" = 19
    "WEBDL-2160p"  = 20
    "Bluray-2160p" = 21
  }
  sonarr_4k_quality_definitions = {
    for title, definition in local.sonarr_quality_definitions :
    title => merge(definition, { id = local.sonarr_4k_quality_ids[title] })
  }
}
