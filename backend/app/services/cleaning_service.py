from pathlib import Path
from typing import Any

import pandas as pd

from app.services.classification_service import classify_expense
from app.services.duplicate_service import detect_duplicates
from app.services.pdf_service import PDF_OCR_MESSAGE, extract_pdf_table
from app.services.validation_service import missing_columns, normalize_columns, remove_blank_rows
from app.utils.currency_utils import convert_to_inr, detect_currency, parse_amount
from app.utils.date_utils import parse_finance_date
from app.utils.department_utils import COST_CENTER_TO_DEPARTMENT, normalize_cost_center, standardize_department
from app.utils.text_utils import clean_text, normalize_phrase, truthy
from app.utils.vendor_utils import canonical_vendor


PERSONAL_KEYWORDS = [
    "personal",
    "home account",
    "non business",
    "vacation",
    "spouse",
    "medical consultation",
    "gym membership",
    "netflix",
    "prime annual renewal",
    "myntra",
    "grocery",
    "clothing",
    "home delivery",
    "family",
    "private",
    "salon",
    "gift",
    "personal subscription",
]

CLEANED_COLUMNS = [
    "txn_ref",
    "entry_date",
    "submission_date",
    "amount_raw_value",
    "original_currency",
    "exchange_rate_used",
    "amount_inr",
    "vendor_name",
    "raw_vendor",
    "category",
    "category_confidence",
    "category_reasoning",
    "description",
    "department_name",
    "cost_center",
    "submitted_by_name",
    "receipt_attached",
    "notes",
    "is_flagged",
    "flag_reason",
    "is_duplicate",
    "duplicate_of",
    "is_personal",
    "approval_status",
]


class MissingColumnsError(ValueError):
    def __init__(self, columns: list[str], rows_source: int):
        self.columns = columns
        self.rows_source = rows_source
        super().__init__(f"Missing required columns: {', '.join(columns)}")


def load_source_file(path: Path) -> pd.DataFrame:
    suffix = path.suffix.lower()
    if suffix == ".csv":
        return pd.read_csv(path, dtype=object, keep_default_na=False)
    if suffix in {".xlsx", ".xls"}:
        return pd.read_excel(path, dtype=object, keep_default_na=False)
    if suffix == ".pdf":
        return extract_pdf_table(path)
    raise ValueError("Unsupported file type. Upload CSV, XLSX, XLS, or PDF.")


def process_finance_file(path: Path) -> tuple[pd.DataFrame, dict[str, Any], pd.DataFrame]:
    raw = load_source_file(path)
    if raw.empty:
        raise ValueError("Uploaded file is empty.")

    rows_source = len(raw)
    source = normalize_columns(raw)
    missing = missing_columns(source.columns)
    if missing:
        if path.suffix.lower() == ".pdf":
            raise ValueError(PDF_OCR_MESSAGE)
        raise MissingColumnsError(missing, rows_source)

    source, blank_rows = remove_blank_rows(source)
    issues: list[dict[str, str]] = []
    cleaned_rows: list[dict[str, Any]] = []
    excluded_rows = blank_rows

    if blank_rows:
        issues.append(
            issue(
                txn_id="",
                field="row",
                issue_type="BLANK_ROWS_REMOVED",
                severity="INFO",
                raw_value=str(blank_rows),
                action_taken="Blank source rows excluded.",
            )
        )

    for sequence, (_, row) in enumerate(source.iterrows(), start=1):
        txn_ref = clean_text(row["txn_id"]) or f"ROW-{sequence:06d}"
        row_issues: list[dict[str, str]] = []
        entry_date = parse_finance_date(row["txn_date"])
        submission_date = parse_finance_date(row["submission_date"])
        txn_date_inferred = False
        amount_value = parse_amount(row["amount_raw"])
        currency = detect_currency(row["amount_raw"], row["currency_raw"])
        raw_vendor = clean_text(row["vendor_raw"])
        description = clean_text(row["description"])
        notes = clean_text(row["notes"])
        cost_center = normalize_cost_center(row["cost_center"])
        department, department_changed = standardize_department(row["department"], cost_center)
        vendor_name, vendor_inferred = canonical_vendor(raw_vendor, description)

        if not entry_date and submission_date:
            entry_date = submission_date
            txn_date_inferred = True
            row_issues.append(
                issue(
                    txn_ref,
                    "txn_date",
                    "TXN_DATE_INFERRED_FROM_SUBMISSION",
                    "WARNING",
                    clean_text(row["txn_date"]),
                    "Loaded with submission date because transaction date is missing or invalid.",
                )
            )
        if not entry_date:
            row_issues.append(
                issue(
                    txn_ref,
                    "txn_date",
                    "UNPARSEABLE_DATE",
                    "CRITICAL",
                    clean_text(row["txn_date"]),
                    "Excluded - transaction date cannot be parsed.",
                )
            )
        if not submission_date:
            row_issues.append(
                issue(
                    txn_ref,
                    "submission_date",
                    "UNPARSEABLE_DATE",
                    "WARNING",
                    clean_text(row["submission_date"]),
                    "Loaded with null submission date because transaction date is present.",
                )
            )
        if amount_value is None:
            row_issues.append(
                issue(
                    txn_ref,
                    "amount_raw",
                    "NON_NUMERIC_VALUE",
                    "CRITICAL",
                    clean_text(row["amount_raw"]),
                    "Excluded - amount unresolvable without source invoice.",
                )
            )
        if vendor_inferred:
            row_issues.append(
                issue(
                    txn_ref,
                    "vendor_raw",
                    "MISSING_VENDOR_INFERRED",
                    "WARNING",
                    raw_vendor,
                    f"Vendor inferred as {vendor_name} from description.",
                )
            )
        if not vendor_name:
            row_issues.append(
                issue(
                    txn_ref,
                    "vendor_raw",
                    "MISSING_VENDOR",
                    "CRITICAL",
                    raw_vendor,
                    "Excluded - vendor cannot be inferred.",
                )
            )
        if department_changed and department:
            row_issues.append(
                issue(
                    txn_ref,
                    "department",
                    "DEPARTMENT_STANDARDIZED",
                    "INFO",
                    clean_text(row["department"]),
                    f"Department standardized to {department}.",
                )
            )
        if not department:
            row_issues.append(
                issue(
                    txn_ref,
                    "department",
                    "UNRESOLVED_DEPARTMENT",
                    "CRITICAL",
                    clean_text(row["department"]),
                    "Excluded - department and cost center are unresolved.",
                )
            )
        if cost_center not in COST_CENTER_TO_DEPARTMENT:
            row_issues.append(
                issue(
                    txn_ref,
                    "cost_center",
                    "COST_CENTER_UNMAPPED",
                    "WARNING",
                    cost_center,
                    "Loaded for review with no budget mapping.",
                )
            )
        elif department and COST_CENTER_TO_DEPARTMENT[cost_center] != department:
            row_issues.append(
                issue(
                    txn_ref,
                    "cost_center",
                    "COST_CENTER_DEPARTMENT_MISMATCH",
                    "WARNING",
                    cost_center,
                    f"Loaded with standardized department {department}.",
                )
            )

        issues.extend(row_issues)
        if any(item["severity"] == "CRITICAL" for item in row_issues):
            excluded_rows += 1
            continue

        amount_inr, rate = convert_to_inr(float(amount_value), currency)
        searchable = normalize_phrase(f"{description} {notes}")
        is_personal = any(keyword in searchable for keyword in PERSONAL_KEYWORDS)
        receipt_attached = truthy(row["receipt_attached"])
        is_flagged = False
        flag_reasons: list[str] = []
        approval_status = "approved"

        if txn_date_inferred:
            is_flagged = True
            flag_reasons.append("Transaction date inferred from submission date")
            approval_status = "under_review"
        if is_personal:
            is_flagged = True
            flag_reasons.append("Personal expense indicator")
            approval_status = "rejected"
            issues.append(
                issue(
                    txn_ref,
                    "description",
                    "PERSONAL_EXPENSE_INDICATOR",
                    "WARNING",
                    f"{description} {notes}".strip(),
                    "Rejected and classified as personal expense.",
                )
            )
        if not receipt_attached and abs(amount_inr) >= 5000:
            is_flagged = True
            flag_reasons.append("Missing receipt for high-value expense")
            if approval_status == "approved":
                approval_status = "under_review"
            issues.append(
                issue(
                    txn_ref,
                    "receipt_attached",
                    "MISSING_RECEIPT",
                    "WARNING",
                    clean_text(row["receipt_attached"]),
                    "High-value row loaded for receipt review.",
                )
            )

        classification = classify_expense(vendor_name, description, notes, is_personal)
        cleaned_rows.append(
            {
                "txn_ref": txn_ref,
                "entry_date": entry_date,
                "submission_date": submission_date,
                "amount_raw_value": round(float(amount_value), 2),
                "original_currency": currency,
                "exchange_rate_used": rate,
                "amount_inr": amount_inr,
                "vendor_name": vendor_name,
                "raw_vendor": raw_vendor,
                "category": classification["category"],
                "category_confidence": classification["confidence"],
                "category_reasoning": classification["reasoning"],
                "description": description,
                "department_name": department,
                "cost_center": cost_center,
                "submitted_by_name": clean_text(row["submitted_by"]),
                "receipt_attached": receipt_attached,
                "notes": notes,
                "is_flagged": is_flagged,
                "flag_reason": "; ".join(flag_reasons),
                "is_duplicate": False,
                "duplicate_of": "",
                "is_personal": is_personal,
                "approval_status": approval_status,
            }
        )

    cleaned = pd.DataFrame(cleaned_rows, columns=CLEANED_COLUMNS)
    if not cleaned.empty:
        cleaned = detect_duplicates(cleaned, issues)

    quality_report = {
        "total_rows_in_source": rows_source,
        "rows_loaded": len(cleaned),
        "rows_excluded": excluded_rows,
        "issues": issues,
        "summary": summarize_issues(issues),
    }
    classification_output = cleaned[
        [
            "txn_ref",
            "vendor_name",
            "description",
            "category",
            "category_confidence",
            "category_reasoning",
            "is_personal",
            "is_duplicate",
        ]
    ].copy()
    return cleaned, quality_report, classification_output


def missing_columns_quality_report(error: MissingColumnsError) -> dict[str, Any]:
    issues = [
        issue(
            "",
            column,
            "MISSING_REQUIRED_COLUMN",
            "CRITICAL",
            "",
            "Processing stopped until source column is supplied.",
        )
        for column in error.columns
    ]
    return {
        "total_rows_in_source": error.rows_source,
        "rows_loaded": 0,
        "rows_excluded": error.rows_source,
        "issues": issues,
        "summary": summarize_issues(issues),
    }


def summarize_issues(issues: list[dict[str, str]]) -> dict[str, int]:
    return {
        severity: sum(1 for item in issues if item["severity"] == severity)
        for severity in ("CRITICAL", "WARNING", "INFO")
    }


def issue(
    txn_id: str,
    field: str,
    issue_type: str,
    severity: str,
    raw_value: str,
    action_taken: str,
) -> dict[str, str]:
    return {
        "txn_id": txn_id,
        "field": field,
        "issue_type": issue_type,
        "severity": severity,
        "raw_value": raw_value,
        "action_taken": action_taken,
    }
