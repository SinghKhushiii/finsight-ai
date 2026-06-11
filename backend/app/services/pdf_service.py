from pathlib import Path

import pandas as pd


PDF_OCR_MESSAGE = "PDF extraction requires OCR integration. Please upload CSV/XLSX or enable OCR."


def extract_pdf_table(path: Path) -> pd.DataFrame:
    try:
        import pdfplumber
    except ImportError as exc:
        raise ValueError(PDF_OCR_MESSAGE) from exc

    rows: list[list[str | None]] = []
    with pdfplumber.open(path) as pdf:
        for page in pdf.pages:
            for table in page.extract_tables() or []:
                rows.extend(table)
    if len(rows) < 2 or not rows[0]:
        raise ValueError(PDF_OCR_MESSAGE)
    headers = [str(cell or "").strip() for cell in rows[0]]
    frame = pd.DataFrame(rows[1:], columns=headers)
    if frame.empty:
        raise ValueError(PDF_OCR_MESSAGE)
    return frame
