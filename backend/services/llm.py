"""Fireworks.ai LLM service — converts raw query to {url, goal, columns}.

Applies: @webql-backend, @google-style-guide
"""

import asyncio
import json
import os
import re

import fireworks.client
from dotenv import load_dotenv

from models.schemas import ParsedQuery

load_dotenv()

fireworks.client.api_key = os.getenv("FIREWORKS_API_KEY", "")

_MODEL = "accounts/fireworks/models/llama-v3p3-70b-instruct"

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


def _is_sql(query: str) -> bool:
    """Return True if query looks like SQL (starts with SELECT/FROM/WITH).

    Args:
        query: Raw user input string.

    Returns:
        True when the query matches common SQL patterns.
    """
    pattern = r"^\s*(SELECT|WITH|FROM)\b"
    return bool(re.match(pattern, query, re.IGNORECASE))


async def parse_query(query: str) -> ParsedQuery:
    """Call Fireworks.ai LLM to parse a user query into a structured goal.

    Args:
        query: Plain English or SQL query string from the user.

    Returns:
        ParsedQuery with url, goal, and expected column names.

    Raises:
        ValueError: If the LLM response cannot be parsed as valid JSON.
    """
    # Run synchronous Fireworks client in thread pool to avoid blocking event loop
    def _call_fireworks() -> str:
        response = fireworks.client.ChatCompletion.create(
            model=_MODEL,
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": query},
            ],
            temperature=0.1,
            max_tokens=512,
        )
        return response.choices[0].message.content.strip()

    raw = await asyncio.to_thread(_call_fireworks)

    # Strip markdown code fences if the model wrapped the JSON
    raw = re.sub(r"^```(?:json)?\s*", "", raw)
    raw = re.sub(r"\s*```$", "", raw)

    try:
        data = json.loads(raw)
    except json.JSONDecodeError as exc:
        raise ValueError(
            f"LLM returned non-JSON response. Raw output: {raw!r}"
        ) from exc

    return ParsedQuery(
        url=data.get("url", ""),
        goal=data.get("goal", ""),
        columns=data.get("columns", []),
    )
