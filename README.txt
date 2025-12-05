------------------------------------------------------------------------------------------
1. Реализовать контейнер Docker, который будет слушать порт, при обращении к которому по протоколу HTTP с указанием любого URL (с соблюдением всех спецификаций HTTP) в качестве payload ответа будет возвращаться текст «Hello!» с заголовком «Content-Type: text/plain».
2. Реализовать код на Terraform (совместимый с Terraform 0.12), позволяющий запустить реализованный на предыдущем шаге контейнер с помощью наиболее оптимального (с вашей точки зрения) сервиса GCP по следующим критериям:
 - трудозатраты на обслуживание (обновление, масштабирование);
 - TCO.
3. Реализовать Helm-чарт (совместимый с Helm 3), позволяющий запустить уже реализованный на первом шаге контейнер в Kubernetes с доступом извне (наиболее предпочтительным способом с вашей точки зрения).
-------------------------------------------------------------------------------------------



-------------------------------------------------------------------------------------------
main.tf	 					Оркестратор: вызывает 2 модуля (serverless + K8s кластер)
modules/serverless_container/main.tf		Задание 2: serverless контейнер + registry + API Gateway
modules/k8s_cluster/main.tf			Задание 3: K8s кластер + VPC + node group
my-nginx-chart/					Helm-чарт: nginx Deployment + LoadBalancer Service
site/index.html					Кастомный сайт, монтируется в nginx через ConfigMap
outputs.tf					Выходы: URL API Gateway + kubeconfig
terraform.tfvars				Твои креды Yandex Cloud
-------------------------------------------------------------------------------------------


#pered vsem => terraform init && terraform apply -auto-approve


---------------------------## Serverless---------------------
terraform apply  # только module "http_server"
curl api_gateway_url
-------------------------------------------------------------


---------------------------## Kubernetes---------------------
1) terraform apply  # только module "k8s"  

#Скачивает свежий kubeconfig в ~/.kube/config, настраивает доступ kubectl/helm к кластеру.
	Нужна? ✅ ДА — без неё kubectl не знает адрес API кластера
2) yc managed-kubernetes cluster get-credentials --force

# Берёт все файлы из папки site/ (index.html и т.д.) → создаёт ConfigMap my-site → nginx его увидит как файлы в /usr/share/nginx/html.
	Нужна? ✅ ДА — без ConfigMap nginx отдаст стандартную страницу, а не твой index.html.
3) kubectl create namespace nginx && kubectl create configmap my-site --from-file=site/ -n nginx --dry-run=client -o yaml | kubectl apply -f -

#Устанавливает (свой чарт!) Helm-чарт: Deployment (2 Pod'а nginx) + Service LoadBalancer.
4) helm install nginx ./my-nginx-chart -n nginx

5) curl $(kubectl get svc nginx -n nginx -w)
--------------------------------------------------------------

=================================
Проверь под капотом (опционально):

kubectl get pods -n nginx           # 2 Pod'а nginx Running
kubectl get deployment -n nginx     # Deployment готов
================================
