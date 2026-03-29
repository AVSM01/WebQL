"""WebQL FastAPI application entrypoint.

Applies: @webql-backend, @google-style-guide

Start locally:
    uvicorn main:app --reload --port 8000

Environment variables loaded from backend/.env via python-dotenv.
"""

import os

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# Load .env before importing routers (routers import services that read env vars)
load_dotenv()

from routers.query import router as query_router  # noqa: E402

app = FastAPI(
    title="WebQL",
    description="Query the web like a database using natural language or SQL syntax.",
    version="0.1.0",
)

# ── CORS ────────────────────────────────────────────────────────────────────
allowed_origins_raw = os.getenv("ALLOWED_ORIGINS", "*")
# Support comma-separated list: "https://webql.vercel.app,http://localhost:3000"
allowed_origins = (
    ["*"]
    if allowed_origins_raw.strip() == "*"
    else [o.strip() for o in allowed_origins_raw.split(",")]
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ──────────────────────────────────────────────────────────────────
app.include_router(query_router)


# ── Health check (Railway uses this to confirm the server is alive) ──────────
@app.get("/api/health", tags=["meta"])
async def health() -> dict:
    """Return service health status.

    Returns:
        JSON with status field for Railway health checks.
    """
    return {"status": "ok", "service": "webql-backend"}


# ── Root redirect hint ────────────────────────────────────────────────────────
@app.get("/", tags=["meta"])
async def root() -> dict:
    """Root endpoint — useful during development.

    Returns:
        Welcome message with available endpoints.
    """
    return {
        "message": "WebQL backend is running.",
        "endpoints": {
            "health": "/api/health",
            "query": "POST /api/query",
            "docs": "/docs",
        },
    }
