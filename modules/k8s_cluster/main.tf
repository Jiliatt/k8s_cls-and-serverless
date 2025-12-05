terraform {
  required_version = ">= 0.12"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~>0.149.0"
    }
  }
}





resource "yandex_vpc_network" "this" {
  name = "devops-nginx-network"
}

resource "yandex_vpc_subnet" "this" {
  name = "devops-nginx-subnet"
  zone = "ru-central1-a"
  network_id = yandex_vpc_network.this.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_kubernetes_cluster" "this" {
  name = "devops-nginx-cluster"
  folder_id = var.folder_id
  network_id = yandex_vpc_network.this.id
  master {
    version = "1.32"
    zonal {
      zone = "ru-central1-a"
      subnet_id = yandex_vpc_subnet.this.id
    }
    public_ip = true
  }
  service_account_id = yandex_iam_service_account.k8s_sa.id
  node_service_account_id = yandex_iam_service_account.k8s_sa.id
}

resource "yandex_iam_service_account" "k8s_sa" {
  name = "devops-k8s-sa"
  folder_id = var.folder_id
}

resource "yandex_resourcemanager_folder_iam_member" "k8s_sa_roles" {
  folder_id = var.folder_id
  role = "editor"
  member = "serviceAccount:${yandex_iam_service_account.k8s_sa.id}"
}

resource "yandex_kubernetes_node_group" "default" {
  cluster_id = yandex_kubernetes_cluster.this.id
  name = "nginx-nodes"
  version = "1.32"

  instance_template {
    platform_id = "standard-v3"
    resources {
      cores = 2
      memory = 4
    }
    boot_disk {
      size = 50
      type = "network-hdd"
    }
    network_interface {
      subnet_ids = [yandex_vpc_subnet.this.id]
      nat = true
    }
  }

  scale_policy {
    auto_scale {
      min = 1
      max = 3
      initial = 1
    }
  }
}
