output "kubeconfig" {
  value = <<EOT
apiVersion: v1
clusters:
- cluster:
    server: https://${yandex_kubernetes_cluster.this.master[0].external_v4_address}:6443
    certificate-authority-data: ${yandex_kubernetes_cluster.this.master[0].cluster_ca_certificate}
  name: devops-nginx-cluster
contexts:
- context:
    cluster: devops-nginx-cluster
    user: devops-nginx-user
  name: devops-nginx-context
current-context: devops-nginx-context
kind: Config
users:
- name: devops-nginx-user
  user:
    token: ""
EOT

  sensitive = true
}

