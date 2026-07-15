resource "google_firebase_project" "default" {
  provider = google-beta
  project  = var.project_id
}

resource "google_firebase_android_app" "android_app" {
  provider     = google-beta
  project      = var.project_id
  display_name = "quest.ph-flutter-app"
  package_name = "com.example.quest_ph_flutter_app"
  sha1_hashes  = ["FD:4C:D8:CF:C1:59:10:C0:2B:D5:51:B0:A6:DA:2D:CC:4F:16:33:BF"]

  depends_on = [google_firebase_project.default]
}

resource "google_firestore_index" "applications_index" {
  project     = var.project_id
  database    = "(default)"
  collection  = "applications"
  query_scope = "COLLECTION_GROUP"

  fields {
    field_path = "applicantId"
    order      = "ASCENDING"
  }

  fields {
    field_path = "appliedAt"
    order      = "DESCENDING"
  }
}

resource "google_firestore_index" "job_applications_index" {
  project     = var.project_id
  database    = "(default)"
  collection  = "applications"
  query_scope = "COLLECTION"

  fields {
    field_path = "jobId"
    order      = "ASCENDING"
  }

  fields {
    field_path = "appliedAt"
    order      = "DESCENDING"
  }
}

resource "null_resource" "firebase_rules" {
  triggers = {
    firestore_rules_hash = filemd5("${path.module}/firestore.rules")
    storage_rules_hash   = filemd5("${path.module}/storage.rules")
  }

  provisioner "local-exec" {
    command = "firebase deploy --only firestore:rules,storage --project ${var.project_id} --config firebase.json"
    working_dir = path.module
  }
}

resource "google_storage_bucket" "default" {
  name                        = "quest-ph-user-media"
  project                     = var.project_id
  location                    = var.region
  uniform_bucket_level_access = true

  cors {
    origin          = ["*"]
    method          = ["GET", "PUT"]
    response_header = ["Content-Type"]
    max_age_seconds = 3600
  }
}

resource "google_storage_bucket_iam_member" "public_read" {
  bucket = google_storage_bucket.default.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

