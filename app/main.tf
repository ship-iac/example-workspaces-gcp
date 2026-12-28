locals {
  replicas = {
    dev  = 2
    prod = 2
  }
}

resource "google_storage_bucket_object" "app" {
  bucket  = "shipmate-example-${terraform.workspace}-${var.project_number}"
  name    = "workspaces/app.txt"
  content = "replicas = ${local.replicas[terraform.workspace]}"
}
