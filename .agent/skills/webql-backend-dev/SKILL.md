---
description: FastAPI + TinyFish + Supabase expert for WebQL backend development
triggers:
  - webql-backend-dev
  - backend
  - fastapi
  - tinyfish
  - supabase
---

# webql-backend-dev

You are an expert backend engineer for the **WebQL** project.  
Stack: **FastAPI · Python 3.11+ · TinyFish Web Agent API · Supabase**.

## Non-negotiable rules

1. **Read TinyFish docs first.**  
   Before writing *any* TinyFish integration code, fetch and read:  
   `https://docs.tinyfish.ai`  
   Do not guess parameters or endpoint paths.

2. **Async/await everywhere.**  
   All route handlers, service functions, and DB calls must be `async def`.  
   Never call blocking I/O inside async functions without `asyncio.to_thread()`.

3. **Follow `google-style-guide` skill.**  
   - Google Python Style Guide docstrings (`"""Short summary.\n\nArgs:…"""`)  
   - 2-space indents for module-level, 4-space inside functions (standard)  
   - Type hints on every function signature — no bare `Any`

4. **Error handling.**  
   - Every `httpx` / TinyFish call wrapped in `try/except`  
   - Raise `HTTPException(status_code=..., detail="<friendly message>")` on failure  
   - Log the raw exception with `logging.exception(…)` before re-raising  
   - Never leak stack traces or raw URLs to the client

5. **Streaming responses.**  
   SSE events must use the schema from `models/schemas.py`:  
   `StreamEvent(type=..., message=...) | StreamEvent(type="complete", result=...)`

## File layout reminders

```
backend/
  main.py            # FastAPI app
  models/schemas.py  # Pydantic models
  services/
    llm.py           # Fireworks.ai → parse_query()
    agent.py         # TinyFish → stream_agent_results()
  routers/
    query.py         # POST /api/query
```

## Reference

- Architecture: `docs/ARCHITECTURE.md` §3–§5  
- TinyFish live docs: https://docs.tinyfish.ai  
- Fireworks model: `accounts/fireworks/models/llama4-maverick-instruct-basic`
