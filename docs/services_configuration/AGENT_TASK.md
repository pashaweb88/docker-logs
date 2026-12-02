# Agent task: подключить NestJS к container-logs

## Цель

Настроить указанный NestJS-проект так, чтобы он отдавал:

1. **логи** в stdout через `nestjs-pino` (JSON в production);
2. **HTTP-метрики** Prometheus на `GET /metrics` (`http_request_duration_seconds` с лейблами `method`, `route`, `status_code`);

и зарегистрировать scrape-таргет в стеке мониторинга `container-logs`, если пользователь дал порт/stand.

## Входные данные (уточни у пользователя, если нет)

- Путь к NestJS-репозиторию / сервису
- Published port, на котором будет `/metrics` (например `3010`)
- Значение label `stand` для Grafana (например `main`, `api`, `billing`)
- Путь к стеку логов (по умолчанию этот репозиторий: `.../common/logs`)

## Эталон

Копируй паттерн из `novel1-back` (если доступен рядом):

- `src/app.module.ts` — `LoggerModule.forRootAsync` (pino; pretty только не в production)
- `src/main.ts` — `bufferLogs: true`, `app.useLogger(app.get(Logger))`
- `src/metrics/` — `MetricsModule`, `MetricsService` (`prom-client`), `HttpMetricsInterceptor`, `MetricsController` (`GET /metrics`), constants

Имена метрик и лейблов должны совпасть с дашбордом:

- metric: `http_request_duration_seconds`
- labels: `method`, `route`, `status_code`

## Шаги

1. Проверь `package.json`. Добавь зависимости при отсутствии:
   - `nestjs-pino`, `pino`, `pino-http`
   - `prom-client`
   - dev (опционально): `pino-pretty`
2. Подключи `LoggerModule` и логгер в `main.ts` (не ломай существующий bootstrap).
3. Добавь `MetricsModule` (или эквивалент) и зарегистрируй в `AppModule`.
4. Исключи из метрик как минимум `/metrics` (и статику, если есть).
5. Убедись, что в production нет `pino-pretty` transport — только JSON stdout.
6. В стеке `common/logs` обнови `prometheus/targets/api.json`: добавь объект с `targets` и `labels.stand`, не удаляя существующие стенды без запроса.
7. Кратко отчитайся: какие файлы изменены, какой URL `/metrics`, какой фрагмент добавлен в `api.json`.

## Ограничения

- Не меняй пароли/секреты в `.env` без запроса.
- Не коммить и не пушь, пока пользователь явно не попросит.
- Не добавляй Loki/Alloy-клиент в Nest — логи только через stdout контейнера.
- Не выдумывай порт: если неизвестен — спроси.

## Критерий готовности

- `GET http://<host>:<port>/metrics` отдаёт текст Prometheus с `http_request_duration_seconds`.
- После HTTP-трафика метрика растёт.
- В production-конфиге логи — JSON-строки в stdout.
- Таргет есть в `prometheus/targets/api.json` (если порт/stand были даны).
