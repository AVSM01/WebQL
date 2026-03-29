# ARCHITECTURE.md — WebQL System Architecture
> Role: **bmad-architect** | Date: 2026-03-28
> Skills: @webql-backend @webql-frontend @google-style-guide

---

## 1. System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         USER BROWSER                            │
│                                                                 │
│    ┌────────────────────────────────────────┐                   │
│    │   Next.js 14 App (Vercel)              │                   │
│    │   - QueryInput component               │                   │
│    │   - StreamLog component                │                   │
│    │   - ResultsTable component             │                   │
│    └──────────────────┬─────────────────────┘                   │
│                       │ SSE (EventSource)                       │
└───────────────────────┼─────────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────────┐
│                FastAPI Backend (Railway)                         │
│                                                                 │
│  POST /api/query                                                │
│    ├── 1. Detect query type (SQL vs NL)                         │
│    ├── 2. Fireworks.ai LLM → {url, goal, columns[]}             │
│    └── 3. StreamingResponse (text/event-stream)                 │
│             └── TinyFish client.agent.stream(url, goal)         │
│                   ├── event: {type: "progress", message: ...}   │
│                   └── event: {type: "COMPLETE", result: {...}}  │
│                                                                 │
│  GET  /api/history     (Supabase read)                          │
│  POST /api/history     (Supabase write, fire-and-forget)        │
└──────────┬──────────────────────┬───────────────────────────────┘
           │                      │
           ▼                      ▼
  ┌─────────────────┐   ┌──────────────────────┐
  │ Fireworks.ai    │   │   TinyFish API        │
  │ llama-v3p3-70b  │   │   (SSE streaming)     │
  └─────────────────┘   │   Real browser runs   │
                        └──────────────────────┘
                                  │
                         ┌────────┴────────┐
                         │ Supabase        │
                         │ (query history) │
                         └─────────────────┘
```

---

## 2. Repository Structure

```
WebQL/
├── frontend/                    # Next.js 14 App Router
│   ├── app/
│   │   ├── layout.tsx
│   │   ├── page.tsx             # Main query page
│   │   └── api/                 # (proxy only if needed)
│   ├── components/
│   │   ├── QueryInput.tsx        # Text area + run button
│   │   ├── StreamLog.tsx         # Live status events
│   │   ├── ResultsTable.tsx      # shadcn Table wrapper
│   │   └── ErrorCard.tsx         # FAILED state UI
│   ├── lib/
│   │   ├── stream-client.ts      # EventSource wrapper
│   │   └── sql-detect.ts         # SQL vs NL heuristic (client-side preview)
│   └── .env.local               # NEXT_PUBLIC_API_URL
│
├── backend/                     # FastAPI Python
│   ├── main.py                  # FastAPI app entrypoint
│   ├── routers/
│   │   ├── query.py             # POST /api/query
│   │   └── history.py           # GET/POST /api/history
│   ├── services/
│   │   ├── llm.py               # Fireworks.ai call → {url, goal}
│   │   ├── agent.py             # TinyFish streaming wrapper
│   │   └── supabase_client.py   # Supabase read/write
│   ├── models/
│   │   └── schemas.py           # Pydantic models
│   ├── requirements.txt
│   └── .env                     # TINYFISH_API_KEY, FIREWORKS_API_KEY, etc.
│
└── docs/
    ├── ANALYSIS.md
    ├── PRD.md
    ├── ARCHITECTURE.md
    └── STORIES.md
```

---

## 3. API Contracts

### POST `/api/query`
**Request:**
```json
{
  "query": "Show me laptops under ₹60,000 on Flipkart",
  "query_type": "auto"
}
```

**Response:** `text/event-stream` (SSE)
```
data: {"type": "status", "message": "Parsing query..."}

data: {"type": "status", "message": "Launching browser agent on flipkart.com..."}

data: {"type": "progress", "message": "Navigating to search results..."}

data: {"type": "complete", "status": "COMPLETED", "result": {"rows": [...], "columns": [...]}}

data: {"type": "error", "status": "FAILED", "message": "Could not extract results. Try rephrasing."}
```

### GET `/api/history`
**Response:**
```json
{
  "queries": [
    {"id": "uuid", "query": "...", "status": "COMPLETED", "created_at": "..."}
  ]
}
```

---

## 4. LLM Prompt Design

```python
SYSTEM_PROMPT = """You are a web query parser for WebQL.
Convert the user query into a JSON object with:
- url: the website to query (full https:// URL)
- goal: a clear, specific instruction for a browser agent
- columns: list of column names to expect in the result

Rules:
- For SQL: extract table name as domain, WHERE clause as goal
- For natural language: infer site from context
- goal must be specific: include filters, limits, format requirements
- Always request JSON output from the agent
- Add "Respond in JSON array format" to every goal

Examples:
INPUT: "Show me laptops under ₹60,000 on Flipkart"
OUTPUT: {"url": "https://www.flipkart.com", "goal": "Search for laptops under 60000 rupees. Extract the first 20 results with name, price, rating. Respond in JSON array format.", "columns": ["name", "price", "rating"]}

INPUT: "SELECT name, price FROM amazon.in WHERE price < 5000"
OUTPUT: {"url": "https://www.amazon.in", "goal": "Find products priced under 5000 rupees. Extract name and price for the first 20 results. Respond in JSON array format.", "columns": ["name", "price"]}
"""
```

---

## 5. TinyFish Integration Pattern

```python
# services/agent.py
# Applies: @webql-backend, @google-style-guide

from tinyfish import TinyFish
from typing import AsyncGenerator
import json


async def stream_agent_results(
    url: str,
    goal: str,
) -> AsyncGenerator[str, None]:
    """Stream TinyFish agent events as SSE-formatted strings.

    Args:
        url: Target website URL (must include https://).
        goal: Natural language instruction for the browser agent.

    Yields:
        SSE-formatted event strings (data: {...}\\n\\n).
    """
    client = TinyFish()

    yield f"data: {json.dumps({'type': 'status', 'message': 'Launching browser agent...'})}\n\n"

    with client.agent.stream(url=url, goal=goal) as stream:
        for event in stream:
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
                        "message": "Agent could not complete the task. Try a more specific query.",
                    }
                yield f"data: {json.dumps(payload)}\n\n"
                return

            # Progress / intermediate events
            message = getattr(event, "message", str(event))
            yield f"data: {json.dumps({'type': 'progress', 'message': message})}\n\n"
```

---

## 6. Frontend SSE Pattern

```typescript
// lib/stream-client.ts
// Applies: @webql-frontend, @google-style-guide

export type StreamEvent =
  | { type: "status" | "progress"; message: string }
  | { type: "complete"; result: { rows: Record<string, string>[]; columns: string[] } }
  | { type: "error"; message: string };

export function streamQuery(
  query: string,
  onEvent: (event: StreamEvent) => void,
  onDone: () => void
): () => void {
  const url = `${process.env.NEXT_PUBLIC_API_URL}/api/query`;

  // Use fetch SSE (Next.js 14 compatible)
  const controller = new AbortController();

  fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ query }),
    signal: controller.signal,
  })
    .then(async (res) => {
      const reader = res.body!.getReader();
      const decoder = new TextDecoder();
      let buffer = "";

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split("\n\n");
        buffer = lines.pop() ?? "";

        for (const line of lines) {
          const data = line.replace(/^data: /, "").trim();
          if (data) onEvent(JSON.parse(data) as StreamEvent);
        }
      }
      onDone();
    })
    .catch((err) => {
      if (err.name !== "AbortError") {
        onEvent({ type: "error", message: "Connection failed. Please try again." });
        onDone();
      }
    });

  return () => controller.abort();
}
```

---

## 7. Supabase Schema

```sql
-- queries table (query history)
CREATE TABLE queries (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  query_text  TEXT NOT NULL,
  query_type  TEXT CHECK (query_type IN ('sql', 'natural_language')),
  status      TEXT CHECK (status IN ('COMPLETED', 'FAILED', 'RUNNING')),
  result_rows INTEGER,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);
```

---

## 8. Environment Variables

| Variable | Service | Description |
|---|---|---|
| `TINYFISH_API_KEY` | Backend | TinyFish API key |
| `FIREWORKS_API_KEY` | Backend | Fireworks.ai API key |
| `SUPABASE_URL` | Backend | Supabase project URL |
| `SUPABASE_KEY` | Backend | Supabase anon key |
| `NEXT_PUBLIC_API_URL` | Frontend | Backend Railway URL |
| `ALLOWED_ORIGINS` | Backend | Frontend Vercel URL for CORS |

---

## 9. Deployment

| Component | Platform | Config |
|---|---|---|
| Frontend | Vercel | Auto-deploy from `/frontend` dir; env vars in dashboard |
| Backend | Railway | Dockerfile or `uvicorn main:app --host 0.0.0.0 --port $PORT` |
| Database | Supabase | Free tier; no container needed |

### Railway `Procfile` / start command:
```
uvicorn main:app --host 0.0.0.0 --port $PORT --workers 2
```

### CORS (must configure before integration):
```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[os.getenv("ALLOWED_ORIGINS", "*")],
    allow_methods=["*"],
    allow_headers=["*"],
)
```

---

## 10. Key Technical Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Streaming protocol | SSE (not WebSocket) | Unidirectional server→client; simpler CORS; works with Vercel edge |
| LLM provider | Fireworks.ai llama-v3p3-70b | Free tier generous; fast inference; good JSON output |
| Agent provider | TinyFish | Managed browser; SSE native; Python SDK |
| State management | React `useState` + SSE | No Redux needed; simple async flow |
| DB | Supabase | Free tier; fast setup; Postgres under the hood |
