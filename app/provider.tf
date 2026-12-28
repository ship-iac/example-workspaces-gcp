# TERRAMATE: GENERATED AUTOMATICALLY DO NOT EDIT

language {
  compatible_with {
    opentofu = ">= 1.13"
  }
}
terraform {
  required_version = ">= 1.13"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}
provider "google" {
  project = var.project_id
  region  = "us-east1"
}
