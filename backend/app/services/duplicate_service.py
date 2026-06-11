from difflib import SequenceMatcher
from typing import Any

import pandas as pd

from app.utils.text_utils import normalize_phrase


def detect_duplicates(frame: pd.DataFrame, issues: list[dict[str, Any]]) -> pd.DataFrame:
    frame = frame.copy()
    exact_seen: dict[tuple[object, ...], str] = {}
    near_candidates: dict[tuple[object, ...], list[tuple[str, str]]] = {}

    for index, row in frame.iterrows():
        description = normalize_phrase(row["description"])
        shared_key = (
            row["entry_date"],
            round(float(row["amount_inr"]), 2),
            normalize_phrase(row["vendor_name"]),
            normalize_phrase(row["submitted_by_name"]),
        )
        exact_key = (*shared_key, description)
        txn_ref = str(row["txn_ref"])
        if exact_key in exact_seen:
            frame.at[index, "is_duplicate"] = True
            frame.at[index, "duplicate_of"] = exact_seen[exact_key]
            frame.at[index, "is_flagged"] = True
            frame.at[index, "approval_status"] = "rejected"
            frame.at[index, "flag_reason"] = (
                "Exact duplicate based on date, amount, vendor, submitter, and description"
            )
            issues.append(
                _duplicate_issue(txn_ref, "EXACT_DUPLICATE", frame.at[index, "flag_reason"])
            )
        else:
            exact_seen[exact_key] = txn_ref
            for earlier_ref, earlier_description in near_candidates.get(shared_key, []):
                similarity = SequenceMatcher(None, description, earlier_description).ratio()
                if description != earlier_description and similarity >= 0.75:
                    frame.at[index, "is_flagged"] = True
                    frame.at[index, "duplicate_of"] = earlier_ref
                    frame.at[index, "approval_status"] = "under_review"
                    frame.at[index, "flag_reason"] = "Potential near duplicate"
                    issues.append(_duplicate_issue(txn_ref, "NEAR_DUPLICATE", "Potential near duplicate"))
                    break
        near_candidates.setdefault(shared_key, []).append((txn_ref, description))
    return frame


def _duplicate_issue(txn_ref: str, issue_type: str, action: str) -> dict[str, str]:
    return {
        "txn_id": txn_ref,
        "field": "duplicate_check",
        "issue_type": issue_type,
        "severity": "WARNING",
        "raw_value": txn_ref,
        "action_taken": action,
    }
