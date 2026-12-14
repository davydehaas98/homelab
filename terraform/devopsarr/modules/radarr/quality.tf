locals {
  quality_sources = { bluray = "bluray", webrip = "webrip", webdl = "webdl", tv = "tv" }

  profile_scores = {
    for profile_key, profile in var.quality_profiles : profile_key => {
      for format_key, format in var.custom_formats : format_key => try(format.scores[profile_key], 0)
    }
  }
}

resource "radarr_custom_format" "this" {
  for_each = { for key, format in var.custom_formats : key => format if contains(format.apps, "radarr") }

  include_custom_format_when_renaming = false
  name                                = each.value.name
  specifications = [
    for specification in each.value.specifications : {
      implementation = try(specification.implementation, "ReleaseTitleSpecification")
      name           = specification.name
      negate         = try(specification.negate, false)
      required       = true
      value          = specification.value
    }
  ]
}

resource "radarr_quality_profile" "this" {
  for_each = var.quality_profiles

  cutoff              = each.value.cutoff.radarr
  cutoff_format_score = 60
  format_items = [
    for key, format in radarr_custom_format.this : {
      format = format.id
      name   = format.name
      score  = local.profile_scores[each.key][key]
    }
    if local.profile_scores[each.key][key] != 0
  ]
  language = {
    id   = -1
    name = "Any"
  }
  min_format_score         = 0
  min_upgrade_format_score = 10
  name                     = each.value.name
  quality_groups = [
    for group in each.value.groups : {
      id   = try(group.id, null)
      name = try(group.name, null)
      qualities = [
        for quality in group.qualities : merge(var.qualities[quality], {
          source = local.quality_sources[var.qualities[quality].source]
        })
      ]
    }
  ]
  upgrade_allowed = true
}

resource "radarr_quality_definition" "this" {
  for_each = var.quality_definitions

  id             = each.value.id
  title          = each.key
  min_size       = each.value.min_size
  preferred_size = each.value.preferred_size
  max_size       = each.value.max_size
}
