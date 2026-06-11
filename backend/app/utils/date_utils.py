import math
import re
from datetime import datetime

import pandas as pd

from app.utils.text_utils import clean_text


DATE_FORMATS = (
    "%Y-%m-%d",
    "%Y-%m-%d %H:%M:%S",
    "%d/%m/%Y",
    "%m/%d/%Y",
    "%d-%m-%Y",
    "%m-%d-%Y",
    "%d.%m.%Y",
    "%Y/%m/%d",
    "%d %b %Y",
    "%d %B %Y",
    "%Y%m%d",
    "%d%m%Y",
)


def parse_finance_date(value: object) -> str | None:
    text = clean_text(value)
    if not text:
        return None
    if isinstance(value, (int, float)) and not (isinstance(value, float) and math.isnan(value)):
        numeric = int(value)
        text = str(numeric)
        if 20000 <= numeric <= 80000:
            parsed = pd.to_datetime(numeric, unit="D", origin="1899-12-30", errors="coerce")
            if not pd.isna(parsed):
                return parsed.date().isoformat()
    if re.fullmatch(r"\d{13}", text):
        return datetime.fromtimestamp(int(text) / 1000).date().isoformat()
    if re.fullmatch(r"\d{10}", text):
        return datetime.fromtimestamp(int(text)).date().isoformat()
    for date_format in DATE_FORMATS:
        try:
            return datetime.strptime(text, date_format).date().isoformat()
        except ValueError:
            continue
    parsed = pd.to_datetime(text, errors="coerce", dayfirst=True)
    return None if pd.isna(parsed) else parsed.date().isoformat()
