from collections.abc import Iterable

import pandas as pd


REQUIRED_COLUMNS = {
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
}


def normalize_column_name(value: object) -> str:
    return "_".join(str(value).strip().lower().replace("-", " ").split())


def normalize_columns(frame: pd.DataFrame) -> pd.DataFrame:
    frame = frame.copy()
    frame.columns = [normalize_column_name(column) for column in frame.columns]
    return frame


def missing_columns(columns: Iterable[str]) -> list[str]:
    return sorted(REQUIRED_COLUMNS.difference(set(columns)))


def remove_blank_rows(frame: pd.DataFrame) -> tuple[pd.DataFrame, int]:
    compact = frame.replace(r"^\s*$", pd.NA, regex=True)
    cleaned = compact.dropna(how="all").copy()
    return cleaned, len(frame) - len(cleaned)
