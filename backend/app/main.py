import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import psycopg

DATABASE_URL = os.getenv(
    "DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/aviation"
)

app = FastAPI(title="Aviation Incident Search API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health():
    with psycopg.connect(DATABASE_URL) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM incidents;")
            count = cur.fetchone()[0]
    return {"status": "ok", "incidents_count": count}
