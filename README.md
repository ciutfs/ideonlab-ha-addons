# IdeonLab Connect — дополнение Home Assistant

Персональный HTTPS-адрес Home Assistant без проброса портов на роутере.
Пользовательский TLS завершается на домашнем агенте.

[![Добавить репозиторий в Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fciutfs%2Fideonlab-ha-addons)

## Установка

1. В Home Assistant откройте **Настройки → Дополнения → Магазин дополнений**.
2. В меню **⋮ → Репозитории** добавьте:

   ```text
   https://github.com/ciutfs/ideonlab-ha-addons
   ```

3. Найдите **IdeonLab Connect** и установите дополнение.
4. В параметрах задайте `acme_email` — email для выпуска сертификата.
   По умолчанию `upstream` — `http://homeassistant:8123`.
5. Запустите дополнение и откройте его панель.
6. Получите одноразовый код в кабинете **https://ha.ideonlab.ru/account** и
   введите его в панели дополнения.
7. Если Home Assistant сообщает о недоверенном прокси, используйте точный адрес,
   показанный агентом. Подробности — [документация](ideonlab_connect/DOCS.md).

Поддерживаются **amd64** и **aarch64**. Нужна установка с Supervisor,
например Home Assistant OS.

## Независимый Git-репозиторий

Git находится непосредственно в `homeassistant/`. Здесь только дополнение:
`repository.yaml`, `ideonlab_connect/`, инструкции, сборка и workflow.
Соседние Go-проекты, фронтенд, серверные конфиги и локальные секреты находятся
вне этого репозитория. `dist/`, env-файлы, ключи и бинарники исключены `.gitignore`.

Версия **0.2.0** использует агент из файлов GitHub Release. Supervisor собирает
небольшой образ из Home Assistant base, загружает агент и проверяет SHA-256.
Go-компилятор и исходники облачного сервера для установки не нужны.

## Сборка

```sh
make build          # dist/repository/ — готовый каталог дополнений
make image-amd64
make image-aarch64
```

Для разработки рядом с `go/agent/`:

```sh
make prepare-release       # собрать агент, обновить checksums, подготовить dist/release-assets/
make local-image-amd64     # проверить образ с локальным бинарником до публикации релиза
make local-image-aarch64
```

При публикации коммитятся исходники и контрольные суммы, а два бинарника и
`SHA256SUMS` из `dist/release-assets/` загружаются в релиз `v0.2.0`.
Для новой версии сначала обновляются версия агента и `config.yaml`, затем
повторяется `make prepare-release` и выпускается новый тег.

Состояние и ключи хранятся в `/data`, не в образе. Дополнение не требует
`privileged`, Docker socket или доступа к Supervisor API.
