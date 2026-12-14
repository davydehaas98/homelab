locals {
  quality_sources = { bluray = "bluray", webrip = "webRip", webdl = "web", tv = "television" }

  profile_scores = {
    for profile_key, profile in var.quality_profiles : profile_key => {
      for format_key, format in var.custom_formats : format_key => try(format.scores[profile_key], 0)
    }
  }
}

resource "sonarr_custom_format" "this" {
  for_each = { for key, format in var.custom_formats : key => format if contains(format.apps, "sonarr") }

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

resource "sonarr_quality_profile" "this" {
  for_each = var.quality_profiles

  cutoff = each.value.cutoff.sonarr
  # Includes Multi Audio, so other-language series wait for a release with English
  cutoff_format_score = 60
  format_items = [
    for key, format in sonarr_custom_format.this : {
      format = format.id
      name   = format.name
      score  = local.profile_scores[each.key][key]
    }
    # The apps leave formats scored 0 out of a profile
    if local.profile_scores[each.key][key] != 0
  ]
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

resource "sonarr_quality_definition" "this" {
  for_each = var.quality_definitions

  id             = each.value.id
  title          = each.key
  min_size       = each.value.min_size
  preferred_size = each.value.preferred_size
  max_size       = each.value.max_size
}
