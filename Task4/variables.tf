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