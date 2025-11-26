**Определим неймспейсы Kubernetes по группам сервисов компании:**

- Витрина продаж - propdevelopment-sales
- Группа сервисов ЖКУ - propdevelopment-hcs
- Система бухгалтерского учета - propdevelopment-finance
- Система хранения и анализа данных - propdevelopment-data
- Группа сервисов Умный дом - propdevelopment-smarthome

**Определим пользователей**

| Пользователь | Неймспейс | Роль |
| --- | --- | --- |
| ivanovve | - | cluster-admin |
| petrovsn | propdevelopment-sales | namespace-admin |
| sidorovev | propdevelopment-finance | developer |
| kolosovaie | propdevelopment-hcs | viewer |
| vetrovao | - | security |

**Применим манифесты**

```bash
cd Task4

# Создаем неймспейсы
kubectl apply -f namespaces.yaml

# Создаем пользователей
./create-users.sh

# Создаем роли
kubectl apply -f roles.yaml

# Добавляем биндинги
kubectl apply -f rolebindings.yaml
```

**Проверим права доступа**

```bash
# Проверяем cluster-admin
#yes
kubectl auth can-i create pods --as=ivanovve --namespace=propdevelopment-smarthome
#yes
kubectl auth can-i delete pods --as=ivanovve --namespace=propdevelopment-data
#yes
kubectl auth can-i get secrets --as=ivanovve --namespace=propdevelopment-finance

# Проверяем namespace-admin
#yes
kubectl auth can-i create pods --as=petrovsn --namespace=propdevelopment-sales
#no
kubectl auth can-i create pods --as=petrovsn --namespace=propdevelopment-data

# Проверяем developer
#yes
kubectl auth can-i create pods --as=sidorovev --namespace=propdevelopment-finance
#no
kubectl auth can-i get secrets --as=sidorovev --namespace=propdevelopment-finance
#no
kubectl auth can-i get pods --as=sidorovev --namespace=propdevelopment-smarthome

# Проверяем viewer
#yes
kubectl auth can-i get pods --as=kolosovaie --namespace=propdevelopment-hcs
#no
kubectl auth can-i create pods --as=kolosovaie --namespace=propdevelopment-hcs
#no
kubectl auth can-i list secrets --as=kolosovaie --namespace=propdevelopment-hcs

# Проверяем security
#yes
kubectl auth can-i get pods --as=vetrovao --namespace=propdevelopment-hcs
#yes
kubectl auth can-i get pods/log --as=vetrovao --namespace=propdevelopment-finance
#yes
kubectl auth can-i get secrets --as=vetrovao --namespace=propdevelopment-data
#no
kubectl auth can-i create pods --as=vetrovao --namespace=propdevelopment-sales
```