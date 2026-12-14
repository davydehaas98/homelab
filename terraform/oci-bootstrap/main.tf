terraform {
  required_version = "~> 1.17"

  # The bucket of state.tf
  backend "oci" {
    bucket              = "terraform-state"
    namespace           = "axr2p2svmbi9"
    key                 = "oci-bootstrap/terraform.tfstate"
    region              = "eu-amsterdam-1"
    auth                = "APIKey"
    config_file_profile = "DEFAULT"
  }

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "9.16.0"
    }
  }
}

# Reads ~/.oci/config, mounted into the dev container
provider "oci" {
  auth                = "APIKey"
  config_file_profile = "DEFAULT"

  ignore_defined_tags = [
    "Oracle-Tags.CreatedBy",
    "Oracle-Tags.CreatedOn"
  ]
}
