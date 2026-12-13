output "ssh_connection" {
  description = "Команда для подключения к ВМ по SSH"
  value       = "ssh -i ~/.ssh/ipiris10-docker-engine yc-user@${yandex_compute_instance.vm.network_interface[0].nat_ip_address}"
}

output "web_app_url" {
  description = "URL веб-приложения"
  value       = "http://${yandex_compute_instance.vm.network_interface[0].nat_ip_address}:8080"
}
