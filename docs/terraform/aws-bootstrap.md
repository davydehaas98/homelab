# aws-bootstrap

Source: [`terraform/aws-bootstrap/`](https://github.com/davydehaas98/homelab/tree/main/terraform/aws-bootstrap)

The S3 bucket `davydehaas-terraform-state` that holds the state of the other stacks, the monthly AWS cost budget, which
mails `alert_email`, the GitHub Actions OIDC provider, and one role per stack that CI assumes through it. Each role can
only reach its own stack's key prefix in the bucket, plus the AWS permissions that stack's provider needs; none can
change IAM. The roles trust `main` of this repository only.

`backup.tf` holds the bucket `davydehaas-homelab-backup` of the [off-site backup copy](../kubernetes/velero.md) and its
IAM user `homelab-backup`, whose access key is made by hand. It is here so CI can't touch it.

`heartbeat.tf` holds the IAM user of the [heartbeat](aws.md) and the role of the `aws` stack.

**State** is in the bucket it creates, key `bootstrap/terraform.tfstate`, kept from before this stack was renamed from
`bootstrap`.

**Applying** is by hand only, never by CI, with the administrator credentials in the AWS profile `bootstrap`; keep them
out of shared terminals. The dev container does not mount `~/.aws`, so add that mount first, then run
`AWS_PROFILE=bootstrap terraform init && terraform plan`, with `alert_email` in
`TF_VAR_alert_email`. Building the bucket from nothing needs the backend block left out on the first apply, and `terraform init -migrate-state` after.
