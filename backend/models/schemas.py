"""Pydantic schemas for WebQL backend.

Applies: @webql-backend, @google-style-guide
"""

from typing import Any, Literal

from pydantic import BaseModel, Field


class QueryRequest(BaseModel):
    """Incoming query from the frontend."""

    query: str = Field(
        ...,
        min_length=1,
        max_length=500,
        description="Plain English or SQL query string.",
    )
    query_type: Literal["auto", "sql", "natural_language"] = Field(
        default="auto",
        description="Query type hint. 'auto' detects SQL vs natural language.",
    )


class ParsedQuery(BaseModel):
    """Structured output from the LLM parser."""

    url: str = Field(..., description="Target website URL (https://).")
    goal: str = Field(..., description="Browser agent instruction.")
    columns: list[str] = Field(
        default_factory=list,
        description="Expected column names in result.",
    )


class StreamEvent(BaseModel):
    """A single SSE event payload streamed to the frontend."""

    type: Literal["status", "progress", "complete", "error"]
    message: str | None = None
    status: str | None = None
    result: dict[str, Any] | None = None
