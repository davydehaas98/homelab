# The off-site copy of the nightly backups (kubernetes/storage/velero). It is here, applied by hand, so CI can't touch
# it. The user of the sync jobs can't delete old versions, so what it overwrites or deletes stays: for a week, and the
# photos (kubernetes/home/immich) for good. Its access key is made by hand, to keep it out of the state.
resource "aws_s3_bucket" "backup" {
  bucket = "davydehaas-homelab-backup"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_public_access_block" "backup" {
  bucket = aws_s3_bucket.backup.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "backup" {
  bucket = aws_s3_bucket.backup.id

  versioning_configuration {
    status = "Enabled"
  }
}

# The folders of the nightly copy (velero, cnpg, talos-backup), whose old versions expire. rclone encrypts the names, so
# a new password or salt changes them. Any other folder, such as the photos, keeps its old versions.
locals {
  expiring_folders = [
    "59aq888e2cts8g54nai5so32ss/",
    "6f7650ume3u96ahbh5sf14ie90/",
    "eg0rsrj984pcvblma1et1gfha0/",
  ]
}

resource "aws_s3_bucket_lifecycle_configuration" "backup" {
  bucket = aws_s3_bucket.backup.id

  dynamic "rule" {
    for_each = local.expiring_folders

    content {
      id     = "expire-old-versions-${trimsuffix(rule.value, "/")}"
      status = "Enabled"

      filter {
        prefix = rule.value
      }

      noncurrent_version_expiration {
        noncurrent_days = 7
      }
    }
  }

  rule {
    id     = "clean-up"
    status = "Enabled"

    filter {}

    expiration {
      expired_object_delete_marker = true
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }

  depends_on = [aws_s3_bucket_versioning.backup]
}

resource "aws_iam_user" "backup" {
  name = "homelab-backup"
}

resource "aws_iam_user_policy" "backup" {
  name = "homelab-backup"
  user = aws_iam_user.backup.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.backup.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:DeleteObject",
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.backup.arn}/*"
      }
    ]
  })
}
