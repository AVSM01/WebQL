# PRD.md — WebQL Product Requirements Document
> Role: **bmad-pm** | Date: 2026-03-28 | Version: 1.0

---

## 1. Problem Statement

Non-technical users cannot extract structured data from live websites without writing code or paying for enterprise scraping tools. WebQL removes that barrier by accepting plain English or SQL as the query language and using AI to execute real browser sessions.

---

## 2. Target Users

| Persona | Need |
|---|---|
| **Kavya (researcher)** | "I want laptop prices from Flipkart without building a scraper" |
| **Rohan (analyst)** | "I want to run SQL-style queries on any site like it's a database" |
| **Hackathon judges** | "Wow, this actually works on a live website in real-time" |

---

## 3. Goals & Success Metrics

| Goal | Metric | Target (48h demo) |
|---|---|---|
| Query executes end-to-end | P1 use-case success rate | ≥ 80% on whitelisted sites |
| Result renders as table | First result shown | < 20 s from submission |
| Streaming feedback visible | User sees live progress | ≥ 1 status event before result |
| Deployed + accessible | Live URL exists | ✓ before Sunday 23:59 IST |

---

## 4. User Stories (High Level)

1. As a user, I can type a plain English query and see tabular results from a live website.
2. As a user, I can type a SQL query and have it translated to a live web query.
3. As a user, I see real-time streaming progress while the agent is working.
4. As a user, I see a friendly error if the agent cannot complete the task.
5. As a user, I can view my recent query history (optional, if time permits).

---

## 5. Functional Requirements

### FR-01: Query Input
- Text area accepting both plain English and SQL syntax
- "Run" button (⌘+Enter shortcut)
- Character limit: 500 chars
- Placeholder examples shown on empty state

### FR-02: Query Processing
- Backend detects if input is SQL or natural language (regex heuristic: starts with SELECT/FROM/WHERE)
- SQL → LLM extracts site URL + goal from SQL clause
- Natural language → LLM generates `{url, goal}` JSON
- LLM: Fireworks.ai `accounts/fireworks/models/llama-v3p3-70b-instruct`

### FR-03: TinyFish Agent Execution
- Backend calls TinyFish `client.agent.stream(url, goal)` via Server-Sent Events
- Streams events to frontend via FastAPI `StreamingResponse`
- Handles event types: progress messages, `COMPLETED`, `FAILED`
- Timeout: 60 seconds hard limit

### FR-04: Results Display
- On `COMPLETED`: parse JSON result, render as shadcn/ui `<Table>`
- Auto-detect columns from first result object keys
- Show row count: "N results found"
- On `FAILED`: show error card with suggested rephrasing tips

### FR-05: Streaming Status Log
- Collapsible panel below query input
- Shows live TinyFish progress events as they arrive
- Status badges: `Running`, `Completed`, `Failed`

### FR-06: Query History (Optional)
- Last 10 queries stored in Supabase `queries` table
- Shown in sidebar; clicking re-populates input

---

## 6. Non-Functional Requirements

| Category | Requirement |
|---|---|
| Performance | First streaming event < 5 s; full result < 30 s (P90) |
| Reliability | Backend uptime ≥ 95% during hackathon demo window |
| Security | API keys in env vars only; no keys in client JS |
| Code style | Google Style Guide (Python + TypeScript) |
| Accessibility | WCAG AA for core input + table components |

---

## 7. Out of Scope

- User authentication / OAuth
- Multi-site queries / JOINs
- CSV export
- Mobile-first layout (desktop demo only)
- Billing / rate limiting per user

---

## 8. Timeline

| Phase | Owner | Deadline |
|---|---|---|
| Story 1: Backend Core | Backend dev | Sat 12:00 IST |
| Story 2: Frontend Core | Frontend dev | Sat 18:00 IST |
| Story 3: Integration + Deploy | Both | Sun 20:00 IST |
| Demo dry-run | Both | Sun 21:00 IST |
| HackerEarth submission | Both | Sun 23:59 IST |

---

## 9. Open Questions

| # | Question | Owner | Deadline |
|---|---|---|---|
| Q1 | Does TinyFish require URL to be in `http://` format? Confirm from docs. | Backend | Story 1 |
| Q2 | What is TinyFish's max response payload size? | Backend | Story 1 |
| Q3 | Will Fireworks.ai free tier support 100 requests/day? | Backend | Story 1 |
