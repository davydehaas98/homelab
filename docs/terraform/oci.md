# oci

Source: [`terraform/oci/`](https://github.com/davydehaas98/homelab/tree/main/terraform/oci)

What runs on the Always Free tier of Oracle Cloud, all in the compartment `tf-compartment` of
[`oci-bootstrap`](oci-bootstrap.md). Keep new resources within the free tier: the quota there refuses paid
compute shapes, but not every other paid service.

**State** is in the bucket `terraform-state` of `oci-bootstrap`, key `oci/terraform.tfstate`.

**CI** (`.github/workflows/terraform-oci.yaml`) runs on pushes to `main` that touch `terraform/oci/` and on manual
runs. A plan with changes is applied right after, with no approval, so a merge to `main` changes Oracle Cloud. It uses
the user `terraform-ci` and needs the repository secrets `OCI_TENANCY_OCID`, `OCI_USER_OCID`, `OCI_FINGERPRINT` and
`OCI_PRIVATE_KEY`.

**Locally**, the provider and the backend read profile `DEFAULT` in `~/.oci/config`, which the dev container mounts
read-only, and `tenancy_ocid` from `terraform.tfvars` (gitignored). In the dev container:
`terraform init && terraform plan`. Commit `.terraform.lock.hcl`, and after a provider bump refresh it with
`terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64`.
