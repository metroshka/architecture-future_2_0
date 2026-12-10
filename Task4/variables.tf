variable "folder_id" {
  description = "Идентификатор каталога sprint11. Передается через TF_VAR_folder_id."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.folder_id)) > 0 && var.folder_id == trimspace(var.folder_id)
    error_message = "Укажите идентификатор каталога sprint11 без пробелов по краям."
  }
}

variable "zone" {
  description = "Общая зона доступности для подсети, диска и ВМ."
  type        = string
  nullable    = false
}

variable "network" {
  description = "Имена сетевых ресурсов и диапазон IPv4 для подсети стенда."
  type = object({
    name                = string
    subnet_name         = string
    subnet_cidr         = string
    security_group_name = string
  })
  nullable = false

  validation {
    condition = (
      can(cidrnetmask(var.network.subnet_cidr)) &&
      can(regex("/(1[6-9]|2[0-8])$", var.network.subnet_cidr))
    )
    error_message = "Укажите IPv4-подсеть с префиксом от /16 до /28."
  }
}

variable "vm" {
  description = "Имя ВМ, платформа, число vCPU, гарантированная доля каждого ядра в процентах и объем памяти в ГБ."
  type = object({
    name          = string
    platform_id   = string
    cores         = number
    core_fraction = number
    memory_gb     = number
  })
  nullable = false

  validation {
    condition = (
      var.vm.cores >= 2 && floor(var.vm.cores) == var.vm.cores &&
      var.vm.memory_gb > 0 && contains([20, 50, 100], var.vm.core_fraction)
    )
    error_message = "Для Intel Ice Lake укажите целое число vCPU от 2, положительный объем памяти и долю ядра 20, 50 или 100 процентов."
  }
}

variable "boot_disk" {
  description = "Имя, тип и размер загрузочного диска в ГБ, а также семейство публичного образа ОС."
  type = object({
    name         = string
    type         = string
    size_gb      = number
    image_family = string
  })
  nullable = false

  validation {
    condition     = var.boot_disk.size_gb > 0 && floor(var.boot_disk.size_gb) == var.boot_disk.size_gb
    error_message = "Размер диска в ГБ должен быть целым положительным числом."
  }
}
