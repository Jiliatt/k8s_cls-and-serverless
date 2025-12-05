variable "token" {
  description = "Yandex Cloud API token"
  type        = string
}

variable "cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud Folder ID"
  type        = string
}

variable "image_url" {
  description = "Docker image URL in Yandex Container Registry"
  type        = string
  # Пример: cr.yandex/YOUR_FOLDER_ID/my-http-server:latest
}

