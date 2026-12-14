terraform {
  required_version = "~> 1.17"

  required_providers {
    lidarr = {
      source  = "devopsarr/lidarr"
      version = "1.13.0"
    }
    prowlarr = {
      source  = "devopsarr/prowlarr"
      version = "3.2.2"
    }
    radarr = {
      source  = "devopsarr/radarr"
      version = "2.6.0"
    }
    sonarr = {
      source  = "devopsarr/sonarr"
      version = "3.6.0"
    }
  }
}
