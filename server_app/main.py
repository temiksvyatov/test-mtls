from fastapi import FastAPI

app = FastAPI(title="mTLS Demo Server")


@app.get("/ping")
async def ping() -> dict:
    return {"message": "pong from server"}


@app.get("/health")
async def health() -> dict:
    return {"status": "ok"}

