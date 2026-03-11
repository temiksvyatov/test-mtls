## mTLS demo between two FastAPI services in Docker

### Структура

- `server_app` — FastAPI сервис-сервер (`/ping`, `/health`), слушает HTTPS с mTLS на порту 8443.
- `client_app` — FastAPI сервис-клиент (`/call-server`, `/health`), ходит к серверу по mTLS.
- `generate_certs.sh` — скрипт генерации самоподписанных сертификатов и ключей.
- `certs/` — каталог с сгенерированными сертификатами (игровые, для демо).
- `docker-compose.yml` — запуск двух сервисов в общей сети с общими сертификатами.

### Генерация сертификатов

```bash
chmod +x ./generate_certs.sh
./generate_certs.sh
```

В итоге в `./certs` появятся:

- `ca-cert.pem`, `ca-key.pem`
- `server-cert.pem`, `server-key.pem`
- `client-cert.pem`, `client-key.pem`

### Локальный запуск и проверка mTLS

```bash
docker compose up --build
```

После старта контейнеров:

1. Проверить, что клиент поднялся:

```bash
curl http://localhost:8000/health
```

2. Вызвать сервер через клиент (между ними mTLS):

```bash
curl http://localhost:8000/call-server
```

В ответе должно быть что-то вроде:

```json
{
  "called_url": "https://server:8443/ping",
  "server_response": {
    "message": "pong from server"
  }
}
```

