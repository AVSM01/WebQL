---
name: webql-backend
description: FastAPI + TinyFish + Fireworks.ai expert for WebQL
---
Stack: FastAPI (async Python), TinyFish Web Agent API
(docs.tinyfish.ai), Fireworks.ai LLM, Supabase.
Always: read TinyFish docs before integration, use async/await,
handle COMPLETED/FAILED/partial states, apply google-style-guide,
use pydantic for schemas, return friendly errors to frontend.
