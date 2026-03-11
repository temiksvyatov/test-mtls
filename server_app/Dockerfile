FROM python:3.11-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Сертификаты будут примонтированы в /certs
ENV CERTS_DIR=/certs

EXPOSE 8443

CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port 8443 --ssl-keyfile ${CERTS_DIR}/server-key.pem --ssl-certfile ${CERTS_DIR}/server-cert.pem --ssl-ca-certs ${CERTS_DIR}/ca-cert.pem --ssl-cert-reqs 2"]

