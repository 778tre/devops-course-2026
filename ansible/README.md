# Развёртывание приложения

Команды выполняются из каталога ansible на Linux с ansible-core. Установите коллекции через ansible-galaxy collection install -r requirements.yml. Для первого развёртывания настройте inventory/bootstrap.ini и ключ, проверьте ключ узла и запустите ansible-playbook -i inventory/bootstrap.ini site.yml. Для следующих запусков используется inventory/prod.ini. Значение app_tag закреплено за образом контрольной работы. Перед запуском убедитесь, что IP и порт SSH соответствуют вашей учебной машине.

Файл validation.yml предназначен только для одноразовой среды Ubuntu в CI. Там уже установлены Docker и Python. Проверяются роли nginx и app, повторный запуск и восстановление контейнера.
