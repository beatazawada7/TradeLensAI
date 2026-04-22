from __future__ import annotations
import json

from openai import OpenAI

from ..config import settings
from .analytics import summarize_trades

SYSTEM_PROMPT = """You are TradeLens AI, a trading performance coach.
Return JSON only with keys: summary, strengths, weaknesses, actions.
Do not provide financial advice or suggest specific stocks.
Focus on execution quality, behavior patterns, and trader discipline.
"""


def generate_coaching(trades: list) -> dict:
    summary = summarize_trades(trades)

    if not settings.openai_api_key:
        return {
            "summary": "No AI key configured. Showing local coaching fallback.",
            "strengths": ["You are capturing structured trade history."],
            "weaknesses": ["AI-generated pattern analysis is disabled."],
            "actions": ["Set OPENAI_API_KEY to enable coaching insights."],
            "metadata": {"source": "fallback", "analytics": summary},
        }

    client = OpenAI(api_key=settings.openai_api_key)

    response = client.responses.create(
        model=settings.openai_model,
        input=[
            {"role": "system", "content": SYSTEM_PROMPT},
            {
                "role": "user",
                "content": f"Generate coaching insights from this analytics JSON: {json.dumps(summary)}",
            },
        ],
        text={
            "format": {
                "type": "json_schema",
                "name": "trade_coaching",
                "schema": {
                    "type": "object",
                    "additionalProperties": False,
                    "properties": {
                        "summary": {"type": "string"},
                        "strengths": {"type": "array", "items": {"type": "string"}},
                        "weaknesses": {"type": "array", "items": {"type": "string"}},
                        "actions": {"type": "array", "items": {"type": "string"}},
                    },
                    "required": ["summary", "strengths", "weaknesses", "actions"],
                },
            }
        },
    )
    parsed = json.loads(response.output_text)
    parsed["metadata"] = {"source": "openai", "analytics": summary}
    return parsed
