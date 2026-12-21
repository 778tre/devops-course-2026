# Учебный сервер

Ubuntu Server 24.04.5, VirtualBox. Адрес в сети host-only — 192.168.56.101. Доступ по SSH на 2222 по ключу, учётная запись student. Для управляющего узла используется псевдоним devops и имя devops.local.

## Контроль доступа
В sshd заданы PermitRootLogin no, PasswordAuthentication no, MaxAuthTries 3. Входящие соединения по умолчанию запрещены UFW. Состояние проверяется scripts/audit.sh. Закрытые ключи и пароли в Git не хранятся.

## Веб-сервер
Конфигурация nginx/devops-site.conf перенаправляет HTTP на HTTPS. Корневой каталог /var/www/devops-site принадлежит пользователю развёртывания. Права каталогов 755 и файлов 644 позволяют Nginx читать страницы. Перед отправкой проверьте scripts/deploy.sh --dry-run. Сертификат с SAN для devops.local нужен в ~/devops.crt. Вызов без параметров синхронизирует каталог, в том числе удаляет на сервере лишние файлы.

## Контейнеры
В app создайте локальный .env с POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD и DB_HOST=db. Права файла 600. Запуск — docker compose up -d --build. Код работает от app, PostgreSQL доступен в сети backend. Данные находятся в томе db_data. Префикс /app/ снимается перед запросом к 127.0.0.1:5000.

## 10. Ansible
В каталоге ansible управляющий узел обращается к Ubuntu 24.04 по SSH. Первичная запись student берётся из inventory/bootstrap.ini. Роль base ставит зависимости, ssh настраивает ключ пользователя devops и правила сети, nginx создаёт прокси, app запускает контейнер. Затем используется inventory/prod.ini. Образ ghcr.io/778tre/devops-ci-app:739bd5ce83f9a9075bf38bbfe04cefa31e0d8aa9 слушает порт 5000, порт хоста 127.0.0.1:5001. Проверка через /health.

    cd ansible
    ansible-playbook -i inventory/bootstrap.ini site.yml
    ansible-playbook site.yml
    ansible-playbook verify.yml
