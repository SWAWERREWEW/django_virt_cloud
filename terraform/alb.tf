resource "yandex_alb_target_group" "app" {
  name = "sitewomen-targets"

  target {
    subnet_id  = yandex_vpc_subnet.app.id
    ip_address = yandex_compute_instance.app.network_interface[0].ip_address
  }
}

resource "yandex_alb_backend_group" "app" {
  name = "sitewomen-backend"

  http_backend {
    name             = "django"
    port             = 8000
    target_group_ids = [yandex_alb_target_group.app.id]

    healthcheck {
      timeout             = "2s"
      interval            = "5s"
      healthy_threshold   = 2
      unhealthy_threshold = 3
      healthcheck_port    = 8000
      http_healthcheck {
        path = "/"
        host = "localhost"
      }
    }
  }
}

resource "yandex_alb_http_router" "app" {
  name = "sitewomen-router"
}

resource "yandex_alb_virtual_host" "app" {
  name           = "sitewomen-host"
  http_router_id = yandex_alb_http_router.app.id
  authority      = ["*"]

  route {
    name = "to-django"
    http_route {
      http_match {
        path {
          prefix = "/"
        }
      }
      http_route_action {
        backend_group_id = yandex_alb_backend_group.app.id
        timeout          = "60s"
      }
    }
  }
}

resource "yandex_alb_load_balancer" "app" {
  name               = "sitewomen-alb"
  network_id         = yandex_vpc_network.main.id
  security_group_ids = [yandex_vpc_security_group.alb.id]

  allocation_policy {
    location {
      zone_id   = var.zone
      subnet_id = yandex_vpc_subnet.app.id
    }
  }

  listener {
    name = "http"
    endpoint {
      address {
        external_ipv4_address {}
      }
      ports = [80]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.app.id
      }
    }
  }
}
