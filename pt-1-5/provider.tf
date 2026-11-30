terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Proveidor d'AWS configurat amb la regio indicada a la variable region.
provider "aws" {
  region = var.region
}
