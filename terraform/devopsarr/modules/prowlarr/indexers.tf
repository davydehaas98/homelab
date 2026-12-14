resource "prowlarr_sync_profile" "usenet" {
  enable_automatic_search   = true
  enable_interactive_search = true
  enable_rss                = true
  minimum_seeders           = 0
  name                      = "Usenet"
}

resource "prowlarr_indexer" "nzbgeek" {
  app_profile_id  = prowlarr_sync_profile.usenet.id
  config_contract = "NewznabSettings"
  enable          = true
  fields = [
    {
      name            = "apiKey"
      sensitive_value = var.nzbgeek_api_key
    },
    {
      name       = "apiPath"
      text_value = "/api"
    },
    {
      name         = "baseSettings.limitsUnit"
      number_value = 0
    },
    {
      name       = "baseUrl"
      text_value = "https://api.nzbgeek.info"
    },
    {
      name = "vipExpiration"
    },
  ]
  implementation = "Newznab"
  name           = "NZBgeek"
  priority       = 10
  protocol       = "usenet"
  redirect       = true
  tags           = []
}
