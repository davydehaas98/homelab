# Everything the oci stack makes goes here
resource "oci_identity_compartment" "homelab" {
  compartment_id = var.tenancy_ocid
  name           = "tf-compartment"
  description    = "Compartment for Terraform resources."
}
