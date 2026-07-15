terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
      version = "~> 5.0"
    }
  }
  # Configure a GCS bucket for OpenTofu state
  backend "gcs" {
    bucket = "quest-ph-tf-state" # This bucket needs to be created manually or via a separate script
    prefix = "terraform/state"
  }
}

provider "google" {
  project = var.project_id
  region  = "asia-southeast1"
}