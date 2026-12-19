variable "cloud_id" {
  type        = string
  description = "Идентификатор облака Yandex Cloud."
}

variable "folder_id" {
  type        = string
  description = "Идентификатор каталога, в котором создаются ресурсы."
}

variable "zone" {
  type        = string
  description = "Зона доступности для подсетей, виртуальной машины и балансировщика."
  default     = "ru-central1-a"
}

variable "bucket_prefix" {
  type        = string
  description = "Глобально уникальный префикс бакетов. Строчные латинские буквы, цифры и дефис."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{2,20}$", var.bucket_prefix))
    error_message = "bucket_prefix: от 3 до 21 символа, строчные латинские буквы, цифры и дефис, без подчёркивания."
  }
}

variable "ssh_public_key" {
  type        = string
  description = "Публичная часть SSH-ключа одной строкой, начиная с ssh-ed25519 или ssh-rsa."

  validation {
    condition     = can(regex("^ssh-(ed25519|rsa) ", var.ssh_public_key))
    error_message = "Вставьте публичный ключ одной строкой, например ssh-ed25519 AAAA..."
  }
}

variable "admin_cidr" {
  type        = string
  description = "Адрес, с которого можно открыть SSH на виртуальную машину, в виде x.x.x.x/32."

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0))
    error_message = "admin_cidr должен быть CIDR, например 203.0.113.10/32."
  }
}

variable "django_secret_key" {
  type        = string
  description = "SECRET_KEY Django. Хранится в Lockbox, в репозиторий не входит."
  sensitive   = true

  validation {
    condition     = length(var.django_secret_key) >= 20
    error_message = "django_secret_key должен быть не короче 20 символов."
  }
}

variable "admin_username" {
  type        = string
  description = "Имя первого суперпользователя сайта."
  default     = "admin"

  validation {
    condition     = can(regex("^[A-Za-z0-9_]{1,30}$", var.admin_username))
    error_message = "admin_username: латинские буквы, цифры и подчёркивание, до 30 символов."
  }
}

variable "admin_email" {
  type        = string
  description = "Почта суперпользователя."
  default     = "admin@example.com"

  validation {
    condition     = length(var.admin_email) > 3 && strcontains(var.admin_email, "@") && !strcontains(var.admin_email, " ")
    error_message = "admin_email должен быть обычным адресом без пробелов."
  }
}

variable "admin_password" {
  type        = string
  description = "Пароль суперпользователя. Хранится в Lockbox."
  sensitive   = true

  validation {
    condition     = length(var.admin_password) >= 8
    error_message = "admin_password должен быть не короче 8 символов."
  }
}
