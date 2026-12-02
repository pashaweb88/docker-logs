# Container Logs

Grafana + Prometheus + Loki: Postgres, NestJS/pino-логи, HTTP RPS.

## Старт

```bash
cp .env.example .env
# задай GRAFANA_ADMIN_PASSWORD и POSTGRES_EXPORTER_PASSWORD
docker compose up -d
```

UI: http://localhost:3000

## Логи в Grafana

1. **Dashboards → Logs → NestJS Pino Logs**
2. Вверху выбери нужный сервис:
   - `compose_project` — имя docker compose-проекта
   - `compose_service` — сервис (например `api`)
   - `level` — уровень pino (`30` info, `40` warn, `50` error)
   - `search` — подстрока в логе / `reqId`
3. Панель **Errors only** — сразу ошибки (`level >= 50`)

Подключение Nest-сервиса: [docs/services_configuration](./docs/services_configuration/README.md)
