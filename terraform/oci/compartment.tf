# Made by oci-bootstrap; everything here goes in it
data "oci_identity_compartments" "homelab" {
  compartment_id = var.tenancy_ocid
  name           = "tf-compartment"
}

locals {
  compartment_id = data.oci_identity_compartments.homelab.compartments[0].id
}
