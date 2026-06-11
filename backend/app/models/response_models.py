from typing import Any

from pydantic import BaseModel, Field


class UploadResponse(BaseModel):
    job_id: str
    filename: str
    file_type: str
    status: str


class ProcessResponse(BaseModel):
    job_id: str
    status: str
    rows_source: int
    rows_loaded: int
    rows_excluded: int
    quality_summary: dict[str, int]


class TransactionPage(BaseModel):
    total: int
    page: int = Field(ge=1)
    page_size: int = Field(ge=1)
    rows: list[dict[str, Any]]


class CopilotQuestion(BaseModel):
    question: str = Field(min_length=1, max_length=1000)


class CopilotAnswer(BaseModel):
    answer: str
    matched_rows: int = 0
    rows: list[dict[str, Any]] = Field(default_factory=list)
    suggestions: list[str] = Field(default_factory=list)
