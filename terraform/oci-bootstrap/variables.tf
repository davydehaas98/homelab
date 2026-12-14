variable "tenancy_ocid" {
  description = "OCID of the tenancy, the root compartment"
  type        = string
}

variable "ci_user_email" {
  description = "Primary email of the user terraform-ci, which the identity domain requires"
  type        = string
}
