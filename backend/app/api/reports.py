from fastapi import APIRouter, HTTPException
from fastapi.responses import FileResponse

from app.services.storage_service import output_file


router = APIRouter(tags=["reports"])


def download(job_id: str, filename: str, media_type: str) -> FileResponse:
    path = output_file(job_id, filename)
    if not path.exists():
        raise HTTPException(status_code=404, detail="Process a file before downloading reports.")
    return FileResponse(path, filename=filename, media_type=media_type)


@router.get("/download/cleaned-csv/{job_id}")
def download_cleaned_csv(job_id: str) -> FileResponse:
    return download(job_id, "cleaned_expenses.csv", "text/csv")


@router.get("/download/quality-report/{job_id}")
def download_quality_report(job_id: str) -> FileResponse:
    return download(job_id, "quality_report.json", "application/json")


@router.get("/download/classification-output/{job_id}")
def download_classification(job_id: str) -> FileResponse:
    return download(job_id, "ai_classification_output.csv", "text/csv")


@router.get("/download/audit-summary/{job_id}")
def download_audit_summary(job_id: str) -> FileResponse:
    return download(job_id, "audit_summary.json", "application/json")
