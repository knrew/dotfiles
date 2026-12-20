#!/usr/bin/env python3
import json
import re
import sys
from datetime import datetime, timedelta


def model_name(state):
    model = state.get("model") or {}
    name = model.get("display_name") or model.get("id") or "Antigravity"
    effort = model.get("effort")
    if effort and not name.casefold().endswith(f"({effort})".casefold()):
        name = f"{name} ({effort})"
    return name


def quota_label(bucket):
    normalized = bucket.lower().replace("_", "-")
    match = re.fullmatch(r"(.*?)(?:-)?(five-hour|5-hour|5h|5hr|weekly|7-day|7d)", normalized)
    if not match:
        return bucket, None, 2

    group, period = match.groups()
    group = group.rstrip("-")
    if group == "gemini":
        group = "Gemini"
    elif group in {"claude", "gpt", "claude-gpt", "claude-and-gpt"}:
        group = "Claude/GPT"
    label = "7d" if period in {"weekly", "7-day", "7d"} else "5h"
    return f"{group} {label}".strip(), group, 0 if label == "5h" else 1


def reset_label(quota, period):
    reset = quota.get("reset_time")
    try:
        if reset:
            date = datetime.fromisoformat(reset.replace("Z", "+00:00")).astimezone()
        elif isinstance(quota.get("reset_in_seconds"), (int, float)):
            date = datetime.now().astimezone() + timedelta(seconds=quota["reset_in_seconds"])
        else:
            return ""
        return date.strftime("%H:%M" if period == 0 else "%-m/%-d %H:%M")
    except (ValueError, OverflowError, TypeError):
        return ""


def quota_metrics(state, name):
    metrics = []
    active_group = "Claude/GPT" if re.search(r"claude|gpt", name, re.I) else "Gemini"
    for bucket, quota in (state.get("quota") or {}).items():
        if not isinstance(quota, dict) or quota.get("disabled"):
            continue
        fraction = quota.get("remaining_fraction")
        amount = quota.get("remaining_amount")
        if isinstance(fraction, (int, float)):
            remaining = f"{fraction * 100:.0f}%"
        elif isinstance(amount, (int, float)):
            remaining = f"{amount:g}"
        else:
            continue
        label, group, period = quota_label(bucket)
        reset = reset_label(quota, period)
        metric = f"{label} {remaining}" + (f" ({reset})" if reset else "")
        metrics.append((group != active_group, group or bucket, period, metric))
    return [metric for _, _, _, metric in sorted(metrics)]


def render(state):
    name = model_name(state)
    remaining = (state.get("context_window") or {}).get("remaining_percentage")
    ctx = f"{remaining:.0f}%" if isinstance(remaining, (int, float)) else "--"
    return f"{name} | Remaining: " + " / ".join([f"Ctx {ctx}", *quota_metrics(state, name)])


try:
    print(render(json.load(sys.stdin)))
except (ValueError, TypeError, AttributeError):
    print("Antigravity | Remaining: Ctx --")
