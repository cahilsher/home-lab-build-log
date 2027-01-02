terraform {
  # Works with OpenTofu (open source, MPL 2.0) and Terraform (source-available, BUSL 1.1).
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region = var.home_region

  # Refuses to run against any account except the one you name.
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Project   = "home-lab"
      ManagedBy = "infrastructure-as-code"
    }
  }
}
