variable "cloud_id" {
  default = "b1g8fobr0kg2n9dqud0h"
}

variable "folder_id" {
  default = "b1g57pk091ogigge2am4"
}

# МЕНЯЕМ ЗОНУ НА ru-central1-d
variable "zone" {
  default = "ru-central1-d" 
}

# МЕНЯЕМ ID ПОДСЕТИ НА ТОТ, ЧТО ДЛЯ ЗОНЫ D (из твоего прошлого вывода)
variable "subnet_id" {
  default = "fl8an43thlsbi4b52bb1" 
}

variable "master_cores" { default = 2 }
variable "master_memory" { default = 4 } 
variable "worker_cores" { default = 4 }
variable "worker_memory" { default = 8 } 
