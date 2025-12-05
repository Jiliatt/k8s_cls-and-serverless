terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.149.0"
    }
  }
}



# Service Account
resource "yandex_iam_service_account" "container_sa" {
  name      = "${var.container_name}-sa"
  folder_id = var.folder_id
}

# Роль для доступа к Container Registry
resource "yandex_resourcemanager_folder_iam_member" "container_roles" {
  folder_id = var.folder_id
  role      = "container-registry.images.puller"
  member    = "serviceAccount:${yandex_iam_service_account.container_sa.id}"
}

# Container Registry для образа
resource "yandex_container_registry" "registry" {
  name      = "my-registry"
  folder_id = var.folder_id
}

resource "yandex_container_repository" "repo" {
  name = "${yandex_container_registry.registry.id}/my-http-server"
}


# Локально собрать и загрузить образ
resource "null_resource" "build_and_push" {
  provisioner "local-exec" {
    command = <<EOT
      yc container registry configure-docker
      docker build -t my-http-server .
      docker tag my-http-server:latest cr.yandex/${yandex_container_repository.repo.name}:latest
      docker push cr.yandex/${yandex_container_repository.repo.name}:latest
    EOT
  }

}



# Serverless Container
resource "yandex_serverless_container" "container" {
  name               = var.container_name
  memory             = var.memory
  execution_timeout  = var.timeout
  folder_id          = var.folder_id
  service_account_id = yandex_iam_service_account.container_sa.id

  image {
    url = "cr.yandex/${yandex_container_repository.repo.name}:latest"
  

    environment = {
      value = "8080"
    }
  }

  depends_on = [null_resource.build_and_push]

}

# API Gateway
resource "yandex_api_gateway" "gateway" {
  name      = "${var.container_name}-gateway"
  folder_id = var.folder_id

  spec = yamlencode({
    openapi : "3.0.0"
    info : {
      title   = "${var.container_name} API"
      version = "1.0.0"
    }
    paths : {
      "/{proxy+}" : {
        "x-yc-apigateway-any-method" : {
          "x-yc-apigateway-backend-type" : "cloud_functions"
          "x-yc-apigateway-operation-id"  : var.container_name
          "parameters" : [
            {
              "name"     = "proxy"
              "in"       = "path"
              "required" = true
              "schema" : {
                "type" = "string"
              }
            }
          ]
          "responses" : {
            "200" : {
              "description" = "Success"
            }
          }
          "x-yc-apigateway-integration" : {
            "type"                  = "serverless_containers"
            "container_id"          = yandex_serverless_container.container.id
            "service_account_id"    = yandex_iam_service_account.container_sa.id
          }
        }
      }
    }
  })

  depends_on = [yandex_serverless_container.container]
}

