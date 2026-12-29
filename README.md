
# IaC Project: Kubernetes Cluster in Yandex Cloud
## Дондокова Юмжана, М4106.

---

## 📋 Описание проекта

Проект демонстрирует подход **Infrastructure as Code (IaC)** для развёртывания Kubernetes-кластера в облаке Yandex Cloud. Инфраструктура полностью описана кодом и может быть воссоздана с нуля одной командой.

## 🛠 Стек технологий

| Инструмент | Назначение |
|-----------|-----------|
| **Terraform** | Управление облачной инфраструктурой (ВМ, сети, security groups) |
| **Ansible** | Конфигурация ВМ (Docker, пользователи, Kubernetes) |
| **Docker** | Контейнеризация приложения |
| **Kubernetes (kubeadm)** | Оркестрация контейнеров |
| **Git** | Версионирование инфраструктуры |
| **Yandex Cloud** | Облачный провайдер |

## 📁 Структура репозитория

```
itmo-iac-project/
├── terraform/
│   ├── main.tf          # Описание инфраструктуры (ВМ, security groups)
│   ├── variables.tf     # Переменные (CPU, RAM, зона, подсеть)
│   └── outputs.tf       # Выходные данные (IP-адреса)
├── ansible/
│   ├── inventory.ini    # Инвентарь хостов
│   ├── step2.yml        # Установка Docker и пользователей developer/admin
│   └── add_intern.yml   # Добавление пользователя intern
├── app/
│   ├── app.py           # Flask-приложение
│   └── Dockerfile       # Образ приложения
├── k8s/
│   ├── deployment.yaml  # Deployment приложения (2 реплики)
│   └── service.yaml     # NodePort Service (порт 30007)
└── README.md            # Этот файл
```

---

## ✅ Выполнение задания

### Пункт 1: Создание облачной инфраструктуры с помощью Terraform

Созданы 2 виртуальные машины в Yandex Cloud (зона `ru-central1-d`):
- **k8s-master**: 2 vCPU, 4 GB RAM, 20 GB disk
- **k8s-worker**: 4 vCPU, 8 GB RAM, 20 GB disk

Использована платформа `standard-v2` (Intel Ice Lake), образ Ubuntu 22.04 LTS.

**Команды:**
```bash
cd terraform
export YC_TOKEN=$(yc iam create-token)
terraform init
terraform apply -auto-approve
```

**Результат:**
```
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
Outputs:
master_public_ip = "51.250.39.80"
worker_public_ip = "153.51.171.42"
```
![Виртуальные машины в Yandex Cloud](doc/yc-console-vms.png)

---

### Пункт 2: Настройка ВМ с помощью Ansible

Установлены: Docker, обновлены пакеты, созданы пользователи `developer` и `admin` с правами `sudo` и доступом к Docker без `sudo`.

**Команда:**
```bash
cd ansible
ansible-playbook -i inventory.ini step2.yml
```

**Результат:**
```
PLAY RECAP *********************************************************************
k8s-master : ok=11  changed=8  unreachable=0  failed=0
k8s-worker : ok=11  changed=8  unreachable=0  failed=0
```
!(doc/play-recap.png)
> 📸 *[Скриншот: PLAY RECAP]*

---

### Пункт 3: Установка Kubernetes кластера

Кластер развёрнут с помощью `kubeadm`:
- Master-нода инициализирована с сетевым плагином **Flannel**
- Worker-нода присоединена к кластеру

**Результат:**
```
NAME                   STATUS   ROLES           AGE     VERSION
k8s-master             Ready    control-plane   2m44s   v1.30.14
k8s-worker             Ready    <none>          49s     v1.30.14
```

> 📸 *[Скриншот: kubectl get nodes]*

---

### Пункт 4: Простое приложение

Flask-приложение (`app/app.py`), возвращающее имя пода:
```python
@app.route('/')
def hello():
    return f"Hello from ITMO! Pod hostname: {socket.gethostname()}\n"
```

---

### Пункт 5: Упаковка в Docker

**Dockerfile:**
```dockerfile
FROM python:3.9-slim
WORKDIR /app
COPY app.py .
RUN pip install flask
EXPOSE 5000
CMD ["python", "app.py"]
```

**Сборка и отправка:**
```bash
docker build -t yumame/itmo-app:v1 .
docker push yumame/itmo-app:v1
```

> 📸 *[Скриншот: docker push]*

---

### Пункт 6: Deployment в Kubernetes

**deployment.yaml** — 2 реплики приложения:
```yaml
apiVersion: apps/v1
kind: Deployment
spec:
  replicas: 2
  template:
    spec:
      containers:
      - name: itmo-app
        image: yumame/itmo-app:v1
```

**service.yaml** — доступ через NodePort 30007:
```yaml
apiVersion: v1
kind: Service
spec:
  type: NodePort
  ports:
  - port: 5000
    nodePort: 30007
```

**Проверка:**
```bash
$ kubectl get pods
NAME                                   READY   STATUS    RESTARTS   AGE
itmo-app-deployment-6598b6d64f-5ns8r   1/1     Running   0          39s
itmo-app-deployment-6598b6d64f-f4zjr   1/1     Running   0          39s

$ curl http://130.193.35.247:30007
Hello from ITMO! Pod hostname: itmo-app-deployment-6598b6d64f-5ns8r
```

> 📸 *[Скриншот: kubectl get pods + curl]*

---

### Пункт 7: Сохранение в Git (версия v1.0)

```bash
git init
git add .
git commit -m "Initial commit: Terraform, Ansible, App, K8s manifests v1.0"
git tag v1.0
git push origin main
git push origin v1.0
```

> 📸 *[Скриншот: GitHub с тегом v1.0]*

---

### Пункт 8: Изменение инфраструктуры

Изменения в `terraform/variables.tf`:
- Worker: **2 vCPU / 4 GB → 4 vCPU / 8 GB**
- Добавлен новый пользователь `intern` через отдельный Ansible-плейбук

---

### Пункт 9: Код под новую инфраструктуру

**ansible/add_intern.yml** — модульный плейбук:
```yaml
- name: Add intern user to all nodes
  hosts: k8s
  become: yes
  tasks:
    - name: Create intern user
      user:
        name: intern
        groups: sudo, docker
    - name: Allow passwordless sudo
      copy:
        dest: "/etc/sudoers.d/intern"
        content: "intern ALL=(ALL) NOPASSWD:ALL"
```

---

### Пункт 10: Поднятие новой инфраструктуры

```bash
cd terraform
terraform apply -auto-approve

cd ../ansible
ansible-playbook -i inventory.ini add_intern.yml
```

**Результат:**
```
PLAY RECAP *********************************************************************
k8s-master : ok=3  changed=2  unreachable=0  failed=0
k8s-worker : ok=3  changed=2  unreachable=0  failed=0

$ id intern
uid=1003(intern) gid=1003(intern) groups=1003(intern),27(sudo),999(docker)
```

> 📸 *[Скриншот: terraform plan + id intern]*

---

### Пункт 11: Финальное версионирование (v2.0)

```bash
git add .
git commit -m "feat: increase worker resources to 4C/8G, add intern user"
git tag v2.0
git push origin main
git push origin v2.0
```

> 📸 *[Скриншот: GitHub с тегом v2.0]*

---

## 🔧 Решённые проблемы

В ходе работы были решены следующие технические задачи:

### 1. Лимиты квот Yandex Cloud
**Проблема:** `ResourceExhausted: The limit on maximum number of cores has exceeded`  
**Решение:** Смена зоны доступности с `ru-central1-a` на `ru-central1-d`, где были свободные ресурсы.

### 2. Недоступность платформы standard-v1
**Проблема:** `platform "standard-v1" is unavailable in zone "ru-central1-d"`  
**Решение:** Переход на современную платформу `standard-v2` (Intel Ice Lake).

### 3. SSH-ключи не применялись
**Проблема:** После изменения `metadata` через `update in-place` cloud-init не перечитывал ключи.  
**Решение:** Полное пересоздание инфраструктуры (`terraform destroy` + `terraform apply`) с корректным `ssh-keys` в метаданных.

### 4. Security Groups блокировали SSH
**Проблема:** `Connection timed out` на порт 22 после добавления security group.  
**Решение:** Создание security group с правилами ingress (TCP/22 из 0.0.0.0/0) и egress (ANY) **до** создания ВМ, а не добавление post-factum.

### 5. Docker permission denied
**Проблема:** `permission denied while trying to connect to the docker API`  
**Решение:** Добавление пользователя в группу docker: `sudo usermod -aG docker $USER && newgrp docker`

### 6. GitHub authentication
**Проблема:** `Password authentication is not supported for Git operations`  
**Решение:** Использование Personal Access Token вместо пароля.

---

## 🚀 Быстрый запуск с нуля

```bash
# 1. Клонировать репозиторий
git clone https://github.com/umzhana/itmo-iac-project.git
cd itmo-iac-project

# 2. Настроить Yandex Cloud
yc init
export YC_TOKEN=$(yc iam create-token)

# 3. Создать инфраструктуру
cd terraform
terraform init
terraform apply -auto-approve

# 4. Настроить Ansible (обновить IP в inventory.ini)
cd ../ansible
ansible-playbook -i inventory.ini step2.yml

# 5. Развернуть приложение
cd ../k8s
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
```

---

## 📊 Итог

Проект демонстрирует полный цикл IaC:
- ✅ Инфраструктура описана кодом (Terraform)
- ✅ Конфигурация автоматизирована (Ansible)
- ✅ Приложение контейнеризировано (Docker)
- ✅ Оркестрация через Kubernetes
- ✅ Версионирование через Git (теги v1.0, v2.0)
- ✅ Изменение инфраструктуры через код (пункты 8-11)

**Репозиторий:** https://github.com/umzhana/itmo-iac-project

---

*Выполнено в рамках учебного проекта по Infrastructure as Code, ИТМО, 2026*
EOF
```

---

## 📝 Что нужно сделать после вставки

1. **Замени скриншоты-заглушки** на реальные. Вставь их в папку `docs/` репозитория и замени строки вида `> 📸 *[Скриншот: ...]*` на:
   ```markdown
   ![terraform apply](docs/terraform-apply.png)
   ```

2. **Закоммить README:**
   ```bash
   cd ~/iac-project
   git add README.md
   git commit -m "docs: add comprehensive README with project report"
   git push origin main
   ```

3. **Создай папку для скриншотов** и добавь туда свои изображения:
   ```bash
   mkdir -p docs
   # Скопируй туда свои скриншоты
   git add docs/
   git commit -m "docs: add screenshots for report"
   git push origin main
   ```

---

## 💡 Почему README лучше отдельного отчёта

1. **Стандарт индустрии** — все IaC-проекты на GitHub имеют README
2. **Живая документация** — обновляется вместе с кодом
3. **Видно сразу** — преподаватель откроет репозиторий и сразу увидит отчёт
4. **Markdown** — красиво рендерится на GitHub, поддерживает код, таблицы, картинки

Если нужно что-то добавить или изменить в структуре — пиши, подправим! 🚀
