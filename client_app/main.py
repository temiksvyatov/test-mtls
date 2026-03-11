from fastapi import FastAPI
import httpx
import os


SERVER_URL = os.getenv("SERVER_URL", "https://server:8443")
CERTS_DIR = os.getenv("CERTS_DIR", "/certs")

CLIENT_CERT_PATH = os.path.join(CERTS_DIR, "client-cert.pem")
CLIENT_KEY_PATH = os.path.join(CERTS_DIR, "client-key.pem")
CA_CERT_PATH = os.path.join(CERTS_DIR, "ca-cert.pem")


app = FastAPI(title="mTLS Demo Client")


def get_http_client() -> httpx.Client:
    """
    HTTPX client, configured for mTLS:
    - cert=(client_cert, client_key)
    - verify=ca_cert
    """
    return httpx.Client(
        cert=(CLIENT_CERT_PATH, CLIENT_KEY_PATH),
        verify=CA_CERT_PATH,
        timeout=5.0,
    )


@app.get("/call-server")
def call_server() -> dict:
    """
    Сервис-клиент обращается к серверу по HTTPS с mTLS.
    """
    url = f"{SERVER_URL}/ping"
    with get_http_client() as client:
        resp = client.get(url)
        resp.raise_for_status()
        return {
            "called_url": url,
            "server_response": resp.json(),
        }


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}

