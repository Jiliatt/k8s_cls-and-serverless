#DLYA  serverless_container !!!!
#output "container_id" {
#  value       = module.http_server.container_id
#  description = "Serverless Container ID"
#}
#
#output "api_gateway_url" {
#  value       = module.http_server.api_gateway_url
#  description = "Public API Gateway URL"
#}

output "kubeconfig" {
  value     = module.k8s.kubeconfig
  sensitive = true
}


