terraform {
  required_version = ">= 0.14"
  
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~>0.149.0"
    }
  }
}

provider "yandex" {
  token     = var.token
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = "ru-central1-a"
}


# Загружаем модуль для Serverless Container
#module "http_server" {
#
#  source = "./modules/serverless_container"
#  
#  folder_id    = var.folder_id
#  container_name = "my-http-server"
#  dockerfile_path = "."  # Путь к Dockerfile (текущая папка)
#  memory       = 512
#  timeout      = "60s"
#}


module "k8s" {
  source  = "./modules/k8s_cluster"
 
  folder_id = var.folder_id

}

