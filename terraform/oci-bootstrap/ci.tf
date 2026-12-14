resource "oci_identity_group" "terraform_ci" {
  compartment_id = var.tenancy_ocid
  name           = "terraform-ci"
  description    = "GitHub Actions of the oci stack"
}

resource "oci_identity_user" "terraform_ci" {
  compartment_id = var.tenancy_ocid
  name           = "terraform-ci"
  description    = "GitHub Actions of the oci stack"
  email          = var.ci_user_email
}

resource "oci_identity_user_group_membership" "terraform_ci" {
  group_id = oci_identity_group.terraform_ci.id
  user_id  = oci_identity_user.terraform_ci.id
}

# The private key is only in the repository secret OCI_PRIVATE_KEY
resource "oci_identity_api_key" "terraform_ci" {
  user_id   = oci_identity_user.terraform_ci.id
  key_value = file("${path.module}/terraform-ci.pub.pem")
}

resource "oci_identity_policy" "terraform_ci" {
  compartment_id = var.tenancy_ocid
  name           = "terraform-ci"
  description    = "GitHub Actions of the oci stack"

  statements = [
    "Allow group ${oci_identity_group.terraform_ci.name} to manage all-resources in compartment ${oci_identity_compartment.homelab.name}",
    "Allow group ${oci_identity_group.terraform_ci.name} to inspect compartments in tenancy",
    "Allow group ${oci_identity_group.terraform_ci.name} to read objectstorage-namespaces in tenancy",
    "Allow group ${oci_identity_group.terraform_ci.name} to read buckets in tenancy where target.bucket.name = '${oci_objectstorage_bucket.terraform_state.name}'",
    "Allow group ${oci_identity_group.terraform_ci.name} to manage objects in tenancy where target.bucket.name = '${oci_objectstorage_bucket.terraform_state.name}'",
  ]
}
