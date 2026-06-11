from typing import Any

import pandas as pd

from app.services.insight_service import generate_insights
from app.services.storage_service import output_dir, write_json


def save_outputs(
    job_id: str,
    cleaned: pd.DataFrame,
    quality_report: dict[str, Any],
    classification_output: pd.DataFrame,
) -> dict[str, Any]:
    directory = output_dir(job_id)
    cleaned.to_csv(directory / "cleaned_expenses.csv", index=False)
    classification_output.to_csv(directory / "ai_classification_output.csv", index=False)
    write_json(directory / "quality_report.json", quality_report)

    insights = generate_insights(cleaned, quality_report)
    audit_summary = {
        "job_id": job_id,
        "summary": quality_report["summary"],
        "rows": {
            "source": quality_report["total_rows_in_source"],
            "loaded": quality_report["rows_loaded"],
            "excluded": quality_report["rows_excluded"],
        },
        "risk_totals": {
            "flagged_amount_inr": insights["summary"]["flagged_amount_inr"],
            "duplicate_amount_inr": insights["summary"]["duplicate_amount_inr"],
            "personal_expense_amount_inr": insights["summary"]["personal_expense_amount_inr"],
        },
    }
    write_json(directory / "audit_summary.json", audit_summary)
    write_json(directory / "insights.json", insights)
    return insights
