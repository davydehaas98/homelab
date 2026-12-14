variable "category" {
  description = "SABnzbd category"
  type        = string
}

variable "custom_formats" {
  description = "Custom formats and their score per quality profile"
  type        = any
}

variable "discord_web_hook_url" {
  description = "Discord webhook URL for the notifications"
  type        = string
  sensitive   = true
}

variable "media_path" {
  description = "Folder that holds the library and recycle folders"
  type        = string
}

variable "qualities" {
  description = "Qualities that the profiles refer to"
  type        = any
}

variable "quality_definitions" {
  description = "Size limits per quality"
  type        = any
}

variable "quality_profiles" {
  description = "Quality profiles to create"
  type        = any
}

variable "sabnzbd_api_key" {
  description = "SABnzbd API key"
  type        = string
  sensitive   = true
}
