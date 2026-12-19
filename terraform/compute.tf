data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

resource "yandex_compute_instance" "app" {
  name               = "sitewomen-vm"
  platform_id        = "standard-v3"
  zone               = var.zone
  service_account_id = yandex_iam_service_account.runtime.id

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 100
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.app.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.vm.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
    user-data = templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
      bootstrap_b64 = base64encode(templatefile("${path.module}/templates/bootstrap.py.tftpl", {
        secret_id        = yandex_lockbox_secret.app.id
        static_url       = local.static_url
        function_url     = "https://functions.yandexcloud.net/${yandex_function.headline.id}"
        artifacts_bucket = yandex_storage_bucket.artifacts.bucket
        zip_key          = yandex_storage_object.app_zip.key
        req_key          = yandex_storage_object.requirements.key
        admin_username   = var.admin_username
        admin_email      = var.admin_email
      }))
    })
  }

  depends_on = [
    yandex_storage_object.app_zip,
    yandex_storage_object.requirements,
    yandex_storage_object.styles,
    yandex_lockbox_secret_version.app,
    yandex_resourcemanager_folder_iam_member.storage,
    yandex_resourcemanager_folder_iam_member.lockbox,
    yandex_function_iam_binding.public,
  ]
}
