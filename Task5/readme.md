**Запуск minikube**

В случае работы в minikube, его необходимо запустить со следующими параметрами:
```bash
minikube start --network-plugin=cni --cni=calico
```

**Применим манифесты**

```bash
# Создание namespace
kubectl apply -f namespace.yaml

# Развертывание сервисов
kubectl apply -f deployments.yaml
kubectl apply -f services.yaml

# Применение сетевых политик
kubectl apply -f network-policies.yaml
```

**Проверим сетевой доступ**

```bash
# Проверка доступности сервисов
kubectl get pods -n propdevelopment-isolation -o wide

# Проверка связи front-end -> back-end-api, back-end-api -> front-end
kubectl exec -it deployment/front-end -n propdevelopment-isolation -c nginx -- curl back-end-api-service --head --connect-timeout 5
kubectl exec -it deployment/back-end-api -n propdevelopment-isolation -c nginx -- curl front-end-service --head --connect-timeout 5

# Проверка связи admin-front-end -> admin-back-end-api, admin-back-end-api -> admin-front-end
kubectl exec -it deployment/admin-front-end -n propdevelopment-isolation -c nginx -- curl admin-back-end-api-service --head --connect-timeout 5
kubectl exec -it deployment/admin-back-end-api -n propdevelopment-isolation -c nginx -- curl admin-front-end-service --head --connect-timeout 5

# Проверка изоляции - попытка доступа front-end -> admin-back-end-api (должна завершиться ошибкой)
kubectl exec -it deployment/front-end -n propdevelopment-isolation -c nginx -- curl admin-back-end-api-service --head --connect-timeout 5

# Проверка изоляции - попытка доступа admin-front-end -> back-end-api (должна завершиться ошибкой)
kubectl exec -it deployment/admin-front-end -n propdevelopment-isolation -c nginx -- curl back-end-api-service --head --connect-timeout 5
```