variable "service_account_key_content" {
  type        = string
  description = "Содержимое JSON-ключа сервисного аккаунта"
  sensitive   = true
}

variable "yc_cloud_id" {
  description = "Cloud ID"
  type        = string
}

variable "yc_folder_id" {
  description = "Folder ID"
  type        = string
}

variable "yc_zone" {
  description = "Availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "subnet_id" {
  description = "Subnet ID"
  type        = string
}

variable "disk_sizes" {
  description = "Размеры дисков для каждого компонента"
  type = object({
    airflow_boot    = number
    portal_boot     = number
    dremio_boot     = number
    minio_boot      = number
    minio_data      = number
    nessie_boot     = number
    nessie_data     = number
  })
  default = {
    airflow_boot    = 50
    portal_boot     = 30
    dremio_boot     = 50
    minio_boot      = 50
    minio_data      = 100
    nessie_boot     = 30
    nessie_data     = 50
  }
}

variable "vm_specs" {
  description = "CPU и RAM для каждой группы VM"
  type = object({
    airflow = object({ cores = number, memory = number })
    portal  = object({ cores = number, memory = number })
    dremio  = object({ cores = number, memory = number })
    minio   = object({ cores = number, memory = number })
    nessie  = object({ cores = number, memory = number })
  })
  default = {
    airflow = { cores = 4, memory = 8 }
    portal  = { cores = 2, memory = 4 }
    dremio  = { cores = 8, memory = 16 }
    minio   = { cores = 4, memory = 8 }
    nessie  = { cores = 2, memory = 4 }
  }
}

variable "replicas" {
  description = "Количество реплик для каждого компонента"
  type = object({
    airflow = number
    minio   = number
    nessie  = number
    dremio  = number
    portal  = number
  })
  default = {
    airflow = 3
    minio   = 2
    nessie  = 2
    dremio  = 1
    portal  = 1
  }
}

variable "ubuntu_image_family" {
  description = "Семейство образа Ubuntu"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "enable_nat" {
  description = "Включить NAT для VM"
  type = object({
    airflow = bool
    portal  = bool
    dremio  = bool
    minio   = bool
    nessie  = bool
  })
  default = {
    airflow = true
    portal  = true
    dremio  = true
    minio   = true
    nessie  = true
  }
}