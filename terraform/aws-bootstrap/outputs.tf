output "github_state_cloudflare_role_arns" {
  value = { for zone, role in aws_iam_role.github_state_cloudflare : zone => role.arn }
}
