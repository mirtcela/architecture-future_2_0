terraform {
  required_providers {
    yandex = {
      source = "terraform-registry.storage.yandexcloud.net/yandex-cloud/yandex"
    }
  }
}

provider "yandex" {
  service_account_key_file = var.service_account_key_content
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = var.yc_zone
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

locals {
  subnet_id = var.subnet_id
}

resource "yandex_compute_disk" "minio_data" {
  count = 2
  name  = "minio-data-${count.index + 1}"
  type  = "network-ssd"
  zone  = var.yc_zone
  size  = 100
}

resource "yandex_compute_disk" "nessie_data" {
  count = 2
  name  = "nessie-data-${count.index + 1}"
  type  = "network-ssd"
  zone  = var.yc_zone
  size  = 50
}

resource "yandex_compute_instance" "airflow" {
  count = 3
  name  = "airflow-${count.index + 1}"
  zone  = var.yc_zone

  resources {
    cores  = 4
    memory = 8
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = 50
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = true
  }
}

resource "yandex_compute_instance" "portal" {
  count = 1
  name  = "portal"
  zone  = var.yc_zone

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = 30
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = true
  }
}

resource "yandex_compute_instance" "dremio" {
  count = 1
  name  = "dremio"
  zone  = var.yc_zone

  resources {
    cores  = 8
    memory = 16
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = 50
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = true
  }
}

resource "yandex_compute_instance" "minio" {
  count = 2
  name  = "minio-${count.index + 1}"
  zone  = var.yc_zone

  resources {
    cores  = 4
    memory = 8
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = 50
      type     = "network-ssd"
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.minio_data[count.index].id
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = true
  }
}

resource "yandex_compute_instance" "nessie" {
  count = 2
  name  = "nessie-${count.index + 1}"
  zone  = var.yc_zone

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = 30
      type     = "network-ssd"
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.nessie_data[count.index].id
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = true
  }
}