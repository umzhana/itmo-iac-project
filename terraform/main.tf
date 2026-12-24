terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.120.0"
    }
  }
}

provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

# Получение ID образа Ubuntu 22.04 LTS
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

# Мастер-нода
resource "yandex_compute_instance" "master" {
  name                      = "k8s-master"
  platform_id               = "standard-v2" # <-- ИСПРАВЛЕНО: современная платформа
  allow_stopping_for_update = true           # <-- ДОБАВЛЕНО: разрешение на остановку при изменениях

  resources {
    cores  = var.master_cores
    memory = var.master_memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 20
    }
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }
}

# Воркер-нода
resource "yandex_compute_instance" "worker" {
  name                      = "k8s-worker"
  platform_id               = "standard-v2" # <-- ИСПРАВЛЕНО
  allow_stopping_for_update = true           # <-- ДОБАВЛЕНО

  resources {
    cores  = var.worker_cores
    memory = var.worker_memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 20
    }
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }
}
