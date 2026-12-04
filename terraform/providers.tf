terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "vinyl-data-platform-tfstate-4821"
    key          = "terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}