from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, File, HTTPException, UploadFile

from app.models.response_models import UploadResponse
from app.services.storage_service import upload_dir


router = APIRouter(tags=["upload"])
ALLOWED_EXTENSIONS = {".csv", ".xlsx", ".xls", ".pdf"}
MAX_FILE_BYTES = 30 * 1024 * 1024


@router.post("/upload", response_model=UploadResponse)
async def upload_file(file: UploadFile = File(...)) -> UploadResponse:
    filename = Path(file.filename or "upload").name
    extension = Path(filename).suffix.lower()
    if extension not in ALLOWED_EXTENSIONS:
        raise HTTPException(status_code=415, detail="Upload CSV, XLSX, XLS, or PDF files only.")

    payload = await file.read()
    if not payload:
        raise HTTPException(status_code=400, detail="Uploaded file is empty.")
    if len(payload) > MAX_FILE_BYTES:
        raise HTTPException(status_code=413, detail="File is too large. Maximum size is 30 MB.")

    job_id = str(uuid4())
    (upload_dir(job_id) / filename).write_bytes(payload)
    return UploadResponse(
        job_id=job_id,
        filename=filename,
        file_type=extension.lstrip("."),
        status="uploaded",
    )
