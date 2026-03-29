# ANALYSIS.md — WebQL Product Validation
> Role: **bmad-analyst** | Date: 2026-03-28

---

## 1. Idea Validation

### What It Is
WebQL lets users query any live website using plain English or SQL. A Fireworks.ai LLM translates the intent into a TinyFish browser-agent goal; TinyFish executes a real browser session and returns structured results rendered as a table.

### Market Signal
| Signal | Evidence |
|---|---|
| **Pain point is real** | Web scraping is a $6B industry; non-technical users are locked out |
| **Novel UX wedge** | SQL-over-websites is unexplored consumer territory |
| **LLM + agent timing** | TinyFish, Browserbase, Browse.ai all trending in 2025-26 |
| **Hackathon fit** | Clear demo-ability, "wow" factor on first use |

### Differentiator
Unlike static scrapers (Apify, ParseHub) or code-based tools (Puppeteer), WebQL:
- Requires **zero setup** from the user
- Accepts **natural language AND SQL** 
- Works on **live, dynamic pages** (handles infinite scroll, login walls TBD)

---

## 2. Risk Register

| # | Risk | Severity | Likelihood | Mitigation |
|---|---|---|---|---|
| R1 | TinyFish rate limits / cold start latency (5–15 s) | High | High | Show live streaming progress; set user expectation with spinner + step log |
| R2 | Sites block headless browsers (Cloudflare, CAPTCHA) | High | Medium | Scope demo to scraping-friendly sites (Flipkart, Amazon, etc.); document known limits |
| R3 | LLM misinterprets vague queries → bad goal string | Medium | Medium | Few-shot prompt with 5 validated examples; show generated goal to user before running |
| R4 | TinyFish returns FAILED status | Medium | High | Friendly error UI + suggested rephrasing; fallback message |
| R5 | Railway backend cold start on first request | Low | Medium | Keep-alive ping every 5 min via cron; or use Render with always-on |
| R6 | 48-hour timeline slippage | High | Medium | 3-story scope (backend core → frontend core → integration); hard-cut scope after Story 2 |
| R7 | Supabase latency for query history | Low | Low | Optional feature; defer to post-hackathon |

---

## 3. MVP Scope Decision

**IN SCOPE (48h)**
- Plain English query input
- SQL query input (parsed to natural language goal by LLM)
- Single-site navigation via TinyFish
- Results table (auto-columns from JSON response)
- Live streaming status log
- Basic query history (Supabase, optional)

**OUT OF SCOPE**
- Authentication / login pass-through to target sites
- Multi-site JOIN queries
- Export to CSV/Excel (post-launch)
- User accounts / saved queries

---

## 4. Go/No-Go

> ✅ **GO** — Strong demo value, technically feasible in 48h with the chosen stack, real differentiator. Risks are mitigated at the UX layer. Proceed to PRD.
