terraform {
  required_version = ">= 1.2.0, < 2.0.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "0.244.0"
    }
  }
}

# Временный IAM-токен сервисного аккаунта провайдер читает из YC_TOKEN.
# Каталог sprint11 и права сервисного аккаунта настраиваются вручную.
provider "yandex" {
  folder_id = var.folder_id
}

resource "yandex_vpc_network" "platform" {
  name = var.network.name
}

resource "yandex_vpc_subnet" "platform" {
  name           = var.network.subnet_name
  zone           = var.zone
  network_id     = yandex_vpc_network.platform.id
  v4_cidr_blocks = [var.network.subnet_cidr]
}

resource "yandex_vpc_security_group" "platform" {
  name       = var.network.security_group_name
  network_id = yandex_vpc_network.platform.id

  # Входящих правил нет. Ответный трафик разрешает сама группа безопасности.
  egress {
    description    = "DNS-сервер подсети"
    protocol       = "UDP"
    port           = 53
    v4_cidr_blocks = ["${cidrhost(var.network.subnet_cidr, 2)}/32"]
  }

  egress {
    description    = "DNS по TCP для больших ответов"
    protocol       = "TCP"
    port           = 53
    v4_cidr_blocks = ["${cidrhost(var.network.subnet_cidr, 2)}/32"]
  }

  # Правила ограничивают порты, но не список сайтов.
  egress {
    description    = "HTTP для обновлений Ubuntu и доступа к метаданным ВМ"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "HTTPS для обновлений Ubuntu"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Поиск публичного образа Ubuntu в каталоге standard-images.
data "yandex_compute_image" "ubuntu" {
  family = var.boot_disk.image_family
}

resource "yandex_compute_disk" "boot" {
  name     = var.boot_disk.name
  zone     = var.zone
  type     = var.boot_disk.type
  size     = var.boot_disk.size_gb
  image_id = data.yandex_compute_image.ubuntu.id

  lifecycle {
    precondition {
      condition     = var.boot_disk.size_gb >= data.yandex_compute_image.ubuntu.min_disk_size
      error_message = "Для выбранного образа нужен диск размером не менее ${data.yandex_compute_image.ubuntu.min_disk_size} ГБ."
    }
  }
}

# Стенд предоставляет ВМ для загрузчика P6. Установка приложения выполняется отдельно.
resource "yandex_compute_instance" "loader" {
  name        = var.vm.name
  zone        = var.zone
  platform_id = var.vm.platform_id

  resources {
    cores         = var.vm.cores
    core_fraction = var.vm.core_fraction
    memory        = var.vm.memory_gb
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot.id
    # Диском управляет отдельный ресурс Terraform, в том числе при удалении стенда.
    auto_delete = false
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.platform.id
    security_group_ids = [yandex_vpc_security_group.platform.id]
    nat                = true
  }
}
