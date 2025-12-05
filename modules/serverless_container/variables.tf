variable "folder_id" {
  type = string
}

variable "container_name" {
  type    = string
  default = "http-server"
}

variable "dockerfile_path" {
  type = string
  description = "pyt k papke s Dockerfile"
}

variable "memory" {
  type    = number
  default = 512
}

variable "timeout" {
  type    = string
  default = "60s"
}

