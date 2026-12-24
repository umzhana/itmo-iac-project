output "master_public_ip" {
  description = "Публичный IP адрес мастер-ноды"
  value       = yandex_compute_instance.master.network_interface[0].nat_ip_address
}

output "worker_public_ip" {
  description = "Публичный IP адрес воркер-ноды"
  value       = yandex_compute_instance.worker.network_interface[0].nat_ip_address
}
