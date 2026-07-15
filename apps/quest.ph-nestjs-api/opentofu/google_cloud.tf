resource "google_project_service" "firestore_api" {
  project = var.project_id
  service = "firestore.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "iam_api" {
  project = var.project_id
  service = "iam.googleapis.com"
  disable_on_destroy = false
}

resource "google_service_account" "nestjs_backend_sa" {
  project      = var.project_id
  account_id   = "nestjs-backend-sa"
  display_name = "NestJS Backend Service Account"
}

resource "google_project_iam_member" "firestore_data_editor" {
  project = var.project_id
  role    = "roles/datastore.user"
  member  = "serviceAccount:${google_service_account.nestjs_backend_sa.email}"
}

resource "google_project_iam_member" "firebase_auth_admin" {
  project = var.project_id
  role     = "roles/firebaseauth.admin"
  member  = "serviceAccount:${google_service_account.nestjs_backend_sa.email}"
}

resource "google_project_service" "run_api" {
  project = var.project_id
  service = "run.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "cloudbuild_api" {
  project = var.project_id
  service = "cloudbuild.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "artifactregistry_api" {
  project = var.project_id
  service = "artifactregistry.googleapis.com"
  disable_on_destroy = false
}

resource "google_storage_bucket" "user_media_bucket" {
  project       = var.project_id
  name          = "${var.project_id}-user-media"
  location      = var.region
  uniform_bucket_level_access = true
  force_destroy = false

  cors {
    origin          = ["https://quest-ph.web.app", "http://localhost:7357"]
    method          = ["GET", "POST", "PUT", "DELETE", "HEAD"]
    response_header = ["Content-Type", "Authorization"]
    max_age_seconds = 3600
  }
}

resource "google_project_service" "secretmanager_api" {
  project = var.project_id
  service = "secretmanager.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "eventarc_api" {
  project = var.project_id
  service = "eventarc.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_iam_member" "eventarc_service_agent_role" {
  project = var.project_id
  role     = "roles/eventarc.serviceAgent"
  member  = "serviceAccount:service-365339645761@gcp-sa-eventarc.iam.gserviceaccount.com"
}

resource "google_secret_manager_secret_iam_member" "firebase_admin_key_accessor" {
  project   = var.project_id
  secret_id = "firebase-admin-key"
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.nestjs_backend_sa.email}"
}
