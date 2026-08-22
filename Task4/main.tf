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
  family = var.ubuntu_image_family
}

locals {
  subnet_id = var.subnet_id
}

resource "yandex_compute_disk" "minio_data" {
  count = var.replicas.minio
  name  = "minio-data-${count.index + 1}"
  type  = "network-ssd"
  zone  = var.yc_zone
  size  = var.disk_sizes.minio_data
}

resource "yandex_compute_disk" "nessie_data" {
  count = var.replicas.nessie
  name  = "nessie-data-${count.index + 1}"
  type  = "network-ssd"
  zone  = var.yc_zone
  size  = var.disk_sizes.nessie_data
}

resource "yandex_compute_instance" "airflow" {
  count = var.replicas.airflow
  name  = "airflow-${count.index + 1}"
  zone  = var.yc_zone

  resources {
    cores  = var.vm_specs.airflow.cores
    memory = var.vm_specs.airflow.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = var.disk_sizes.airflow_boot
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = var.enable_nat.airflow
  }
}

resource "yandex_compute_instance" "portal" {
  count = var.replicas.portal
  name  = "portal"
  zone  = var.yc_zone

 resources {
    cores  = var.vm_specs.portal.cores
    memory = var.vm_specs.portal.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = var.disk_sizes.portal_boot
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = var.enable_nat.portal
  }
}

resource "yandex_compute_instance" "dremio" {
  count = var.replicas.dremio
  name  = "dremio"
  zone  = var.yc_zone

  resources {
    cores  = var.vm_specs.dremio.cores
    memory = var.vm_specs.dremio.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = var.disk_sizes.dremio_boot
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = var.enable_nat.dremio
  }
}

resource "yandex_compute_instance" "minio" {
  count = var.replicas.minio
  name  = "minio-${count.index + 1}"
  zone  = var.yc_zone

  resources {
    cores  = var.vm_specs.minio.cores
    memory = var.vm_specs.minio.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = var.disk_sizes.minio_boot
      type     = "network-ssd"
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.minio_data[count.index].id
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = var.enable_nat.minio
  }
}

resource "yandex_compute_instance" "nessie" {
  count = var.replicas.nessie
  name  = "nessie-${count.index + 1}"
  zone  = var.yc_zone

  resources {
    cores  = var.vm_specs.nessie.cores
    memory = var.vm_specs.nessie.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      size     = var.disk_sizes.nessie_boot
      type     = "network-ssd"
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.nessie_data[count.index].id
  }

  network_interface {
    subnet_id = local.subnet_id
    nat       = var.enable_nat.nessie
  }
}