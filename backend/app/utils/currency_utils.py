import re

from app.utils.text_utils import clean_text


EXCHANGE_RATES = {
    "INR": 1.0,
    "USD": 83.5,
    "EUR": 91.2,
    "GBP": 106.4,
    "SGD": 62.3,
    "AED": 22.73,
    # Additional migration rates keep numeric legacy rows usable when a
    # workbook contains common foreign currencies outside the core brief.
    "AUD": 54.6,
    "CAD": 61.0,
    "JPY": 0.56,
    "MYR": 17.7,
    "QAR": 22.94,
}

INVALID_AMOUNT_MARKERS = {
    "",
    "tbd",
    "n/a",
    "na",
    "nil",
    "pending",
    "pending approval",
    "--",
    "-",
}

CURRENCY_CODES = tuple(EXCHANGE_RATES)
CURRENCY_CODE_PATTERN = "|".join(CURRENCY_CODES)


def detect_currency(amount_raw: object, currency_raw: object = "") -> str:
    amount = clean_text(amount_raw).upper()
    explicit = [
        ("SGD", ("S$", "SGD")),
        ("INR", ("\u20b9", "INR", "RS.")),
        ("USD", ("USD", "$")),
        ("EUR", ("EUR", "\u20ac")),
        ("GBP", ("GBP", "\u00a3")),
        ("AED", ("AED",)),
    ]
    for currency, needles in explicit:
        if any(needle in amount for needle in needles):
            return currency
    code = re.search(rf"\b({CURRENCY_CODE_PATTERN})\b", amount)
    if code:
        return code.group(1)
    fallback = clean_text(currency_raw).upper()
    return fallback if fallback in EXCHANGE_RATES else "INR"


def parse_amount(amount_raw: object) -> float | None:
    text = clean_text(amount_raw)
    if text.lower() in INVALID_AMOUNT_MARKERS:
        return None
    normalized = text.upper()
    normalized = re.sub(rf"\b({CURRENCY_CODE_PATTERN})\b", "", normalized)
    normalized = (
        normalized.replace("S$", "")
        .replace("\u20b9", "")
        .replace("$", "")
        .replace("\u20ac", "")
        .replace("\u00a3", "")
        .replace(",", "")
        .strip()
    )
    normalized = re.sub(r"(?i)\b(refund|credit)\b", "", normalized).strip()
    if normalized.startswith("(") and normalized.endswith(")"):
        normalized = f"-{normalized[1:-1]}"
    normalized = re.sub(r"\s+", "", normalized)
    if not re.fullmatch(r"[+-]?\d+(\.\d+)?", normalized):
        return None
    return float(normalized)


def convert_to_inr(value: float, currency: str) -> tuple[float, float]:
    rate = EXCHANGE_RATES.get(currency, 1.0)
    return round(value * rate, 2), rate
