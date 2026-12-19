resource "yandex_monitoring_dashboard" "app" {
  name        = "sitewomen-dashboard"
  title       = "Сайт известных женщин"
  description = "Запросы, время ответа и ошибки 5xx балансировщика"

  widgets {
    chart {
      chart_id       = "requests"
      title          = "Запросы в секунду"
      display_legend = false
      queries {
        target {
          text_mode = true
          query     = "replace_nan(series_sum(\"load_balancer.requests_count_per_second\"{service=\"application-load-balancer\", load_balancer=\"${yandex_alb_load_balancer.app.name}\", code=\"total\"}), 0)"
        }
      }
    }
    position {
      x = 0
      y = 0
      w = 18
      h = 10
    }
  }

  widgets {
    chart {
      chart_id       = "latency"
      title          = "Время ответа, миллисекунды"
      display_legend = true
      queries {
        target {
          text_mode = true
          query     = "\"load_balancer.requests_latency_milliseconds\"{service=\"application-load-balancer\", load_balancer=\"${yandex_alb_load_balancer.app.name}\"}"
        }
      }
    }
    position {
      x = 18
      y = 0
      w = 18
      h = 10
    }
  }

  widgets {
    chart {
      chart_id       = "errors"
      title          = "Ответы 5xx в секунду"
      display_legend = false
      queries {
        target {
          text_mode = true
          query     = "replace_nan(series_sum(\"load_balancer.requests_count_per_second\"{service=\"application-load-balancer\", load_balancer=\"${yandex_alb_load_balancer.app.name}\", code=\"5*\"}), 0)"
        }
      }
    }
    position {
      x = 0
      y = 10
      w = 18
      h = 10
    }
  }
}
