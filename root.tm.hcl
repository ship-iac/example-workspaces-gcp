# Every environment keeps its state here, in one file per workspace.
generate_hcl "backend.tf" {
  content {
    terraform {
      backend "gcs" {
        bucket = "shipmate-example-shared-state-160573387800"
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
      project = "project-e3533297-f57e-4825-a0c"
      region  = "us-east1"
    }
  }
}
