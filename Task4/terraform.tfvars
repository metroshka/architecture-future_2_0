# Параметры учебного стенда. Идентификатор каталога и токен передаются через окружение.
zone = "ru-central1-a"

network = {
  name                = "platform-network"
  subnet_name         = "platform-subnet"
  subnet_cidr         = "10.11.0.0/24"
  security_group_name = "platform-sg"
}

vm = {
  name          = "data-loader-vm"
  platform_id   = "standard-v3"
  cores         = 2
  core_fraction = 20
  memory_gb     = 2
}

boot_disk = {
  name         = "data-loader-boot"
  type         = "network-hdd"
  size_gb      = 20
  image_family = "ubuntu-2404-lts"
}
