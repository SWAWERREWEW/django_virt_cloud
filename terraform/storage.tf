locals {
  static_bucket    = "${var.bucket_prefix}-static"
  artifacts_bucket = "${var.bucket_prefix}-artifacts"
  static_url       = "https://storage.yandexcloud.net/${local.static_bucket}/"
}

resource "yandex_storage_bucket" "static" {
  bucket     = local.static_bucket
  folder_id  = var.folder_id
  access_key = yandex_iam_service_account_static_access_key.runtime.access_key
  secret_key = yandex_iam_service_account_static_access_key.runtime.secret_key

  anonymous_access_flags {
    read        = true
    list        = false
    config_read = false
  }

  depends_on = [yandex_resourcemanager_folder_iam_member.storage]
}

resource "yandex_storage_bucket" "artifacts" {
  bucket     = local.artifacts_bucket
  folder_id  = var.folder_id
  access_key = yandex_iam_service_account_static_access_key.runtime.access_key
  secret_key = yandex_iam_service_account_static_access_key.runtime.secret_key

  depends_on = [yandex_resourcemanager_folder_iam_member.storage]
}

resource "yandex_storage_object" "styles" {
  bucket       = yandex_storage_bucket.static.bucket
  key          = "women/css/styles.css"
  source       = "${path.module}/../sitewomen/static/women/css/styles.css"
  content_type = "text/css"
  acl          = "public-read"
  access_key   = yandex_iam_service_account_static_access_key.runtime.access_key
  secret_key   = yandex_iam_service_account_static_access_key.runtime.secret_key
}

data "archive_file" "app" {
  type        = "zip"
  source_dir  = "${path.module}/../sitewomen"
  output_path = "${path.module}/build/sitewomen.zip"
  excludes = [
    ".env",
    "db.sqlite3",
    "db.sqlite3-journal",
    "db_old.sqlite3",
    "media",
    "media/**",
    "uploads",
    "uploads/**",
    "uploads_model",
    "uploads_model/**",
    "**/__pycache__/**",
  ]
}

resource "yandex_storage_object" "app_zip" {
  bucket       = yandex_storage_bucket.artifacts.bucket
  key          = "sitewomen.zip"
  source       = data.archive_file.app.output_path
  content_type = "application/zip"
  access_key   = yandex_iam_service_account_static_access_key.runtime.access_key
  secret_key   = yandex_iam_service_account_static_access_key.runtime.secret_key
}

resource "yandex_storage_object" "requirements" {
  bucket       = yandex_storage_bucket.artifacts.bucket
  key          = "req.txt"
  source       = "${path.module}/../req.txt"
  content_type = "text/plain"
  access_key   = yandex_iam_service_account_static_access_key.runtime.access_key
  secret_key   = yandex_iam_service_account_static_access_key.runtime.secret_key
}
