locals {
  cidr = {
    dev  = "10.10.0.0/16"
    prod = "10.20.0.0/16"
  }
}

resource "google_storage_bucket_object" "network" {
  bucket  = "shipmate-example-${terraform.workspace}-160573387800"
  name    = "workspaces/network.txt"
  content = "cidr = ${local.cidr[terraform.workspace]}"
}

data "google_storage_bucket_object" "probe" {
  bucket = "shipmate-example-shared-state-160573387800"
  name   = "workspaces/network/prod.tfstate"
}
