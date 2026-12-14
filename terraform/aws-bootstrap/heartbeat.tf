# The user Alertmanager publishes its heartbeat as, and the role CI applies terraform/aws with. The user's access key
# is made by hand, to keep it out of the state.
locals {
  sns_arn = "arn:aws:sns:eu-central-1:${data.aws_caller_identity.current.account_id}"
}

resource "aws_iam_user" "heartbeat" {
  name = "homelab-heartbeat"
}

resource "aws_iam_user_policy" "heartbeat" {
  name = "homelab-heartbeat"
  user = aws_iam_user.heartbeat.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sns:Publish"
      Resource = "${local.sns_arn}:homelab-heartbeat"
    }]
  })
}

resource "aws_iam_role" "github_aws" {
  name = "github-aws"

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

resource "aws_iam_role_policy" "github_aws" {
  name = "terraform-aws"
  role = aws_iam_role.github_aws.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = local.state_bucket_arn
        Condition = {
          StringLike = { "s3:prefix" = ["aws/homelab/*"] }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "s3:DeleteObject",
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "${local.state_bucket_arn}/aws/homelab/*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:CreateTopic",
          "sns:DeleteTopic",
          "sns:GetTopicAttributes",
          "sns:ListSubscriptionsByTopic",
          "sns:ListTagsForResource",
          "sns:SetTopicAttributes",
          "sns:Subscribe",
          "sns:TagResource"
        ]
        Resource = "${local.sns_arn}:homelab-*"
      },
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:DeleteAlarms",
          "cloudwatch:ListTagsForResource",
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:TagResource"
        ]
        Resource = "arn:aws:cloudwatch:eu-central-1:${data.aws_caller_identity.current.account_id}:alarm:homelab-*"
      },
      # These take no resource
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:DescribeAlarms",
          "sns:GetSubscriptionAttributes",
          "sns:Unsubscribe"
        ]
        Resource = "*"
      }
    ]
  })
}
