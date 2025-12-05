output "container_id" {
  value = yandex_serverless_container.container.id
}

output "api_gateway_url" {
  value = "https://${yandex_api_gateway.gateway.domain}"
}

