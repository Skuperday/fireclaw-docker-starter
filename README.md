# Fireclaw Docker Starter

Self-hosted Firecrawl Docker Compose stack for a locally running Hermes Agent.

This repository runs only Firecrawl and its supporting services. Hermes Agent is expected to run separately on the host machine, for example from your terminal.

## Русский

### Дисклеймер

Этот compose-стек собран как локальная инфраструктурная обвязка для Firecrawl. Автор этого репозитория не является автором Firecrawl, Hermes Agent, Redis, RabbitMQ, PostgreSQL или Playwright service, а код этих проектов здесь не проходил полноценный аудит. Используйте стек как удобную локальную заготовку, проверяйте настройки перед переносом в production и не публикуйте его порты в интернет без отдельной защиты.

### Что запускается

- `fireclaw` - локальный Firecrawl API.
- `fireclaw-playwright` - браузерный сервис для динамических страниц.
- `fireclaw-redis` - Redis для очередей, состояния и rate limit.
- `fireclaw-rabbitmq` - RabbitMQ для worker-задач.
- `fireclaw-nuq-postgres` - PostgreSQL с `pg_cron` и схемой NuQ.

`fireclaw-nuq-postgres` собирается локально из `docker/nuq-postgres`, потому что официальный образ `ghcr.io/firecrawl/nuq-postgres:latest` может не иметь `linux/arm64` манифеста. На Apple Silicon это позволяет избежать случайного запуска amd64-образа через эмуляцию.

### Требования

- Docker Desktop или Docker Engine с Docker Compose v2.
- Доступ к интернету для загрузки образов.
- На Apple Silicon желательно запускать через `scripts/fireclaw-compose.sh`, чтобы автоматически выбрать `linux/arm64`.

### Установка и запуск

```sh
cp .env.example .env
./scripts/fireclaw-compose.sh up -d --build
```

Скрипт `scripts/fireclaw-compose.sh` определяет архитектуру через `uname -m`:

- Apple Silicon / ARM: `FIRECLAW_PLATFORM=linux/arm64`
- Intel / AMD64: `FIRECLAW_PLATFORM=linux/amd64`

Принудительное переопределение платформы:

```sh
FIRECLAW_PLATFORM=linux/amd64 ./scripts/fireclaw-compose.sh up -d --build
```

### Подключение Hermes Agent

Если Hermes Agent запущен на хосте в консоли, используйте:

```sh
export FIRECRAWL_API_URL=http://127.0.0.1:3002
export FIRECRAWL_API_KEY=fc-local-dev
```

Те же значения можно записать в конфигурацию или `.env` Hermes, если вы храните настройки там:

```env
FIRECRAWL_API_URL=http://127.0.0.1:3002
FIRECRAWL_API_KEY=fc-local-dev
```

### Проверка

```sh
./scripts/fireclaw-compose.sh ps
curl http://127.0.0.1:3002
```

Ожидаемый ответ API:

```json
{"message":"Firecrawl API","documentation_url":"https://docs.firecrawl.dev"}
```

Логи:

```sh
./scripts/fireclaw-compose.sh logs -f fireclaw
```

### Управление

Перезапуск после изменения `.env`:

```sh
./scripts/fireclaw-compose.sh up -d --build --force-recreate
```

Остановка контейнеров без удаления данных:

```sh
./scripts/fireclaw-compose.sh down
```

Остановка и удаление named volumes с данными Redis, RabbitMQ и PostgreSQL:

```sh
./scripts/fireclaw-compose.sh down -v
```

### Сетевые настройки

Наружу опубликован только Firecrawl API:

```text
http://127.0.0.1:3002
```

Порт привязан к `127.0.0.1`, поэтому сервис доступен только с локальной машины. Если меняете bind address или публикуете порт наружу, добавьте аутентификацию, firewall или reverse proxy.

## English

### Disclaimer

This Compose stack is a local infrastructure wrapper for Firecrawl. The maintainer of this repository is not the author of Firecrawl, Hermes Agent, Redis, RabbitMQ, PostgreSQL, or the Playwright service, and the upstream code of those projects has not been fully audited here. Treat this as a convenient local starter, review the configuration before using it in production, and do not expose the ports to the public internet without additional protection.

### What It Runs

- `fireclaw` - local Firecrawl API.
- `fireclaw-playwright` - browser service for dynamic pages.
- `fireclaw-redis` - Redis for queues, state, and rate limiting.
- `fireclaw-rabbitmq` - RabbitMQ for worker jobs.
- `fireclaw-nuq-postgres` - PostgreSQL with `pg_cron` and the NuQ schema.

`fireclaw-nuq-postgres` is built locally from `docker/nuq-postgres` because the official `ghcr.io/firecrawl/nuq-postgres:latest` image may not provide a `linux/arm64` manifest. On Apple Silicon, this avoids accidentally running an amd64 image through emulation.

### Requirements

- Docker Desktop or Docker Engine with Docker Compose v2.
- Internet access to pull base images.
- On Apple Silicon, use `scripts/fireclaw-compose.sh` so the stack selects `linux/arm64` automatically.

### Install And Run

```sh
cp .env.example .env
./scripts/fireclaw-compose.sh up -d --build
```

The `scripts/fireclaw-compose.sh` wrapper detects the host CPU with `uname -m`:

- Apple Silicon / ARM: `FIRECLAW_PLATFORM=linux/arm64`
- Intel / AMD64: `FIRECLAW_PLATFORM=linux/amd64`

Force a platform manually:

```sh
FIRECLAW_PLATFORM=linux/amd64 ./scripts/fireclaw-compose.sh up -d --build
```

### Connect Hermes Agent

If Hermes Agent is running on the host from your terminal, use:

```sh
export FIRECRAWL_API_URL=http://127.0.0.1:3002
export FIRECRAWL_API_KEY=fc-local-dev
```

You can also place the same values in your Hermes config or `.env` file:

```env
FIRECRAWL_API_URL=http://127.0.0.1:3002
FIRECRAWL_API_KEY=fc-local-dev
```

### Verify

```sh
./scripts/fireclaw-compose.sh ps
curl http://127.0.0.1:3002
```

Expected API response:

```json
{"message":"Firecrawl API","documentation_url":"https://docs.firecrawl.dev"}
```

Logs:

```sh
./scripts/fireclaw-compose.sh logs -f fireclaw
```

### Operations

Recreate after changing `.env`:

```sh
./scripts/fireclaw-compose.sh up -d --build --force-recreate
```

Stop containers without deleting data:

```sh
./scripts/fireclaw-compose.sh down
```

Stop containers and remove named volumes for Redis, RabbitMQ, and PostgreSQL:

```sh
./scripts/fireclaw-compose.sh down -v
```

### Networking

Only the Firecrawl API is published to the host:

```text
http://127.0.0.1:3002
```

The port is bound to `127.0.0.1`, so it is reachable only from the local machine. If you change the bind address or expose it externally, add authentication, a firewall, or a reverse proxy.
