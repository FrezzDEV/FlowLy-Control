# FlowLy Control

Админ-панель FlowLy на Flutter: обзор, пользователи, серверы, события, финансы и Render Keep Alive.

> Все цифры — **демо-данные** из `lib/data.dart`. Сервер не подключён, действия не сохраняются после перезапуска.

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

- **Keep Alive** — только интерфейс с таймером, запросы не отправляются. Настоящий планировщик должен работать на внешней машине: телефон засыпает и не подходит.
- **Экран Keep Alive** открывается нажатием на карточку статуса на вкладке «Серверы».
- **Экспорт отчёта** копирует CSV в буфер обмена.
- Перед подключением настоящих данных нужна авторизация администратора на сервере.

## Снимки экранов

| Обзор | Люди | Серверы |
|---|---|---|
| ![](docs/screenshots/overview.png) | ![](docs/screenshots/users.png) | ![](docs/screenshots/servers.png) |

| События | Финансы | Keep Alive |
|---|---|---|
| ![](docs/screenshots/events.png) | ![](docs/screenshots/finance.png) | ![](docs/screenshots/keep_alive.png) |
