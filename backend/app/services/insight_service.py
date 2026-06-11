from typing import Any

import pandas as pd

from app.utils.department_utils import BUDGETS, COST_CENTER_TO_DEPARTMENT
from app.utils.vendor_utils import vendor_type


def generate_insights(cleaned: pd.DataFrame, quality_report: dict[str, Any]) -> dict[str, Any]:
    cleaned = cleaned.copy()
    if cleaned.empty:
        return empty_insights(quality_report)

    for column in ["is_flagged", "is_duplicate", "is_personal", "receipt_attached"]:
        cleaned[column] = cleaned[column].map(as_bool)
    amount = cleaned["amount_inr"].astype(float)
    approved = cleaned["approval_status"].eq("approved") & ~cleaned["is_duplicate"]
    flagged = cleaned["is_flagged"]
    duplicates = cleaned["is_duplicate"]
    personal = cleaned["is_personal"]
    summary_counts = quality_report["summary"]
    quality_score = max(
        0.0,
        100.0
        - min(
            100.0,
            summary_counts["CRITICAL"] * 10
            + summary_counts["WARNING"] * 3
            + summary_counts["INFO"] * 0.5,
        ),
    )

    vendor_spend = vendor_rows(cleaned)
    department_spend = grouped_spend(cleaned, "department_name", "department_name")
    category_spend = grouped_spend(cleaned, "category", "category")
    budget_rows = budget_utilisation(cleaned, approved)
    risky = cleaned[
        flagged | duplicates | personal | cleaned["approval_status"].eq("under_review")
    ].sort_values("amount_inr", ascending=False)

    top_vendor = vendor_spend[0]["vendor_name"] if vendor_spend else "No vendor"
    top_department = (
        department_spend[0]["department_name"] if department_spend else "No department"
    )
    summary = {
        "total_spend_inr": round(float(amount.sum()), 2),
        "approved_spend_inr": round(float(amount[approved].sum()), 2),
        "flagged_amount_inr": round(float(amount[flagged].sum()), 2),
        "duplicate_amount_inr": round(float(amount[duplicates].sum()), 2),
        "personal_expense_amount_inr": round(float(amount[personal].sum()), 2),
        "rows_processed": quality_report["total_rows_in_source"],
        "rows_loaded": quality_report["rows_loaded"],
        "rows_excluded": quality_report["rows_excluded"],
        "data_quality_score": round(quality_score, 1),
        "critical_issues": summary_counts["CRITICAL"],
        "warning_issues": summary_counts["WARNING"],
        "info_issues": summary_counts["INFO"],
        "duplicate_transactions": int(duplicates.sum()),
        "personal_expenses": int(personal.sum()),
        "highest_spend_vendor": top_vendor,
        "highest_spend_department": top_department,
    }
    recommendations = build_recommendations(cleaned, summary, budget_rows)
    ai_summary = (
        f"The uploaded file contains {summary['rows_processed']:,} rows. "
        f"INR {summary['total_spend_inr']:,.2f} total spend was processed, with "
        f"INR {summary['flagged_amount_inr']:,.2f} flagged for review. "
        f"{top_vendor} is the highest-spend vendor, while {top_department} is the "
        f"highest-spend department. {summary['duplicate_transactions']} duplicate "
        f"transactions and {summary['personal_expenses']} personal expenses require review."
    )
    return {
        "summary": summary,
        "spend_by_category": category_spend,
        "spend_by_department": department_spend,
        "vendor_spend": vendor_spend,
        "budget_utilisation": budget_rows,
        "top_risky_transactions": to_records(risky.head(10)),
        "ai_summary": ai_summary,
        "recommendations": recommendations,
    }


def empty_insights(quality_report: dict[str, Any]) -> dict[str, Any]:
    counts = quality_report.get("summary", {"CRITICAL": 0, "WARNING": 0, "INFO": 0})
    return {
        "summary": {
            "total_spend_inr": 0,
            "approved_spend_inr": 0,
            "flagged_amount_inr": 0,
            "duplicate_amount_inr": 0,
            "personal_expense_amount_inr": 0,
            "rows_processed": quality_report.get("total_rows_in_source", 0),
            "rows_loaded": quality_report.get("rows_loaded", 0),
            "rows_excluded": quality_report.get("rows_excluded", 0),
            "data_quality_score": 0,
            "critical_issues": counts.get("CRITICAL", 0),
            "warning_issues": counts.get("WARNING", 0),
            "info_issues": counts.get("INFO", 0),
            "duplicate_transactions": 0,
            "personal_expenses": 0,
            "highest_spend_vendor": "",
            "highest_spend_department": "",
        },
        "spend_by_category": [],
        "spend_by_department": [],
        "vendor_spend": [],
        "budget_utilisation": budget_utilisation(pd.DataFrame(), pd.Series(dtype=bool)),
        "top_risky_transactions": [],
        "ai_summary": "Upload CSV or Excel expense data to generate finance insights.",
        "recommendations": ["Upload a source file to begin the migration assessment."],
    }


def grouped_spend(frame: pd.DataFrame, source: str, label: str) -> list[dict[str, Any]]:
    grouped = frame.groupby(source, dropna=False)["amount_inr"].sum().sort_values(ascending=False)
    return [{label: str(key), "amount_inr": round(float(value), 2)} for key, value in grouped.items()]


def vendor_rows(frame: pd.DataFrame) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for vendor, group in frame.groupby("vendor_name"):
        rows.append(
            {
                "vendor_name": vendor,
                "vendor_type": vendor_type(vendor),
                "raw_aliases": sorted(
                    {value for value in group["raw_vendor"].astype(str).tolist() if value}
                ),
                "total_spend_inr": round(float(group["amount_inr"].astype(float).sum()), 2),
                "transaction_count": len(group),
                "flagged_count": int(group["is_flagged"].map(as_bool).sum()),
                "duplicate_count": int(group["is_duplicate"].map(as_bool).sum()),
                "personal_count": int(group["is_personal"].map(as_bool).sum()),
            }
        )
    return sorted(rows, key=lambda row: row["total_spend_inr"], reverse=True)


def budget_utilisation(frame: pd.DataFrame, approved_mask: pd.Series) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for cost_center, budget in BUDGETS.items():
        if frame.empty:
            approved_spend = 0.0
        else:
            approved_spend = float(
                frame.loc[approved_mask & frame["cost_center"].eq(cost_center), "amount_inr"]
                .astype(float)
                .sum()
            )
        rows.append(
            {
                "cost_center": cost_center,
                "department_name": COST_CENTER_TO_DEPARTMENT[cost_center],
                "annual_budget_inr": budget,
                "approved_spend_inr": round(approved_spend, 2),
                "remaining_budget_inr": round(budget - approved_spend, 2),
                "utilisation_pct": round((approved_spend / budget) * 100, 2),
            }
        )
    return rows


def build_recommendations(
    frame: pd.DataFrame, summary: dict[str, Any], budget_rows: list[dict[str, Any]]
) -> list[str]:
    recommendations: list[str] = []
    if summary["critical_issues"]:
        recommendations.append("Resolve critical data issues before migration.")
    if summary["duplicate_amount_inr"]:
        recommendations.append("Review duplicate transactions before loading into ERP.")
    if summary["personal_expense_amount_inr"]:
        recommendations.append("Reject or seek CFO approval for personal expenses.")
    if any(row["vendor_type"] == "Unmapped" for row in vendor_rows(frame)):
        recommendations.append("Update vendor mapping for unknown vendors.")
    if any(row["utilisation_pct"] > 80 for row in budget_rows):
        recommendations.append("Review high-utilization cost centers.")
    if (~frame["receipt_attached"].map(as_bool)).any():
        recommendations.append("Request missing receipts for high-value expenses.")
    return recommendations or ["Data is ready for finance review and target ERP mapping."]


def as_bool(value: object) -> bool:
    return value is True or str(value).lower() == "true"


def to_records(frame: pd.DataFrame) -> list[dict[str, Any]]:
    if frame.empty:
        return []
    return frame.where(pd.notna(frame), None).to_dict(orient="records")
