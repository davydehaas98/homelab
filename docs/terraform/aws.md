# aws

Source: [`terraform/aws/`](https://github.com/davydehaas98/homelab/tree/main/terraform/aws)

A dead man's switch outside the home: Alertmanager publishes its always-firing `Watchdog` alert to the SNS topic
`homelab-heartbeat` every 5 minutes, and a CloudWatch alarm mails through `homelab-alerts` when nothing arrives for
30 minutes. State is in the bucket of [`aws-bootstrap`](aws-bootstrap.md), key `aws/homelab/terraform.tfstate`.

**Applying** is by CI on a merge to `main`, with the role `github-aws` and the repository secret `ALERT_EMAIL`. Confirm
the subscription by the link in the first mail. Apply `aws-bootstrap` first: it holds that role and the IAM user of
Alertmanager, as CI can't change IAM.

## Alertmanager's key

Make an access key
for the IAM user `homelab-heartbeat` and seal it from the repository root:

```shell
read -r -p 'Access key ID: ' id
read -r -s -p 'Secret access key: ' key && echo
printf '[default]\naws_access_key_id=%s\naws_secret_access_key=%s\n' "$id" "$key" |
  kubectl create secret generic alertmanager-heartbeat -n prometheus --from-file=credentials=/dev/stdin \
    --dry-run=client -o yaml |
  kubeseal --controller-namespace kube-system --controller-name sealed-secrets-controller --format yaml \
    > kubernetes/monitoring/prometheus/templates/alertmanager-heartbeat.yaml
unset id key
```
