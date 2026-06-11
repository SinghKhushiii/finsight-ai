import pandas as pd
from fastapi import APIRouter, HTTPException

from app.models.response_models import CopilotAnswer, CopilotQuestion
from app.services.cleaning_service import load_source_file
from app.services.copilot_service import answer_finance_question
from app.services.storage_service import find_uploaded_file, output_file, read_json
from app.services.validation_service import normalize_columns


router = APIRouter(tags=["copilot"])


@router.post("/copilot/{job_id}/ask", response_model=CopilotAnswer)
def ask_copilot(job_id: str, payload: CopilotQuestion) -> CopilotAnswer:
    cleaned_path = output_file(job_id, "cleaned_expenses.csv")
    quality_path = output_file(job_id, "quality_report.json")
    insight_path = output_file(job_id, "insights.json")
    if not cleaned_path.exists() or not quality_path.exists() or not insight_path.exists():
        raise HTTPException(status_code=404, detail="Process a file before asking the copilot.")

    cleaned = pd.read_csv(cleaned_path, keep_default_na=False)
    source = None
    try:
        source = normalize_columns(load_source_file(find_uploaded_file(job_id)))
    except (FileNotFoundError, ValueError):
        # PDF/OCR and missing-upload cases still have cleaned/audit answers.
        pass
    result = answer_finance_question(
        payload.question.strip(),
        cleaned,
        read_json(quality_path),
        read_json(insight_path),
        source,
    )
    return CopilotAnswer(**result)
