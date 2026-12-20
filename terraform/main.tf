terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.8"
    }
    # google_firebase_project and google_firebase_hosting_site only exist in google-beta.
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 8.8"
    }
  }

  backend "gcs" {
    prefix = "graphql-fish"
  }
}

locals {
  project = "dermah-graphql-fish"
}

# Applied by hand with GOOGLE_OAUTH_ACCESS_TOKEN (user credentials), which need a quota project.
provider "google" {
  project               = local.project
  billing_project       = local.project
  user_project_override = true
}

provider "google-beta" {
  project               = local.project
  billing_project       = local.project
  user_project_override = true
}

resource "google_project_service" "apis" {
  for_each = toset([
    "firebase.googleapis.com",
    "firebasehosting.googleapis.com",
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "iam.googleapis.com",
  ])

  service = each.key
}

resource "google_firebase_project" "this" {
  provider = google-beta

  depends_on = [google_project_service.apis]
}

resource "google_firebase_hosting_site" "default" {
  provider = google-beta

  site_id = local.project

  depends_on = [google_firebase_project.this]
}
