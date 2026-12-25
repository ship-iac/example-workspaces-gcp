locals {
  replicas = {
    dev  = 1
    prod = 3
  }
}

resource "google_storage_bucket_object" "app" {
  bucket  = "shipmate-example-${terraform.workspace}-160573387800"
  name    = "workspaces/app.txt"
  content = "replicas = ${local.replicas[terraform.workspace]}"
}

data "google_storage_bucket_object" "probe" {
  bucket = "shipmate-example-prod-state-160573387800"
  name   = "tfvars/network/default.tfstate"
}
