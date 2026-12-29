terraform {
  required_version = ">= 1.5"

  backend "s3" {
    bucket       = "jean-tfstate-platform-2410"
    key          = "production/terraform.tfstate"
    region       = "ca-central-1"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ca-central-1"

  default_tags {
    tags = {
      Project     = "terraform-infra-platform"
      Environment = "production"
      ManagedBy   = "terraform"
    }
  }
}