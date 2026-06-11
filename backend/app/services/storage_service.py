import json
import os
from pathlib import Path
from typing import Any


APP_ROOT = Path(__file__).resolve().parents[1]
STORAGE_ROOT = Path(os.getenv("FINSIGHT_STORAGE_ROOT", APP_ROOT / "storage"))
UPLOADS_ROOT = STORAGE_ROOT / "uploads"
OUTPUTS_ROOT = STORAGE_ROOT / "outputs"


def ensure_storage() -> None:
    UPLOADS_ROOT.mkdir(parents=True, exist_ok=True)
    OUTPUTS_ROOT.mkdir(parents=True, exist_ok=True)


def upload_dir(job_id: str) -> Path:
    ensure_storage()
    path = UPLOADS_ROOT / job_id
    path.mkdir(parents=True, exist_ok=True)
    return path


def output_dir(job_id: str) -> Path:
    ensure_storage()
    path = OUTPUTS_ROOT / job_id
    path.mkdir(parents=True, exist_ok=True)
    return path


def find_uploaded_file(job_id: str) -> Path:
    path = UPLOADS_ROOT / job_id
    files = [item for item in path.glob("*") if item.is_file()] if path.exists() else []
    if not files:
        raise FileNotFoundError(f"No uploaded file exists for job {job_id}.")
    return files[0]


def output_file(job_id: str, filename: str) -> Path:
    return OUTPUTS_ROOT / job_id / filename


def write_json(path: Path, payload: Any) -> None:
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))
