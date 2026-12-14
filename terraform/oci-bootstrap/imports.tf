# Made by the oci stack of home-server and taken over from the oci stack here
data "oci_identity_compartments" "existing" {
  compartment_id = var.tenancy_ocid
  name           = "tf-compartment"
}

import {
  to = oci_identity_compartment.homelab
  id = data.oci_identity_compartments.existing.compartments[0].id
}

# Made with the OCI CLI before the backend could use it
import {
  to = oci_objectstorage_bucket.terraform_state
  id = "n/${data.oci_objectstorage_namespace.this.namespace}/b/terraform-state"
}
