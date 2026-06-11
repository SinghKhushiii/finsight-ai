import re
from collections.abc import Iterable
from typing import Any

import pandas as pd


SUGGESTIONS = [
    "Show the top 5 vendors by spend",
    "Summarize critical audit issues",
    "Why are transactions flagged?",
    "Show missing receipts",
    "How much did Engineering spend?",
    "What did I upload and what was cleaned?",
]

SEARCH_COLUMNS = [
    "txn_ref",
    "vendor_name",
    "raw_vendor",
    "category",
    "description",
    "department_name",
    "cost_center",
    "submitted_by_name",
    "notes",
    "flag_reason",
    "category_reasoning",
    "approval_status",
]

SOURCE_SEARCH_COLUMNS = [
    "txn_id",
    "submission_date",
    "txn_date",
    "amount_raw",
    "currency_raw",
    "vendor_raw",
    "description",
    "department",
    "cost_center",
    "submitted_by",
    "receipt_attached",
    "notes",
]

ROW_COLUMNS = [
    "txn_ref",
    "entry_date",
    "vendor_name",
    "category",
    "department_name",
    "cost_center",
    "submitted_by_name",
    "amount_inr",
    "approval_status",
    "flag_reason",
]


def answer_finance_question(
    question: str,
    cleaned: pd.DataFrame,
    quality_report: dict[str, Any],
    insights: dict[str, Any],
    source: pd.DataFrame | None = None,
) -> dict[str, Any]:
    frame = prepare_transactions(cleaned)
    source_frame = prepare_source_rows(source)
    text = normalize(question)
    summary = insights.get("summary", {})
    budget_rows = insights.get("budget_utilisation", [])

    if any(word in text for word in ["help", "what can you", "how can you"]):
        return answer(
            "Ask about uploaded transactions, vendors, categories, departments, "
            "employees, cost centers, budget utilization, duplicates, personal "
            "expenses, approvals, receipts, audit issues, excluded rows, dates, "
            "or a transaction ID.",
        )

    if asks_why(text):
        explanation = why_answer(
            question,
            text,
            frame,
            quality_report,
            summary,
            budget_rows,
            source_frame,
        )
        if explanation is not None:
            return explanation

    if asks_about_source_or_cleaning(text):
        return source_context_answer(question, text, source_frame, frame, quality_report)

    txn_id = find_transaction_id(question)
    if txn_id:
        rows = frame[frame["txn_ref"].str.casefold().eq(txn_id.casefold())]
        if rows.empty:
            return answer(f"I could not find transaction {txn_id} in this processed job.")
        return rows_answer(rows, f"Transaction {txn_id}", limit=1, include_reason=True)

    if has_any(text, ["excluded", "excluded row", "not loaded", "dropped"]):
        critical = issues_with_severity(quality_report, "CRITICAL")
        fields = list_preview(item.get("field", "") for item in critical)
        return answer(
            f"{quality_report.get('rows_excluded', 0)} source rows were excluded. "
            f"The audit report has {len(critical)} critical issues blocking load"
            f"{f' across {fields}' if fields else ''}. "
            f"Review the Audit Center for raw values and actions."
        )

    if has_any(text, ["audit", "quality", "critical issue", "warning"]) or (
        "risk" in text and not has_any(text, ["duplicate", "personal", "flagged"])
    ):
        return audit_answer(text, quality_report, summary)

    if has_any(text, ["budget", "utilization", "utilisation", "remaining budget"]):
        return budget_answer(text, budget_rows)

    if "missing receipt" in text or ("receipt" in text and "missing" in text):
        return rows_answer(
            frame[~frame["receipt_attached"]],
            "Transactions with missing receipts",
            include_reason=True,
        )

    if has_any(text, ["duplicate", "duplicated"]):
        rows = frame[frame["is_duplicate"] | frame["flag_reason"].str.contains("near duplicate")]
        return rows_answer(rows, "Duplicate-risk transactions", include_reason=True)

    if has_any(text, ["personal", "private expense", "non business"]):
        return rows_answer(
            frame[frame["is_personal"]],
            "Personal-expense indicators",
            include_reason=True,
        )

    status_rows = status_filter(text, frame)
    if status_rows is not None:
        label, rows = status_rows
        return rows_answer(rows, label, include_reason=True)

    if has_any(text, ["vendor", "supplier", "merchant"]):
        return grouped_answer(
            text,
            frame,
            group_column="vendor_name",
            label="vendor",
            top_key="vendor",
        )

    if has_any(text, ["department", "team", "function"]):
        return grouped_answer(
            text,
            frame,
            group_column="department_name",
            label="department",
            top_key="department",
        )

    if has_any(text, ["category", "expense type", "classification"]):
        return grouped_answer(
            text,
            frame,
            group_column="category",
            label="category",
            top_key="category",
        )

    if has_any(text, ["employee", "submitter", "submitted by", "who submitted"]):
        return grouped_answer(
            text,
            frame,
            group_column="submitted_by_name",
            label="submitter",
            top_key="submitter",
        )

    metric = summary_metric_answer(text, summary)
    if metric:
        return answer(metric)

    scoped_rows = filter_named_dimensions(text, frame)
    if scoped_rows is not None:
        label, rows = scoped_rows
        return rows_answer(rows, label, include_reason=True)

    matches = keyword_matches(question, frame)
    source_matches = source_keyword_matches(question, source_frame)
    if not matches.empty or not source_matches.empty:
        return combined_match_answer(question, matches, source_matches, quality_report)

    return answer(
        f"I searched this job's {len(source_frame):,} uploaded rows and "
        f"{len(frame):,} cleaned transactions and did not "
        f"find a direct match for '{question.strip()}'. The current processed "
        f"spend is {money(total_amount(frame))} across {frame['vendor_name'].nunique()} "
        f"vendors and {frame['department_name'].nunique()} departments. Ask with "
        f"a vendor, department, category, employee, transaction ID, receipt, "
        f"approval, duplicate, personal expense, budget, or audit term."
    )


def prepare_transactions(frame: pd.DataFrame) -> pd.DataFrame:
    frame = frame.copy().fillna("")
    for column in SEARCH_COLUMNS:
        if column not in frame:
            frame[column] = ""
        frame[column] = frame[column].astype(str)
    if "amount_inr" not in frame:
        frame["amount_inr"] = 0.0
    frame["amount_inr"] = pd.to_numeric(frame["amount_inr"], errors="coerce").fillna(0.0)
    for column in ["is_flagged", "is_duplicate", "is_personal", "receipt_attached"]:
        frame[column] = frame.get(column, False).map(as_bool)
    return frame


def prepare_source_rows(frame: pd.DataFrame | None) -> pd.DataFrame:
    if frame is None or frame.empty:
        return pd.DataFrame(columns=SOURCE_SEARCH_COLUMNS)
    source = frame.copy().fillna("")
    for column in source.columns:
        source[column] = source[column].astype(str)
    for column in SOURCE_SEARCH_COLUMNS:
        if column not in source:
            source[column] = ""
    source["_source_row_number"] = range(1, len(source) + 1)
    return source


def why_answer(
    question: str,
    text: str,
    frame: pd.DataFrame,
    quality_report: dict[str, Any],
    summary: dict[str, Any],
    budget_rows: list[dict[str, Any]],
    source: pd.DataFrame,
) -> dict[str, Any] | None:
    txn_id = find_transaction_id(question)
    if txn_id:
        rows = frame[frame["txn_ref"].str.casefold().eq(txn_id.casefold())]
        issues = txn_issues(quality_report, txn_id)
        if not rows.empty:
            return transaction_why_answer(rows.iloc[0], issues, source_row_for_txn(source, txn_id))
        if issues:
            blocking = [issue for issue in issues if issue.get("severity") == "CRITICAL"]
            return audit_why_answer(blocking or issues, f"Transaction {txn_id}")
        return answer(f"I could not find transaction {txn_id} or its audit issues in this processed job.")

    if has_any(text, ["excluded", "not loaded", "dropped"]):
        critical = issues_with_severity(quality_report, "CRITICAL")
        if critical:
            return audit_why_answer(critical, "Rows were excluded")
        return answer("No critical audit issues explain excluded rows in this processed job.")

    if has_any(text, ["quality score", "data quality"]):
        return answer(
            f"Data quality score is {summary.get('data_quality_score', 0)} because "
            f"the processed audit has {summary.get('critical_issues', 0)} critical "
            f"issues, {summary.get('warning_issues', 0)} warnings, and "
            f"{summary.get('info_issues', 0)} info corrections. Critical issues "
            f"reduce the migration score most because they block row loading."
        )

    if has_any(text, ["budget", "utilization", "utilisation", "remaining budget"]):
        return budget_why_answer(text, budget_rows)

    if has_any(text, ["duplicate", "duplicated"]):
        rows = frame[frame["is_duplicate"] | frame["flag_reason"].str.contains("near duplicate")]
        return status_why_answer(
            rows,
            "Duplicate-risk rows",
            "They are marked from the processed duplicate checks; exact matches use date, "
            "amount, vendor, submitter, and normalized description, while near matches "
            "keep the same core transaction signals with similar text.",
        )

    if has_any(text, ["personal", "private expense", "non business"]):
        rows = frame[frame["is_personal"]]
        return status_why_answer(
            rows,
            "Personal-expense rows",
            "They are flagged when processed descriptions or notes contain personal "
            "expense indicators, then the category and approval status are set for review.",
        )

    status_rows = status_filter(text, frame)
    if status_rows is not None:
        label, rows = status_rows
        return status_why_answer(
            rows,
            label,
            "The decision comes from each row's processed flags, receipt checks, "
            "personal-expense checks, and duplicate checks.",
        )

    if has_any(text, ["category", "classified", "classification", "expense type"]):
        scoped_rows = explanation_rows(question, text, frame)
        if not scoped_rows.empty:
            return classification_why_answer(scoped_rows)

    if has_any(text, ["audit", "issue", "warning", "critical", "receipt", "vendor", "department"]):
        selected = issue_term_filter(text, quality_report.get("issues", []))
        if selected:
            return audit_why_answer(selected, "Audit explanation")

    rows = explanation_rows(question, text, frame)
    if not rows.empty:
        top = rows.sort_values("amount_inr", ascending=False).iloc[0]
        return transaction_why_answer(
            top,
            [],
            source_row_for_txn(source, str(top.get("txn_ref", ""))),
        )
    return None


def transaction_why_answer(
    row: pd.Series,
    issues: list[dict[str, Any]],
    source_row: pd.Series | None = None,
) -> dict[str, Any]:
    txn_ref = str(row.get("txn_ref", "This row")).strip() or "This row"
    reasons: list[str] = []
    category_reasoning = str(row.get("category_reasoning", "")).strip()
    if category_reasoning:
        reasons.append(
            f"category {row.get('category', 'Miscellaneous')}: {trim_sentence(category_reasoning)}"
        )
    flag_reason = str(row.get("flag_reason", "")).strip()
    if flag_reason:
        reasons.append(f"flag: {flag_reason}")
    if bool(row.get("is_duplicate", False)) and not flag_reason:
        reasons.append("duplicate check marked it as a duplicate-risk row")
    if bool(row.get("is_personal", False)):
        reasons.append("personal-expense indicators were detected in the row text")
    if not bool(row.get("receipt_attached", True)):
        reasons.append("receipt is missing")
    for issue in issues[:4]:
        reason = issue_action_line(issue)
        if reason:
            reasons.append(reason)
    if not reasons:
        reasons.append("no audit or risk rule added a special reason beyond the cleaned source values")
    status = str(row.get("approval_status", "")).replace("_", " ").strip() or "processed"
    message = (
        f"{txn_ref} is {status} because {sentence_join(reasons)}. "
        f"It is {money(row.get('amount_inr', 0))} for {row.get('vendor_name', 'an unknown vendor')} "
        f"in {row.get('department_name', 'an unknown department')}."
    )
    if source_row is not None:
        message += " " + raw_clean_line(source_row, row)
    return answer(message, pd.DataFrame([row]))


def classification_why_answer(rows: pd.DataFrame) -> dict[str, Any]:
    ordered = rows.sort_values("amount_inr", ascending=False)
    row = ordered.iloc[0]
    reasoning = str(row.get("category_reasoning", "")).strip()
    if not reasoning:
        reasoning = "the processed classifier did not store a stronger deterministic rule match"
    return answer(
        f"{row.get('txn_ref', 'The top match')} was classified as "
        f"{row.get('category', 'Miscellaneous')} because {trim_sentence(reasoning)}. "
        f"{len(rows):,} matching rows are available for the same explanation search.",
        ordered,
    )


def status_why_answer(rows: pd.DataFrame, label: str, rule_context: str) -> dict[str, Any]:
    if rows.empty:
        return answer(f"No {label.lower()} were found to explain in this processed job.")
    ordered = rows.sort_values("amount_inr", ascending=False)
    reasons = list_preview(
        str(value) for value in ordered["flag_reason"].astype(str) if str(value).strip()
    )
    reason_text = f" Stored row reasons include {reasons}." if reasons else ""
    return answer(
        f"{label}: {len(rows):,} rows total {money(total_amount(rows))}. "
        f"{rule_context}{reason_text} {row_summaries(ordered.head(4), include_reason=True)}",
        ordered,
    )


def audit_why_answer(issues: list[dict[str, Any]], label: str) -> dict[str, Any]:
    preview = "; ".join(issue_action_line(issue) for issue in issues[:6] if issue_action_line(issue))
    return answer(
        f"{label}: {len(issues):,} audit issues explain this result. {preview}."
    )


def budget_why_answer(text: str, budget_rows: list[dict[str, Any]]) -> dict[str, Any]:
    if not budget_rows:
        return answer("No mapped budget rows are available to explain in this processed job.")
    rows = sorted(
        budget_rows,
        key=lambda item: float(item.get("utilisation_pct", 0) or 0),
        reverse=True,
    )
    scoped = next(
        (
            item
            for item in rows
            if normalize(str(item.get("cost_center", ""))) in text
            or normalize(str(item.get("department_name", ""))) in text
        ),
        rows[0] if has_any(text, ["highest", "most", "top"]) else None,
    )
    if scoped:
        return answer(
            f"{scoped.get('cost_center')} has {float(scoped.get('utilisation_pct', 0) or 0):.1f}% "
            f"budget utilization because approved non-duplicate spend is "
            f"{money(scoped.get('approved_spend_inr', 0))} against its annual budget "
            f"of {money(scoped.get('annual_budget_inr', 0))}. "
            f"Remaining budget is {money(scoped.get('remaining_budget_inr', 0))}."
        )
    return answer(
        "Budget utilization is calculated from approved non-duplicate spend divided "
        "by the mapped annual budget for each cost center. " + "; ".join(budget_line(row) for row in rows) + "."
    )


def source_context_answer(
    question: str,
    text: str,
    source: pd.DataFrame,
    cleaned: pd.DataFrame,
    report: dict[str, Any],
) -> dict[str, Any]:
    txn_id = find_transaction_id(question)
    if txn_id:
        raw_row = source_row_for_txn(source, txn_id)
        cleaned_rows = cleaned[cleaned["txn_ref"].str.casefold().eq(txn_id.casefold())]
        issues = txn_issues(report, txn_id)
        if raw_row is not None and not cleaned_rows.empty:
            row = cleaned_rows.iloc[0]
            audit = "; ".join(issue_action_line(issue) for issue in issues[:4] if issue_action_line(issue))
            suffix = f" Audit trail: {audit}." if audit else ""
            return answer(
                f"For {txn_id}: {raw_clean_line(raw_row, row)}{suffix}",
                pd.DataFrame([row]),
            )
        if raw_row is not None:
            audit = audit_why_answer(issues, f"{txn_id} stayed outside cleaned rows")
            if issues:
                return audit
            return answer(f"{txn_id} exists in the uploaded source but has no cleaned row.")
        if not cleaned_rows.empty:
            return answer(
                f"{txn_id} exists in cleaned data, but I could not reopen its original source row. "
                f"{row_summaries(cleaned_rows, include_reason=True)}",
                cleaned_rows,
            )

    if not question_terms(question):
        return source_profile_answer(source, cleaned, report)

    cleaned_matches = keyword_matches(question, cleaned)
    source_matches = source_keyword_matches(question, source)
    if not cleaned_matches.empty or not source_matches.empty:
        return combined_match_answer(question, cleaned_matches, source_matches, report)

    return source_profile_answer(source, cleaned, report, question)


def combined_match_answer(
    question: str,
    cleaned_matches: pd.DataFrame,
    source_matches: pd.DataFrame,
    report: dict[str, Any],
) -> dict[str, Any]:
    cleaned_count = len(cleaned_matches)
    source_count = len(source_matches)
    if cleaned_count:
        ordered = cleaned_matches.sort_values("amount_inr", ascending=False)
        raw_note = (
            f"The original upload also has {source_count:,} raw rows matching the same terms. "
            if source_count
            else "No original raw row matched the same terms exactly. "
        )
        return answer(
            f"For '{question.strip()}', I found {cleaned_count:,} cleaned rows totaling "
            f"{money(total_amount(ordered))}. {raw_note}"
            f"{row_summaries(ordered.head(6), include_reason=True)}",
            ordered,
        )
    preview = source_preview(source_matches.head(6))
    issue_refs = {str(value).casefold() for value in source_matches.get("txn_id", []) if str(value)}
    related_issues = [
        issue
        for issue in report.get("issues", [])
        if str(issue.get("txn_id", "")).casefold() in issue_refs
    ]
    issue_note = ""
    if related_issues:
        issue_note = " Related audit actions: " + "; ".join(
            issue_action_line(issue) for issue in related_issues[:4] if issue_action_line(issue)
        ) + "."
    return answer(
        f"For '{question.strip()}', I found {source_count:,} rows in the original upload "
        f"but no cleaned row matching those terms. Original matches: {preview}.{issue_note}"
    )


def source_profile_answer(
    source: pd.DataFrame,
    cleaned: pd.DataFrame,
    report: dict[str, Any],
    question: str = "",
) -> dict[str, Any]:
    if source.empty:
        suffix = f" for '{question.strip()}'" if question.strip() else ""
        return answer(
            f"I can read {len(cleaned):,} cleaned transactions for this job, but the original "
            f"uploaded rows are unavailable{suffix}."
        )
    columns = ", ".join(str(column) for column in source.columns if not str(column).startswith("_"))
    return answer(
        f"I read the whole uploaded source and cleaned output for this job. The upload has "
        f"{len(source):,} rows and columns {columns}. Cleaning produced {len(cleaned):,} "
        f"loaded transactions and excluded {report.get('rows_excluded', 0)} rows. "
        f"Ask for a transaction ID or mention a vendor, employee, description phrase, "
        f"department, cost center, raw value, or cleaned field to inspect it."
    )


def answer(message: str, rows: pd.DataFrame | None = None) -> dict[str, Any]:
    rows = pd.DataFrame() if rows is None else rows
    return {
        "answer": message,
        "matched_rows": len(rows),
        "rows": row_records(rows.head(8)),
        "suggestions": SUGGESTIONS,
    }


def rows_answer(
    rows: pd.DataFrame,
    label: str,
    limit: int = 6,
    include_reason: bool = False,
) -> dict[str, Any]:
    if rows.empty:
        return answer(f"No {label.lower()} were found in this processed job.")
    ordered = rows.sort_values("amount_inr", ascending=False)
    refs = row_summaries(ordered.head(limit), include_reason=include_reason)
    return answer(
        f"{label}: {len(rows):,} rows total {money(total_amount(rows))}. "
        f"{refs}",
        ordered,
    )


def grouped_answer(
    text: str,
    frame: pd.DataFrame,
    group_column: str,
    label: str,
    top_key: str,
) -> dict[str, Any]:
    scoped = filter_named_value(text, frame, group_column)
    if scoped is not None:
        name, rows = scoped
        return rows_answer(rows, f"{label.title()} {name}", include_reason=True)
    grouped = spend_groups(frame, group_column)
    if grouped.empty:
        return answer(f"No {label} spend is available in this processed job.")
    wants_top = has_any(text, ["highest", "most", "top", "largest", "ranking"])
    limit = top_limit(text)
    preview = group_preview(grouped.head(limit))
    if wants_top and limit == 1:
        top = grouped.iloc[0]
        return answer(
            f"{top[group_column]} has the highest {label} spend at "
            f"{money(top['amount_inr'])} across {int(top['transactions'])} transactions."
        )
    return answer(f"Top {label} spend in this upload: {preview}.")


def status_filter(text: str, frame: pd.DataFrame) -> tuple[str, pd.DataFrame] | None:
    if has_any(text, ["flagged", "needs review", "risky transaction"]):
        return "Flagged transactions", frame[frame["is_flagged"]]
    if has_any(text, ["under review", "pending approval", "review transactions"]):
        return "Under-review transactions", frame[frame["approval_status"].eq("under_review")]
    if has_any(text, ["rejected", "reject transactions"]):
        return "Rejected transactions", frame[frame["approval_status"].eq("rejected")]
    if has_any(text, ["approved transaction", "approved spend", "approved rows"]):
        return "Approved transactions", frame[frame["approval_status"].eq("approved")]
    if has_any(text, ["refund", "negative"]):
        return "Refund or negative transactions", frame[frame["amount_inr"] < 0]
    return None


def summary_metric_answer(text: str, summary: dict[str, Any]) -> str | None:
    rows = int(summary.get("rows_loaded", 0) or 0)
    processed = int(summary.get("rows_processed", 0) or 0)
    if has_any(text, ["total spend", "total amount", "how much spent", "overall spend"]):
        return f"Processed spend is {money(summary.get('total_spend_inr', 0))} across {rows:,} loaded rows."
    if "approved spend" in text:
        return f"Approved spend is {money(summary.get('approved_spend_inr', 0))}."
    if "flagged amount" in text:
        return f"Flagged amount is {money(summary.get('flagged_amount_inr', 0))}."
    if has_any(text, ["quality score", "data quality"]):
        return (
            f"Data quality score is {summary.get('data_quality_score', 0)}. "
            f"That reflects {summary.get('critical_issues', 0)} critical issues, "
            f"{summary.get('warning_issues', 0)} warnings, and "
            f"{summary.get('info_issues', 0)} info corrections."
        )
    if has_any(text, ["how many rows", "row count", "rows processed", "loaded rows"]):
        return f"{processed:,} source rows were processed and {rows:,} rows were loaded."
    return None


def audit_answer(text: str, report: dict[str, Any], summary: dict[str, Any]) -> dict[str, Any]:
    issues = report.get("issues", [])
    severity = None
    if "critical" in text:
        severity = "CRITICAL"
    elif "warning" in text:
        severity = "WARNING"
    elif "info" in text:
        severity = "INFO"
    selected = [item for item in issues if not severity or item.get("severity") == severity]
    selected = issue_term_filter(text, selected)
    counts = report.get("summary", {})
    if not selected:
        return answer("No audit issues matched that question in this processed job.")
    preview = "; ".join(
        f"{item.get('txn_id') or 'source'}: {item.get('issue_type')} on {item.get('field')}"
        for item in selected[:6]
    )
    label = severity.lower() if severity else "audit"
    return answer(
        f"{len(selected):,} {label} issues matched. Overall audit counts are "
        f"{counts.get('CRITICAL', 0)} critical, {counts.get('WARNING', 0)} warnings, "
        f"and {counts.get('INFO', 0)} info corrections. "
        f"Rows excluded: {summary.get('rows_excluded', report.get('rows_excluded', 0))}. "
        f"Examples: {preview}."
    )


def budget_answer(text: str, budget_rows: list[dict[str, Any]]) -> dict[str, Any]:
    if not budget_rows:
        return answer("No mapped budget rows are available for this processed job.")
    rows = sorted(budget_rows, key=lambda item: float(item.get("utilisation_pct", 0) or 0), reverse=True)
    scoped = next(
        (
            item
            for item in rows
            if normalize(str(item.get("cost_center", ""))) in text
            or normalize(str(item.get("department_name", ""))) in text
        ),
        None,
    )
    if scoped:
        return answer(budget_line(scoped))
    if has_any(text, ["highest", "most", "top"]):
        return answer(f"Highest budget utilization: {budget_line(rows[0])}")
    return answer("Budget utilization by mapped cost center: " + "; ".join(budget_line(row) for row in rows) + ".")


def filter_named_dimensions(text: str, frame: pd.DataFrame) -> tuple[str, pd.DataFrame] | None:
    for column, label in [
        ("vendor_name", "Transactions for vendor"),
        ("department_name", "Transactions for department"),
        ("category", "Transactions for category"),
        ("submitted_by_name", "Transactions submitted by"),
        ("cost_center", "Transactions for cost center"),
    ]:
        scoped = filter_named_value(text, frame, column)
        if scoped is not None:
            name, rows = scoped
            return f"{label} {name}", rows
    return None


def filter_named_value(text: str, frame: pd.DataFrame, column: str) -> tuple[str, pd.DataFrame] | None:
    for value in frame[column].dropna().astype(str).unique():
        value_text = normalize(value)
        if value_text and value_text in text:
            return value, frame[frame[column].astype(str).eq(value)]
    return None


def keyword_matches(question: str, frame: pd.DataFrame) -> pd.DataFrame:
    terms = question_terms(question)
    if not terms:
        return pd.DataFrame(columns=frame.columns)
    corpus = frame[SEARCH_COLUMNS].agg(" ".join, axis=1).str.casefold()
    mask = pd.Series(False, index=frame.index)
    for term in terms:
        mask |= corpus.str.contains(re.escape(term), regex=True)
    return frame[mask]


def source_keyword_matches(question: str, source: pd.DataFrame) -> pd.DataFrame:
    terms = question_terms(question)
    if not terms or source.empty:
        return pd.DataFrame(columns=source.columns)
    corpus = source[SOURCE_SEARCH_COLUMNS].agg(" ".join, axis=1).str.casefold()
    mask = pd.Series(False, index=source.index)
    for term in terms:
        mask |= corpus.str.contains(re.escape(term), regex=True)
    return source[mask]


def spend_groups(frame: pd.DataFrame, column: str) -> pd.DataFrame:
    usable = frame[frame[column].astype(str).str.len() > 0]
    if usable.empty:
        return pd.DataFrame(columns=[column, "amount_inr", "transactions"])
    return (
        usable.groupby(column, dropna=False)
        .agg(amount_inr=("amount_inr", "sum"), transactions=("txn_ref", "count"))
        .reset_index()
        .sort_values("amount_inr", ascending=False)
    )


def row_summaries(rows: pd.DataFrame, include_reason: bool) -> str:
    messages: list[str] = []
    for _, row in rows.iterrows():
        detail = (
            f"{row.get('txn_ref', 'row')} {row.get('vendor_name', '')} "
            f"{money(row.get('amount_inr', 0))} ({row.get('approval_status', '')})"
        ).strip()
        reason = str(row.get("flag_reason", "")).strip()
        if include_reason and reason:
            detail += f" - {reason}"
        messages.append(detail)
    return "Top matches: " + "; ".join(messages) + "."


def group_preview(rows: pd.DataFrame) -> str:
    group_column = rows.columns[0]
    return "; ".join(
        f"{row[group_column]} {money(row['amount_inr'])} in {int(row['transactions'])} rows"
        for _, row in rows.iterrows()
    )


def row_records(rows: pd.DataFrame) -> list[dict[str, Any]]:
    if rows.empty:
        return []
    columns = [column for column in ROW_COLUMNS if column in rows]
    serial = rows[columns].copy()
    if "amount_inr" in serial:
        serial["amount_inr"] = serial["amount_inr"].round(2)
    return serial.where(pd.notna(serial), "").to_dict(orient="records")


def issue_term_filter(text: str, issues: list[dict[str, Any]]) -> list[dict[str, Any]]:
    issue_terms = {
        "receipt": ["RECEIPT"],
        "vendor": ["VENDOR"],
        "department": ["DEPARTMENT"],
        "amount": ["AMOUNT", "NON_NUMERIC"],
        "date": ["DATE"],
        "duplicate": ["DUPLICATE"],
        "personal": ["PERSONAL"],
        "cost center": ["COST_CENTER"],
    }
    for term, matches in issue_terms.items():
        if term in text:
            return [
                item
                for item in issues
                if any(match in str(item.get("issue_type", "")) for match in matches)
                or term.replace(" ", "_") in str(item.get("field", "")).casefold()
            ]
    return issues


def issues_with_severity(report: dict[str, Any], severity: str) -> list[dict[str, Any]]:
    return [item for item in report.get("issues", []) if item.get("severity") == severity]


def source_row_for_txn(source: pd.DataFrame, txn_id: str) -> pd.Series | None:
    if source.empty or "txn_id" not in source:
        return None
    rows = source[source["txn_id"].astype(str).str.casefold().eq(txn_id.casefold())]
    return None if rows.empty else rows.iloc[0]


def txn_issues(report: dict[str, Any], txn_id: str) -> list[dict[str, Any]]:
    return [
        issue
        for issue in report.get("issues", [])
        if str(issue.get("txn_id", "")).casefold() == txn_id.casefold()
    ]


def explanation_rows(question: str, text: str, frame: pd.DataFrame) -> pd.DataFrame:
    scoped = filter_named_dimensions(text, frame)
    if scoped is not None:
        return scoped[1]
    return keyword_matches(question, frame)


def issue_action_line(issue: dict[str, Any]) -> str:
    issue_type = str(issue.get("issue_type", "")).strip()
    field = str(issue.get("field", "")).strip()
    txn_id = str(issue.get("txn_id", "")).strip() or "source row"
    action = trim_sentence(str(issue.get("action_taken", "")).strip())
    if not issue_type and not action:
        return ""
    detail = f"{txn_id} {issue_type or 'issue'} on {field or 'data'}"
    return f"{detail}: {action}" if action else detail


def raw_clean_line(raw: pd.Series, cleaned: pd.Series) -> str:
    raw_txn = str(raw.get("txn_id", cleaned.get("txn_ref", "row"))).strip() or "row"
    return (
        f"The uploaded row {raw_txn} had amount_raw '{raw.get('amount_raw', '')}', "
        f"currency_raw '{raw.get('currency_raw', '')}', vendor_raw '{raw.get('vendor_raw', '')}', "
        f"department '{raw.get('department', '')}', and txn_date '{raw.get('txn_date', '')}'. "
        f"The cleaned row uses amount_inr {money(cleaned.get('amount_inr', 0))} "
        f"from {cleaned.get('original_currency', '')} at rate {cleaned.get('exchange_rate_used', '')}, "
        f"vendor {cleaned.get('vendor_name', '')}, department {cleaned.get('department_name', '')}, "
        f"category {cleaned.get('category', '')}, and status {cleaned.get('approval_status', '')}"
    )


def source_preview(rows: pd.DataFrame) -> str:
    if rows.empty:
        return "none"
    previews: list[str] = []
    for _, row in rows.iterrows():
        description = str(row.get("description", "")).strip()
        if len(description) > 48:
            description = description[:45].rstrip() + "..."
        previews.append(
            f"{row.get('txn_id') or f'raw-row-{row.get('_source_row_number', '')}'} "
            f"{row.get('vendor_raw', '')} {row.get('amount_raw', '')} "
            f"{f'({description})' if description else ''}".strip()
        )
    return "; ".join(previews)


def question_terms(question: str) -> list[str]:
    ignored = {
        "show",
        "find",
        "what",
        "which",
        "with",
        "from",
        "about",
        "does",
        "data",
        "give",
        "read",
        "tell",
        "did",
        "was",
        "were",
        "has",
        "had",
        "and",
        "the",
        "you",
        "your",
        "this",
        "that",
        "my",
        "mine",
        "me",
        "all",
        "whole",
        "one",
        "file",
        "accordingly",
        "uploaded",
        "upload",
        "original",
        "source",
        "raw",
        "clean",
        "cleaned",
        "compare",
        "changed",
        "change",
        "difference",
        "why",
        "row",
        "rows",
        "reason",
        "classified",
        "flagged",
        "rejected",
        "review",
        "transaction",
        "transactions",
        "expense",
        "expenses",
    }
    return [term for term in normalize(question).split() if len(term) > 2 and term not in ignored]


def sentence_join(values: Iterable[str]) -> str:
    unique = [value for value in dict.fromkeys(str(value).strip() for value in values) if value]
    if len(unique) < 2:
        return unique[0] if unique else "the processed rules matched"
    if len(unique) == 2:
        return f"{unique[0]} and {unique[1]}"
    return f"{'; '.join(unique[:-1])}; and {unique[-1]}"


def trim_sentence(value: str) -> str:
    return value.rstrip(" .;:")


def find_transaction_id(question: str) -> str | None:
    match = re.search(
        r"\btxn[-_ ]?[a-z0-9]*\d[a-z0-9]*\b|\brow[-_ ][a-z0-9]+\b",
        question,
        flags=re.IGNORECASE,
    )
    return match.group(0) if match else None


def top_limit(text: str) -> int:
    match = re.search(r"\btop\s+(\d{1,2})\b", text)
    return min(max(int(match.group(1)), 1), 10) if match else (1 if has_any(text, ["highest", "most", "largest"]) else 5)


def budget_line(row: dict[str, Any]) -> str:
    return (
        f"{row.get('cost_center')} ({row.get('department_name')}) "
        f"{float(row.get('utilisation_pct', 0) or 0):.1f}% used, "
        f"{money(row.get('approved_spend_inr', 0))} approved, "
        f"{money(row.get('remaining_budget_inr', 0))} remaining"
    )


def list_preview(values: Iterable[str]) -> str:
    selected = sorted({str(value) for value in values if str(value)})[:5]
    return ", ".join(selected)


def money(value: object) -> str:
    try:
        return f"INR {float(value):,.2f}"
    except (TypeError, ValueError):
        return "INR 0.00"


def total_amount(frame: pd.DataFrame) -> float:
    return float(frame["amount_inr"].sum()) if not frame.empty else 0.0


def has_any(text: str, terms: list[str]) -> bool:
    return any(term in text for term in terms)


def asks_why(text: str) -> bool:
    return text.startswith("why ") or has_any(
        text,
        ["explain ", "reason for", "reason why", "how was", "how were"],
    )


def asks_about_source_or_cleaning(text: str) -> bool:
    return has_any(
        text,
        [
            "raw ",
            "original ",
            "uploaded ",
            "upload ",
            "source ",
            "cleaned ",
            "before cleaning",
            "after cleaning",
            "compare ",
            "changed ",
            "difference ",
        ],
    )


def normalize(value: str) -> str:
    return " ".join(re.sub(r"[^a-z0-9]+", " ", value.casefold()).split())


def as_bool(value: object) -> bool:
    return value is True or str(value).casefold() == "true"
