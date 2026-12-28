locals {
  cidr = {
    dev  = "10.10.0.0/16"
    prod = "10.20.0.0/16"
  }
}

resource "google_storage_bucket_object" "network" {
  bucket  = "shipmate-example-${terraform.workspace}-${var.project_number}"
  name    = "workspaces/network.txt"
  content = "cidr = ${local.cidr[terraform.workspace]}"
}
