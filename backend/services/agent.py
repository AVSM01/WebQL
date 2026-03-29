"""TinyFish browser agent streaming wrapper.

Applies: @webql-backend, @google-style-guide

Uses asyncio.Queue + run_in_executor so the synchronous TinyFish
stream runs in a background thread without blocking the event loop.
A top-level try/except surfaces hard errors as SSE error events
so the frontend always receives a terminal event.
"""

import asyncio
import json
from typing import AsyncGenerator

async def stream_agent_results(
    url: str,
    goal: str,
) -> AsyncGenerator[str, None]:
    """Stream TinyFish agent events as SSE-formatted strings.

    Args:
        url: Target website URL (must include https://).
        goal: Natural language instruction for the browser agent.

    Yields:
        SSE-formatted event strings (data: {…}\\n\\n).
    """
    # Lazy import so the server can start even if tinyfish is not installed
    # (e.g. Python <3.11 where the package cannot be installed).
    from tinyfish import TinyFish  # pylint: disable=import-outside-toplevel

    client = TinyFish()
    result_queue: asyncio.Queue = asyncio.Queue()

    yield f"data: {json.dumps({'type': 'status', 'message': 'Launching browser agent...'})}\n\n"

    def _run_agent():
        """Run synchronous TinyFish stream in a thread, push events to queue."""
        try:
            with client.agent.stream(url=url, goal=goal) as stream:
                for event in stream:
                    result_queue.put_nowait(event)
        except Exception as exc:  # pylint: disable=broad-except
            result_queue.put_nowait(exc)
        finally:
            result_queue.put_nowait(None)  # sentinel — signals end of stream

    # Run blocking TinyFish call in thread pool
    asyncio.get_event_loop().run_in_executor(None, _run_agent)

    while True:
        event = await result_queue.get()

        if event is None:  # sentinel received — stream ended
            break

        if isinstance(event, Exception):
            yield f"data: {json.dumps({'type': 'error', 'status': 'FAILED', 'message': str(event)})}\n\n"
            break

        event_type = getattr(event, "type", "progress")

        if event_type == "COMPLETE":
            status = getattr(event, "status", "UNKNOWN")
            result = getattr(event, "result", {})

            if status == "COMPLETED":
                # Normalise result to rows + columns
                rows = result if isinstance(result, list) else [result]
                columns = list(rows[0].keys()) if rows else []
                payload = {
                    "type": "complete",
                    "status": "COMPLETED",
                    "result": {"rows": rows, "columns": columns},
                }
            else:
                payload = {
                    "type": "error",
                    "status": "FAILED",
                    "message": (
                        "Agent could not complete the task. "
                        "Try a more specific query."
                    ),
                }
            yield f"data: {json.dumps(payload)}\n\n"
            break

        # Progress / intermediate events
        message = getattr(event, "message", str(event))
        yield f"data: {json.dumps({'type': 'progress', 'message': message})}\n\n"
