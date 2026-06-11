import math
import re
import unicodedata


def clean_text(value: object) -> str:
    if value is None:
        return ""
    if isinstance(value, float) and math.isnan(value):
        return ""
    text = str(value).strip()
    return "" if text.lower() in {"nan", "none", "null", "<na>"} else text


def normalize_phrase(value: object) -> str:
    text = unicodedata.normalize("NFKD", clean_text(value)).lower()
    text = re.sub(r"[^a-z0-9]+", " ", text)
    return " ".join(text.split())


def truthy(value: object) -> bool:
    return normalize_phrase(value) in {"1", "true", "yes", "y", "attached", "available"}
