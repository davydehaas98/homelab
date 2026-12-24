resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

locals {
  github_oidc_sub_condition = {
    StringLike = {
      "token.actions.githubusercontent.com:sub" : [
        "repo:davydehaas98/homelab:ref:refs/heads/main"
      ]
    }
    StringEquals = {
      "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
    }
  }

  state_bucket_arn = "arn:aws:s3:::davydehaas-terraform-state"

  cloudflare_zones = {
    dev = "davydehaas.dev"
    nl  = "davydehaas.nl"
  }
}

# A role per zone, for the state of its stack in terraform/cloudflare
resource "aws_iam_role" "github_state_cloudflare" {
  for_each = local.cloudflare_zones

  name = "github-state-cloudflare-${each.key}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = local.github_oidc_sub_condition
    }]
  })
}

resource "aws_iam_role_policy" "github_state_cloudflare" {
  for_each = local.cloudflare_zones

  name = "terraform-state-cloudflare-${each.key}"
  role = aws_iam_role.github_state_cloudflare[each.key].name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketAcl",
          "s3:GetBucketCORS",
          "s3:GetBucketLocation",
          "s3:GetBucketPolicy",
          "s3:GetBucketVersioning",
          "s3:GetBucketWebsite"
        ]
        Resource = local.state_bucket_arn
      },
      {
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = local.state_bucket_arn
        Condition = {
          StringLike = { "s3:prefix" = ["cloudflare/${each.value}/*"] }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${local.state_bucket_arn}/cloudflare/${each.value}/*"
      }
    ]
  })
}

moved {
  from = aws_iam_role.github_state_cloudflare_dev
  to   = aws_iam_role.github_state_cloudflare["dev"]
}

moved {
  from = aws_iam_role_policy.github_state_cloudflare_dev
  to   = aws_iam_role_policy.github_state_cloudflare["dev"]
}

moved {
  from = aws_iam_role.github_state_cloudflare_nl
  to   = aws_iam_role.github_state_cloudflare["nl"]
}

moved {
  from = aws_iam_role_policy.github_state_cloudflare_nl
  to   = aws_iam_role_policy.github_state_cloudflare["nl"]
}
