from fastapi import APIRouter, HTTPException

from app.models.response_models import ProcessResponse
from app.services.cleaning_service import (
    MissingColumnsError,
    missing_columns_quality_report,
    process_finance_file,
)
from app.services.report_service import save_outputs
from app.services.storage_service import find_uploaded_file, output_dir, write_json


router = APIRouter(tags=["process"])


@router.post("/process/{job_id}", response_model=ProcessResponse)
def process_job(job_id: str) -> ProcessResponse:
    try:
        source = find_uploaded_file(job_id)
        cleaned, quality_report, classifications = process_finance_file(source)
        save_outputs(job_id, cleaned, quality_report, classifications)
    except FileNotFoundError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    except MissingColumnsError as exc:
        report = missing_columns_quality_report(exc)
        directory = output_dir(job_id)
        write_json(directory / "quality_report.json", report)
        raise HTTPException(
            status_code=422,
            detail={"message": str(exc), "missing_columns": exc.columns, "quality_report": report},
        ) from exc
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
    except Exception as exc:
        raise HTTPException(status_code=500, detail=f"Processing failed: {exc}") from exc

    return ProcessResponse(
        job_id=job_id,
        status="processed",
        rows_source=quality_report["total_rows_in_source"],
        rows_loaded=quality_report["rows_loaded"],
        rows_excluded=quality_report["rows_excluded"],
        quality_summary=quality_report["summary"],
    )
