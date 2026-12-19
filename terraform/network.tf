resource "yandex_vpc_network" "main" {
  name        = "sitewomen-net"
  description = "Сеть сайта известных женщин"
}

resource "yandex_vpc_subnet" "app" {
  name           = "sitewomen-app"
  description    = "Подсеть виртуальной машины и балансировщика"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_subnet" "reserved" {
  name           = "sitewomen-reserved"
  description    = "Резервная подсеть без виртуальных машин и без публичных адресов"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.2.0/24"]
}

resource "yandex_vpc_security_group" "alb" {
  name        = "sitewomen-alb"
  description = "Публичный вход только на порт 80 балансировщика"
  network_id  = yandex_vpc_network.main.id

  ingress {
    description    = "HTTP от пользователей из интернета"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description       = "Служебные проверки узлов балансировщика"
    protocol          = "TCP"
    port              = 30080
    predefined_target = "loadbalancer_healthchecks"
  }

  egress {
    description    = "Исходящий трафик к виртуальной машине и проверкам доступности"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "vm" {
  name        = "sitewomen-vm"
  description = "Приложение принимает HTTP только от балансировщика, SSH только с адреса администратора"
  network_id  = yandex_vpc_network.main.id

  ingress {
    description       = "Сайт от балансировщика"
    protocol          = "TCP"
    port              = 8000
    security_group_id = yandex_vpc_security_group.alb.id
  }

  ingress {
    description       = "Проверка доступности GET / от балансировщика"
    protocol          = "TCP"
    port              = 8000
    predefined_target = "loadbalancer_healthchecks"
  }

  ingress {
    description    = "SSH только с адреса администратора"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = [var.admin_cidr]
  }

  egress {
    description    = "Пакеты, Lockbox, Object Storage и PyPI"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "reserved" {
  name        = "sitewomen-reserved"
  description = "Для резервной подсети входящий доступ из интернета не открыт"
  network_id  = yandex_vpc_network.main.id

  egress {
    description    = "Исходящий трафик не используется: в подсети нет машин"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["10.10.2.0/24"]
  }
}
