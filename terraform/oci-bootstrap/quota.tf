# Caps tf-compartment at the Always Free compute and block storage, so CI can't make paid ones
resource "oci_limits_quota" "free_tier" {
  compartment_id = var.tenancy_ocid
  name           = "free-tier"
  description    = "Always Free limits of tf-compartment"

  statements = [
    "zero compute-core quotas in compartment ${oci_identity_compartment.homelab.name}",
    "zero compute-memory quotas in compartment ${oci_identity_compartment.homelab.name}",
    "set compute-core quota standard-a1-core-count to 4 in compartment ${oci_identity_compartment.homelab.name}",
    "set compute-memory quota standard-a1-memory-count to 24 in compartment ${oci_identity_compartment.homelab.name}",
    "set compute-core quota standard-e2-micro-core-count to 2 in compartment ${oci_identity_compartment.homelab.name}",
    "set block-storage quota total-storage-gb to 200 in compartment ${oci_identity_compartment.homelab.name}",
  ]
}
