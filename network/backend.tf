# TERRAMATE: GENERATED AUTOMATICALLY DO NOT EDIT

terraform {
  backend "gcs" {
    bucket = "shipmate-example-shared-state-${var.project_number}"
    prefix = "workspaces/network"
  }
}
