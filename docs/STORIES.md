# STORIES.md — WebQL Sprint Stories
> Role: **bmad-scrum-master** | Date: 2026-03-28
> Timeline: 48 hours | Team: 2 devs | HackerEarth deadline: Sun 23:59 IST

---

## Story Overview

| # | Story | Owner | Deadline | Status |
|---|---|---|---|---|
| S1 | Backend Core | Backend dev | Sat 12:00 IST | 🔲 TODO |
| S2 | Frontend Core | Frontend dev | Sat 18:00 IST | 🔲 TODO |
| S3 | Integration + Deploy | Both | Sun 20:00 IST | 🔲 TODO |

> **Hard rule:** If S2 is not done by Sat 18:00, cut query history (FR-06) entirely and go straight to S3.

---

## Story 1: Backend Core

**As a developer, I need a working FastAPI backend that:**
- Accepts a query string
- Calls Fireworks.ai to parse it into `{url, goal}`
- Calls TinyFish and streams SSE events back to the caller
- Returns results in a consistent JSON envelope

### Acceptance Criteria

- [ ] `POST /api/query` with `{"query": "..."}` starts an SSE stream
- [ ] At least 1 `status` event arrives before any `complete`/`error` event
- [ ] On success: event `{"type":"complete","result":{"rows":[...],"columns":[...]}}`
- [ ] On failure: event `{"type":"error","message":"..."}`
- [ ] Tested manually with: `"Show me phones under ₹20,000 on Flipkart"`
- [ ] All env vars loaded from `.env` (no hardcoded secrets)
- [ ] CORS configured to allow `*` (tightened in S3)
- [ ] `GET /api/health` returns `{"status":"ok"}` (Railway health check)

### Tasks

```
S1-T1  │ Init FastAPI project (backend/ dir, requirements.txt, main.py)
S1-T2  │ Implement services/llm.py: Fireworks.ai call with SYSTEM_PROMPT from ARCHITECTURE.md
S1-T3  │ Implement services/agent.py: TinyFish stream_agent_results() from ARCHITECTURE.md
S1-T4  │ Implement routers/query.py: POST /api/query → StreamingResponse
S1-T5  │ Add models/schemas.py: QueryRequest, StreamEvent Pydantic models
S1-T6  │ Add CORS middleware + /api/health endpoint
S1-T7  │ Manual test with curl / Postman; fix edge cases
S1-T8  │ (Optional) routers/history.py + Supabase client if time permits
```

### Key Code References
- LLM prompt: `ARCHITECTURE.md § 4`
- TinyFish pattern: `ARCHITECTURE.md § 5`
- Env vars needed: `TINYFISH_API_KEY`, `FIREWORKS_API_KEY`, `SUPABASE_URL`, `SUPABASE_KEY`

### Definition of Done
> Backend runs locally on port 8000. `curl -N -X POST http://localhost:8000/api/query -H "Content-Type: application/json" -d '{"query":"Show laptops on Flipkart"}'` streams at least 2 SSE events and ends with `complete` or `error`.

---

## Story 2: Frontend Core

**As a user, I need a clean web UI that:**
- Accepts my query in a text area
- Sends it to the backend and shows live streaming status
- Displays results as a table
- Shows a friendly error if the agent fails

### Acceptance Criteria

- [ ] `QueryInput` component: textarea + "Run Query" button + ⌘+Enter shortcut
- [ ] Placeholder examples visible on empty state
- [ ] `StreamLog` component: shows each SSE `status`/`progress` event as it arrives
- [ ] Status badge updates: `Idle` → `Running...` → `Done` / `Failed`
- [ ] `ResultsTable` component: renders shadcn `<Table>` from `result.rows` + `result.columns`
- [ ] `ErrorCard` component: shown on `type: "error"` events with suggestion text
- [ ] Loading state: spinner / skeleton shown while streaming
- [ ] NEXT_PUBLIC_API_URL reads from `.env.local`
- [ ] TypeScript strict — no `any` types

### Tasks

```
S2-T1  │ Init Next.js 14 project (frontend/ dir, TypeScript strict, Tailwind, shadcn/ui)
S2-T2  │ Implement lib/stream-client.ts: fetch-based SSE from ARCHITECTURE.md § 6
S2-T3  │ Implement components/QueryInput.tsx: textarea, button, keyboard shortcut
S2-T4  │ Implement components/StreamLog.tsx: scrollable event log
S2-T5  │ Implement components/ResultsTable.tsx: shadcn Table, auto-columns
S2-T6  │ Implement components/ErrorCard.tsx: error + rephrasing tips
S2-T7  │ Wire all components in app/page.tsx with useState hooks
S2-T8  │ Polish: empty state, loading skeleton, responsive layout
S2-T9  │ (Optional) Sidebar query history if Supabase ready from S1-T8
```

### Component State Machine

```
IDLE → [user submits] → RUNNING → [complete event] → DONE
                                 → [error event]   → ERROR
DONE / ERROR → [user edits query] → IDLE
```

### Key Code References
- SSE client: `ARCHITECTURE.md § 6`
- Stack: Next.js 14 App Router, shadcn/ui, Tailwind CSS, TypeScript strict
- Style: `@google-style-guide` — PascalCase components, 2-space indent, no `any`

### Definition of Done
> Frontend runs locally on port 3000. Typing a query, pressing "Run Query", shows streaming log, then a populated table (or error card). All TypeScript strict checks pass (`tsc --noEmit`).

---

## Story 3: Integration + Deploy

**As a team, we need the full product live at a public URL with a passing end-to-end demo.**

### Acceptance Criteria

- [ ] Frontend deployed to Vercel (auto-deploy from `frontend/` dir)
- [ ] Backend deployed to Railway with `TINYFISH_API_KEY`, `FIREWORKS_API_KEY` set
- [ ] `NEXT_PUBLIC_API_URL` on Vercel points to Railway URL
- [ ] CORS on backend updated to allow Vercel domain only
- [ ] End-to-end query works on production URL:
  - `"Show me phones under ₹20,000 on Flipkart"` → table with results
- [ ] `GET https://<railway-url>/api/health` returns 200
- [ ] Supabase query history working (or feature removed / hidden if broken)
- [ ] README.md at root with live URL + 1-paragraph description for HackerEarth
- [ ] HackerEarth submission form filled with live URL before 23:59 IST

### Tasks

```
S3-T1  │ Deploy backend to Railway; set all env vars; verify /api/health
S3-T2  │ Deploy frontend to Vercel; set NEXT_PUBLIC_API_URL; verify cold load
S3-T3  │ Update backend CORS: ALLOWED_ORIGINS = Vercel production URL
S3-T4  │ End-to-end smoke test: 5 queries on production; fix any failures
S3-T5  │ Fix any CORS / SSE proxy issues (Vercel rewrites if needed)
S3-T6  │ Write root README.md (live URL, how it works, stack badges)
S3-T7  │ Record 30-second Loom demo (optional but impressive for judges)
S3-T8  │ Submit to HackerEarth
```

### Known Integration Risks & Mitigations

| Risk | Mitigation |
|---|---|
| Vercel 10-second edge timeout | Use `export const runtime = 'nodejs'` in any API route; or keep SSE in backend only |
| Railway cold start (first request slow) | Add `/api/health` ping cron or keep-alive request on Vercel `layout.tsx` mount |
| CORS preflight failures | Double-check `OPTIONS` handling in FastAPI CORS middleware |
| TinyFish timeout > 60s | Set `asyncio.wait_for(...)` with 55s; return partial error before Railway 60s limit |

### Definition of Done
> Both team members can open the Vercel URL in an incognito window, run a query, and see results within 30 seconds. The HackerEarth submission link is submitted and confirmed.

---

## Velocity Notes

- Expected velocity: ~8 tasks/day per dev
- S1 has 8 tasks → 1 day backend dev
- S2 has 9 tasks → 1 day frontend dev  
- S3 has 8 tasks → shared Sunday sprint
- Buffer: 3h Sunday evening for polish + submission
