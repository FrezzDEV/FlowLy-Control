# FlowLy Control

Админ-панель FlowLy на Flutter: обзор, пользователи, серверы, события, финансы и Render Keep Alive.

Данные настоящие: из Render API и из админ-эндпоинтов сервера FlowLy. Чего получить неоткуда (донаты, суммы счетов), то не показывается.

## Подключение

Кнопка с ползунками в шапке:

1. **API-ключ Render** — Account Settings → API Keys. Ключ даёт полный доступ к аккаунту Render; приложение выполняет только GET и хранит ключ в защищённом хранилище телефона.
2. **ADMIN_TOKEN** — случайная строка от 32 символов (`openssl rand -hex 32`). Та же строка задаётся в окружении сервера. Нужна ветка `admin-stats` репозитория FlowLy-API-v2.

## APK

GitHub → **Actions** → последний запуск **Android** → артефакт `flowly-admin-apk`.

## Локальный запуск

```bash
flutter create --platforms=android --org dev.frezz --project-name flowly_admin .
curl -fsSL -o assets/fonts/Manrope.ttf 'https://raw.githubusercontent.com/google/fonts/main/ofl/manrope/Manrope%5Bwght%5D.ttf'
flutter run
```

Без файла шрифта приложение использует системный.

## Что стоит знать

- Статистика пользователей появится только на сервере с `/api/v2/admin/*`.
- Keep Alive шлёт настоящие запросы `/health`, но только пока приложение открыто.
- Сутки в статистике считаются по UTC.

## Снимки экранов

Значения на снимках тестовые.

| Обзор | Люди | Серверы |
|---|---|---|
| ![](docs/screenshots/overview.png) | ![](docs/screenshots/users.png) | ![](docs/screenshots/servers.png) |

| События | Финансы | Keep Alive |
|---|---|---|
| ![](docs/screenshots/events.png) | ![](docs/screenshots/finance.png) | ![](docs/screenshots/keep_alive.png) |
