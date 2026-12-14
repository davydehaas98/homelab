data "oci_objectstorage_namespace" "this" {
  compartment_id = var.tenancy_ocid
}

# Holds the state of both OCI stacks. In the root compartment, out of reach of the CI policy on tf-compartment.
resource "oci_objectstorage_bucket" "terraform_state" {
  compartment_id        = var.tenancy_ocid
  namespace             = data.oci_objectstorage_namespace.this.namespace
  name                  = "terraform-state"
  access_type           = "NoPublicAccess"
  storage_tier          = "Standard"
  versioning            = "Enabled"
  object_events_enabled = false

  lifecycle {
    prevent_destroy = true
  }
}
