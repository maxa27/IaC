variable "yandex_token" {
  description = "Yandex Cloud OAuth token"
  type        = string
  sensitive   = true
}

variable "yandex_cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
}

variable "yandex_folder_id" {
  description = "Yandex Cloud Folder ID"
  type        = string
}

variable "yandex_zone" {
  description = "Yandex Cloud Zone"
  type        = string
  default     = "ru-central1-a"
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "db_password" {
  description = "PostgreSQL database password"
  type        = string
  sensitive   = true
}

variable "instance_count" {
  description = "Number of web server instances"
  type        = number
  default     = 2
}

variable "vm_image_id" {
  description = "Ubuntu 22.04 LTS image ID"
  type        = string
  default     = "fd8kdq6d0p8sij7h5qe3" # Ubuntu 22.04 LTS
}
