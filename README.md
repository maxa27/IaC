# Redmine в Yandex Cloud

Автоматическое разворачивание Redmine в облаке с использованием Terraform и Ansible.

## Что внутри

- 2 веб-сервера с Redmine в Docker
- Application Load Balancer для балансировки
- Managed PostgreSQL
- VPC с изолированными подсетями
- Security Groups

## Стек

- Terraform для инфраструктуры
- Ansible для настройки серверов
- Docker для контейнеризации
- Yandex Cloud

## Структура проекта

```
devops-task-3/
├── terraform/              # Terraform конфигурация
│   ├── main.tf            # Провайдер и основные настройки
│   ├── variables.tf       # Переменные
│   ├── outputs.tf         # Выходные данные
│   ├── network.tf         # VPC и подсети
│   ├── security_groups.tf # Правила безопасности
│   ├── compute.tf         # Виртуальные машины
│   ├── database.tf        # PostgreSQL кластер
│   ├── load_balancer.tf   # Application Load Balancer
│   ├── cloud-init.yaml    # Инициализация VM
│   └── terraform.tfvars.example
├── ansible/               # Ansible конфигурация
│   ├── ansible.cfg
│   ├── inventory/
│   │   └── hosts.yml.example
│   └── playbooks/
│       ├── setup_docker.yml    # Установка Docker
│       ├── deploy_redmine.yml  # Деплой Redmine
│       └── site.yml            # Главный playbook
└── README.md
```

## Что нужно установить

### Инструменты

1. **Terraform** (>= 1.0)
   ```bash
   wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
   unzip terraform_1.5.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

2. **Ansible** (>= 2.10)
   ```bash
   sudo apt update
   sudo apt install -y ansible
   ```

3. **Yandex Cloud CLI**
   ```bash
   curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
   ```

### Настройка Yandex Cloud

1. Создайте аккаунт в [Yandex Cloud](https://cloud.yandex.ru/)

2. Получите OAuth токен:
   ```bash
   yc init
   ```

3. Создайте облако и каталог (folder) через веб-интерфейс или CLI

4. Сгенерируйте SSH ключ для доступа к VM:
   ```bash
   ssh-keygen -t rsa -b 4096 -f ~/.ssh/yandex_cloud
   ```

## Развертывание

### Настройка Terraform

1. Перейдите в директорию terraform:
   ```bash
   cd terraform
   ```

2. Скопируйте и заполните файл с переменными:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. Отредактируйте `terraform.tfvars`:
   ```hcl
   yandex_token     = "your-oauth-token"
   yandex_cloud_id  = "your-cloud-id"
   yandex_folder_id = "your-folder-id"
   yandex_zone      = "ru-central1-a"
   ssh_public_key   = "ssh-rsa AAAAB3NzaC1yc2E... your-public-key"
   db_password      = "strong-password-here"
   instance_count   = 2
   ```

4. Инициализируйте Terraform:
   ```bash
   terraform init
   ```

5. Проверьте план создания инфраструктуры:
   ```bash
   terraform plan
   ```

6. Примените конфигурацию:
   ```bash
   terraform apply
   ```

7. Сохраните выходные данные:
   ```bash
   terraform output -json > ../outputs.json
   ```

### Настройка Ansible

1. Перейдите в директорию ansible:
   ```bash
   cd ../ansible
   ```

2. Создайте inventory файл на основе outputs Terraform:
   ```bash
   cp inventory/hosts.yml.example inventory/hosts.yml
   ```

3. Отредактируйте `inventory/hosts.yml`, используя IP адреса из Terraform outputs:
   ```yaml
   all:
     children:
       webservers:
         hosts:
           web-server-1:
             ansible_host: <IP_FROM_TERRAFORM>
           web-server-2:
             ansible_host: <IP_FROM_TERRAFORM>
     vars:
       ansible_user: ubuntu
       ansible_ssh_private_key_file: ~/.ssh/yandex_cloud
       db_host: <DB_HOST_FROM_TERRAFORM>
       db_name: redmine
       db_user: redmine
       db_password: <YOUR_DB_PASSWORD>
       db_port: 6432
   ```

4. Проверьте подключение к серверам:
   ```bash
   ansible webservers -m ping
   ```

### Деплой приложения

1. Запустите полный деплой (установка Docker + Redmine):
   ```bash
   ansible-playbook playbooks/site.yml
   ```

   Или выполните шаги по отдельности:

   ```bash
   # Установка Docker
   ansible-playbook playbooks/setup_docker.yml

   # Деплой Redmine
   ansible-playbook playbooks/deploy_redmine.yml
   ```

2. Подождите минут 5-10 пока все развернется

### Проверка

1. Получите IP адрес Load Balancer:
   ```bash
   cd ../terraform
   terraform output load_balancer_ip
   ```

2. Откройте в браузере:
   ```
   http://<LOAD_BALANCER_IP>
   ```

3. Откроется главная страница Redmine

4. Данные для входа по умолчанию:
   - Username: `admin`
   - Password: `admin`

## Управление инфраструктурой

### Масштабирование

Чтобы изменить количество веб-серверов, отредактируйте `terraform.tfvars`:

```hcl
instance_count = 3  # Увеличиваем до 3 серверов
```

Затем примените изменения:

```bash
cd terraform
terraform apply
```

Обновите Ansible inventory и запустите деплой на новых серверах.

### Обновление приложения

Для обновления Redmine до новой версии:

```bash
cd ansible
ansible-playbook playbooks/deploy_redmine.yml -e "redmine_version=5.0"
```

### Мониторинг

Проверка состояния контейнеров:

```bash
ansible webservers -a "docker ps"
```

Просмотр логов Redmine:

```bash
ansible webservers -a "docker logs redmine"
```

### Удаление инфраструктуры

Для удаления всех созданных ресурсов:

```bash
cd terraform
terraform destroy
```

