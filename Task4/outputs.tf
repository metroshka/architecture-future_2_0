output "vm_name" {
  description = "Имя ВМ для загрузчика P6."
  value       = yandex_compute_instance.loader.name
}

output "vm_status" {
  description = "Состояние ВМ в Compute Cloud."
  value       = yandex_compute_instance.loader.status
}

output "private_ip" {
  description = "Внутренний IPv4-адрес ВМ в подсети платформы."
  value       = yandex_compute_instance.loader.network_interface[0].ip_address
}

output "public_ip" {
  description = "Динамический публичный IPv4-адрес ВМ. Скрыт в общем выводе для скриншота."
  value       = yandex_compute_instance.loader.network_interface[0].nat_ip_address
  sensitive   = true
}

output "resource_ids" {
  description = "Идентификаторы пяти ресурсов стенда для сверки с консолью Yandex Cloud."
  value = {
    network        = yandex_vpc_network.platform.id
    subnet         = yandex_vpc_subnet.platform.id
    security_group = yandex_vpc_security_group.platform.id
    boot_disk      = yandex_compute_disk.boot.id
    vm             = yandex_compute_instance.loader.id
  }
  sensitive = true
}
