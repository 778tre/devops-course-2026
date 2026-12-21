# Учебный сервер

Ubuntu Server 24.04.5, VirtualBox. Адрес в сети host-only — 192.168.56.101. Доступ по SSH на 2222 по ключу, учётная запись student. Для управляющего узла используется псевдоним devops и имя devops.local.

## Контроль доступа
В sshd заданы PermitRootLogin no, PasswordAuthentication no, MaxAuthTries 3. Входящие соединения по умолчанию запрещены UFW. Состояние проверяется scripts/audit.sh. Закрытые ключи и пароли в Git не хранятся.

## Веб-сервер
Конфигурация nginx/devops-site.conf перенаправляет HTTP на HTTPS. Корневой каталог /var/www/devops-site принадлежит пользователю развёртывания. Права каталогов 755 и файлов 644 позволяют Nginx читать страницы. Перед отправкой проверьте scripts/deploy.sh --dry-run. Сертификат с SAN для devops.local нужен в ~/devops.crt. Вызов без параметров синхронизирует каталог, в том числе удаляет на сервере лишние файлы.

## Контейнеры
В app создайте локальный .env с POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD и DB_HOST=db. Права файла 600. Запуск — docker compose up -d --build. Код работает от app, PostgreSQL доступен в сети backend. Данные находятся в томе db_data. Префикс /app/ снимается перед запросом к 127.0.0.1:5000.
