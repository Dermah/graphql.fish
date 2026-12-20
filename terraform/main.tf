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

# slides.graphql.fish: redirects to graphql.fish/slides/ (firebase.json target "slides").
resource "google_firebase_hosting_site" "slides" {
  provider = google-beta

  site_id = "slides-graphql-fish"

  depends_on = [google_firebase_project.this]
}

# api.graphql.fish: proxies to the Cloud Run service (firebase.json target "api").
resource "google_firebase_hosting_site" "api" {
  provider = google-beta

  site_id = "api-graphql-fish"

  depends_on = [google_firebase_project.this]
}

locals {
  custom_domains = {
    "graphql.fish"        = google_firebase_hosting_site.default.site_id
    "slides.graphql.fish" = google_firebase_hosting_site.slides.site_id
    "api.graphql.fish"    = google_firebase_hosting_site.api.site_id
  }
}

# DNS stays in Route 53 and is changed by hand.
resource "google_firebase_hosting_custom_domain" "this" {
  provider = google-beta
  for_each = local.custom_domains

  site_id       = each.value
  custom_domain = each.key
  # The records are added by hand, so don't block apply waiting for them.
  wait_dns_verification = false
}

# The records Firebase wants (required_action ADD) or wants gone (REMOVE): the ownership
# TXT and the A/AAAA records that send traffic to Hosting.
# Re-read with `terraform apply -refresh-only` then `terraform output` after DNS changes.
output "dns_updates" {
  value = {
    for domain, d in google_firebase_hosting_custom_domain.this : domain => flatten([
      for u in d.required_dns_updates : [
        for set in u.desired : [
          for r in set.records : "${r.required_action} ${r.domain_name} ${r.type} ${r.rdata}"
        ]
      ]
    ])
  }
}

# The ACME challenge Firebase wants before it can issue each certificate.
output "cert_challenges" {
  value = {
    for domain, d in google_firebase_hosting_custom_domain.this : domain => flatten([
      for c in d.cert : [
        for v in c.verification : [
          for dns in v.dns : [
            for set in dns.desired : [
              for r in set.records : "${r.required_action} ${r.domain_name} ${r.type} ${r.rdata}"
            ]
          ]
        ]
      ]
    ])
  }
}

output "cert_states" {
  value = { for domain, d in google_firebase_hosting_custom_domain.this : domain => {
    ownership = d.ownership_state
    host      = d.host_state
    cert      = try(d.cert[0].state, "none yet")
  } }
}
