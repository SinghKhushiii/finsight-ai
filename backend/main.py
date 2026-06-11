import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.copilot import router as copilot_router
from app.api.insights import router as insights_router
from app.api.process import router as process_router
from app.api.reports import router as reports_router
from app.api.transactions import router as transactions_router
from app.api.upload import router as upload_router


app = FastAPI(
    title="FinSight AI Backend",
    version="1.0.0",
    description="Dynamic finance data cleaning, reconciliation, and insights APIs.",
)

local_origins = [
    "http://localhost:3000",
    "http://localhost:5000",
    "http://localhost:5173",
    "http://localhost:8000",
    "http://localhost",
]
deployed_origins = [
    origin.strip()
    for origin in os.getenv("FINSIGHT_ALLOWED_ORIGINS", "").split(",")
    if origin.strip()
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=[*local_origins, *deployed_origins],
    # Flutter web chooses a dev-server port dynamically on localhost.
    allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(upload_router)
app.include_router(process_router)
app.include_router(copilot_router)
app.include_router(insights_router)
app.include_router(transactions_router)
app.include_router(reports_router)


@app.get("/health")
def health_check() -> dict[str, str]:
    return {"status": "ok", "service": "FinSight AI Backend"}
