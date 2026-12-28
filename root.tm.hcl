# Every environment keeps its state here, in one file per workspace.
generate_hcl "backend.tf" {
  content {
    terraform {
      backend "gcs" {
        bucket = "shipmate-example-shared-state-${var.project_number}"
        prefix = "workspaces${terramate.stack.path.absolute}"
      }
    }
  }
}

generate_hcl "provider.tf" {
  content {
    # OpenTofu ignores required_version in a .tf file, and tflint asks for it.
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
  }
}
