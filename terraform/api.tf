# The GraphQL API on Cloud Run, reached through the Firebase Hosting rewrite of /api/** (firebase.json).

locals {
  region = "europe-west1"
}

resource "google_artifact_registry_repository" "containers" {
  location      = local.region
  repository_id = "containers"
  format        = "DOCKER"

  # Keep the 5 newest images; older revisions can't be rolled back to after this.
  cleanup_policies {
    id     = "delete-old"
    action = "DELETE"
    condition {
      tag_state = "ANY"
    }
  }
  cleanup_policies {
    id     = "keep-recent"
    action = "KEEP"
    most_recent_versions {
      keep_count = 5
    }
  }

  depends_on = [google_project_service.apis]
}

# The API calls no GCP services, so this account has no roles.
resource "google_service_account" "api" {
  account_id   = "graphql-fish-api"
  display_name = "graphql.fish API (Cloud Run runtime)"

  depends_on = [google_project_service.apis]
}

resource "google_cloud_run_v2_service" "api" {
  name     = "graphql-fish-api"
  location = local.region
  ingress  = "INGRESS_TRAFFIC_ALL" # Hosting rewrites call the service over the internet

  template {
    service_account = google_service_account.api.email

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    containers {
      # Placeholder for the first create; CI deploys the real image (see ignore_changes).
      image = "us-docker.pkg.dev/cloudrun/container/hello"

      resources {
        # Below 1 CPU Cloud Run forces concurrency 1; ~90 MB RSS in use.
        limits = {
          cpu    = "1"
          memory = "256Mi"
        }
        cpu_idle = true
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      client,
      client_version,
    ]
  }

  depends_on = [google_project_service.apis]
}

resource "google_cloud_run_v2_service_iam_member" "api_public" {
  name     = google_cloud_run_v2_service.api.name
  location = google_cloud_run_v2_service.api.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
