resource "yandex_iam_service_account" "runtime" {
  name        = "sitewomen-runtime"
  description = "Читает секреты Lockbox и объекты закрытого бакета"
}

resource "yandex_resourcemanager_folder_iam_member" "storage" {
  folder_id = var.folder_id
  role      = "storage.editor"
  member    = "serviceAccount:${yandex_iam_service_account.runtime.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "lockbox" {
  folder_id = var.folder_id
  role      = "lockbox.payloadViewer"
  member    = "serviceAccount:${yandex_iam_service_account.runtime.id}"
}

resource "yandex_iam_service_account_static_access_key" "runtime" {
  service_account_id = yandex_iam_service_account.runtime.id
  description        = "Ключ для публикации объектов и скачивания архива на виртуальную машину"
}

resource "yandex_lockbox_secret" "app" {
  name        = "sitewomen-secrets"
  description = "Секрет Django и ключ Object Storage. Значения задаются переменными, не файлами репозитория."
}

resource "yandex_lockbox_secret_version" "app" {
  secret_id = yandex_lockbox_secret.app.id

  entries {
    key        = "SECRET_KEY"
    text_value = var.django_secret_key
  }

  entries {
    key        = "ADMIN_PASSWORD"
    text_value = var.admin_password
  }

  entries {
    key        = "AWS_ACCESS_KEY_ID"
    text_value = yandex_iam_service_account_static_access_key.runtime.access_key
  }

  entries {
    key        = "AWS_SECRET_ACCESS_KEY"
    text_value = yandex_iam_service_account_static_access_key.runtime.secret_key
  }
}
