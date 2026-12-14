module "lidarr" {
  source = "./modules/lidarr"

  discord_web_hook_url = var.lidarr_discord_web_hook_url
}
