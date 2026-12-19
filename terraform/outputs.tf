output "alb_ip" {
  description = "Адрес, по которому открывают сайт."
  value       = yandex_alb_load_balancer.app.listener[0].endpoint[0].address[0].external_ipv4_address[0].address
}

output "vm_public_ip" {
  description = "Публичный адрес виртуальной машины. Порт сайта 8000 с интернета закрыт, открыт SSH."
  value       = yandex_compute_instance.app.network_interface[0].nat_ip_address
}

output "static_css_url" {
  description = "Публичный адрес таблицы стилей в Object Storage."
  value       = "${local.static_url}women/css/styles.css"
}

output "function_url" {
  description = "Адрес Cloud Function, который вызывает главная страница."
  value       = "https://functions.yandexcloud.net/${yandex_function.headline.id}"
}

output "dashboard_name" {
  description = "Имя дашборда в Yandex Monitoring."
  value       = yandex_monitoring_dashboard.app.name
}
