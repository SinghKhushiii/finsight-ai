from fastapi import APIRouter, HTTPException

from app.services.storage_service import output_file, read_json


router = APIRouter(tags=["insights"])


@router.get("/insights/{job_id}")
def get_insights(job_id: str) -> dict:
    path = output_file(job_id, "insights.json")
    if not path.exists():
        raise HTTPException(status_code=404, detail="Process a file before requesting insights.")
    return read_json(path)
