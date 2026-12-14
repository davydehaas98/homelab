# oci-bootstrap

Source: [`terraform/oci-bootstrap/`](https://github.com/davydehaas98/homelab/tree/main/terraform/oci-bootstrap)

The base of the Always Free tier of Oracle Cloud in `eu-amsterdam-1`: the compartment `tf-compartment` that the
[`oci`](oci.md) stack fills, the bucket `terraform-state` that holds the state of both stacks, the user
`terraform-ci` that CI applies `oci` with, and the quota `free-tier`.

The policy `terraform-ci` lets that user manage everything in `tf-compartment` and the objects in the bucket, which sits
in the root compartment so CI can't change it. The quota caps `tf-compartment` at the free compute (4 A1 cores, 24 GB of
A1 memory, 2 E2 micro cores) and 200 GB of block storage; other shapes are zero there.

**State** is in the bucket, key `oci-bootstrap/terraform.tfstate`. The bucket was made with the OCI CLI, as the backend
needs it before the first `terraform init`; to build it from nothing, leave the backend block out on the first apply
and run `terraform init -migrate-state` after. `prevent_destroy` keeps it.

**Applying** is by hand only, never by CI, with the administrator key of profile `DEFAULT` in `~/.oci/config`, which the
dev container mounts read-only; its `key_file` must be under `~/.oci` as `~/.oci/<file>`. `tenancy_ocid` and
`ci_user_email`, which the identity domain requires, are in `terraform.tfvars` (gitignored). In the dev container:
`terraform init && terraform plan`.

**The CI key**: `terraform-ci.pub.pem` is the public half of the key of `terraform-ci`. To rotate it, make a new pair
with `openssl genrsa` and `openssl rsa -pubout`, replace this file, apply, and update the secrets `OCI_PRIVATE_KEY` and
`OCI_FINGERPRINT` (`openssl rsa -pubout -outform DER -in <key> | openssl md5 -c`).
