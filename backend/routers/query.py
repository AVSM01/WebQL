"""POST /api/query router — parses query and streams SSE agent results.

Applies: @webql-backend, @google-style-guide
"""

import json

from fastapi import APIRouter
from fastapi.responses import StreamingResponse

from models.schemas import QueryRequest
from services.agent import stream_agent_results
from services.llm import parse_query

router = APIRouter(prefix="/api", tags=["query"])


async def _event_stream(query_request: QueryRequest):
    """Generate SSE events for a single query execution.

    Yields:
        SSE-formatted byte strings for StreamingResponse.
    """
    query = query_request.query

    # Step 1: Notify frontend that parsing has started
    yield f"data: {json.dumps({'type': 'status', 'message': 'Parsing query...'})}\n\n"

    try:
        parsed = await parse_query(query)
    except ValueError as exc:
        error_payload = {
            "type": "error",
            "status": "FAILED",
            "message": (
                "Could not understand your query. "
                "Try rephrasing it clearly, e.g. "
                "'Show me phones under ₹20,000 on Amazon'."
            ),
        }
        yield f"data: {json.dumps(error_payload)}\n\n"
        return

    # Step 2: Confirm what site + goal the agent will target
    site_status = {
        "type": "status",
        "message": f"Targeting {parsed.url} — {parsed.goal[:80]}...",
    }
    yield f"data: {json.dumps(site_status)}\n\n"

    # Step 3: Stream TinyFish agent events
    async for chunk in stream_agent_results(url=parsed.url, goal=parsed.goal):
        yield chunk


@router.post("/query")
async def query_endpoint(request: QueryRequest) -> StreamingResponse:
    """Accept a user query and stream browser-agent results as SSE.

    Args:
        request: QueryRequest containing the query string.

    Returns:
        StreamingResponse with Content-Type text/event-stream.
    """
    return StreamingResponse(
        _event_stream(request),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache",
            "X-Accel-Buffering": "no",  # Disable Nginx buffering on Railway
        },
    )
