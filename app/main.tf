locals {
  replicas = {
    dev  = 1
    prod = 3
  }
}

resource "google_storage_bucket_object" "app" {
  bucket  = "shipmate-example-${terraform.workspace}-${var.project_number}"
  name    = "workspaces/app.txt"
  content = "replicas = ${local.replicas[terraform.workspace]}"
}
