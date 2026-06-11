import pandas as pd
from fastapi import APIRouter, HTTPException, Query

from app.models.response_models import TransactionPage
from app.services.storage_service import output_file, read_json


router = APIRouter(tags=["transactions"])


@router.get("/transactions/{job_id}", response_model=TransactionPage)
def get_transactions(
    job_id: str,
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=50, ge=1, le=500),
) -> TransactionPage:
    path = output_file(job_id, "cleaned_expenses.csv")
    if not path.exists():
        raise HTTPException(status_code=404, detail="No processed transactions found.")
    frame = pd.read_csv(path, keep_default_na=False)
    start = (page - 1) * page_size
    return TransactionPage(
        total=len(frame),
        page=page,
        page_size=page_size,
        rows=frame.iloc[start : start + page_size].to_dict(orient="records"),
    )


@router.get("/quality-report/{job_id}")
def get_quality_report(job_id: str) -> dict:
    path = output_file(job_id, "quality_report.json")
    if not path.exists():
        raise HTTPException(status_code=404, detail="No quality report found.")
    return read_json(path)
