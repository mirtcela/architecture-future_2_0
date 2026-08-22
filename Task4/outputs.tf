output "airflow_ips" {
  value = [for vm in yandex_compute_instance.airflow : vm.network_interface[0].nat_ip_address]
}

output "portal_ip" {
  value = yandex_compute_instance.portal[0].network_interface[0].nat_ip_address
}

output "dremio_ip" {
  value = yandex_compute_instance.dremio[0].network_interface[0].nat_ip_address
}

output "minio_ips" {
  value = [for vm in yandex_compute_instance.minio : vm.network_interface[0].nat_ip_address]
}

output "nessie_ips" {
  value = [for vm in yandex_compute_instance.nessie : vm.network_interface[0].nat_ip_address]
}