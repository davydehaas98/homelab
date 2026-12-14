terraform {
  required_version = "~> 1.17"

  backend "s3" {
    bucket       = "davydehaas-terraform-state"
    key          = "aws/homelab/terraform.tfstate"
    region       = "eu-central-1"
    use_lockfile = true
    encrypt      = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"

  default_tags {
    tags = {
      "ManagedBy" = "Terraform"
    }
  }
}
