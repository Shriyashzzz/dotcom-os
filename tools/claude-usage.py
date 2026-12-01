#!/usr/bin/env python3
"""Token usage for Claude Code on this computer, for `dotcom claude`.

Reads the session logs Claude Code keeps in ~/.claude/projects (or
$CLAUDE_CONFIG_DIR/projects), counts the tokens of every reply, and prints
key=value lines the zsh theme reads. A cache keeps the per-file totals, so
only logs that changed are read again.

It also reads ~/.config/dotcom-os/claude-limits, which the dotcom.os plugin for
Claude Code writes, and formats when the limits reset.

Nothing leaves your computer.
"""

import json
import os
import sys
import time
from datetime import datetime, timedelta

CACHE_VERSION = 2


def config_dir():
    return os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")


def cache_path():
    base = os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache")
    return os.path.join(base, "dotcom-os", "claude-usage.json")


def claude_dir():
    return os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")


def log_files():
    root = os.path.join(claude_dir(), "projects")
    for folder, _, names in os.walk(root):
        for name in names:
            if name.endswith(".jsonl"):
                yield os.path.join(folder, name)


def parse_time(stamp):
    try:
        return datetime.fromisoformat(stamp.replace("Z", "+00:00")).timestamp()
    except (AttributeError, ValueError):
        return None


def read_log(path):
    """Every reply in one log: [time, model, input, output, cache write, cache read, id]."""
    entries = []
    with open(path, "r", encoding="utf-8", errors="replace") as handle:
        for line in handle:
            if '"usage"' not in line or '"assistant"' not in line:
                continue
            try:
                record = json.loads(line)
            except ValueError:
                continue
            message = record.get("message") or {}
            usage = message.get("usage")
            if record.get("type") != "assistant" or not isinstance(usage, dict):
                continue
            when = parse_time(record.get("timestamp", ""))
            if when is None:
                continue
            key = f'{message.get("id", "")}:{record.get("requestId", "")}'
            entries.append([
                when,
                message.get("model", "unknown"),
                int(usage.get("input_tokens") or 0),
                int(usage.get("output_tokens") or 0),
                int(usage.get("cache_creation_input_tokens") or 0),
                int(usage.get("cache_read_input_tokens") or 0),
                key,
            ])
    return entries


def load_cache():
    try:
        with open(cache_path(), "r", encoding="utf-8") as handle:
            data = json.load(handle)
        if data.get("version") == CACHE_VERSION:
            return data
    except (OSError, ValueError):
        pass
    return {"version": CACHE_VERSION, "files": {}}


def save_cache(data):
    path = cache_path()
    os.makedirs(os.path.dirname(path), exist_ok=True)
    temp = path + ".tmp"
    with open(temp, "w", encoding="utf-8") as handle:
        json.dump(data, handle)
    os.replace(temp, path)


def read_limits():
    limits = {}
    try:
        with open(os.path.join(config_dir(), "dotcom-os", "claude-limits"), encoding="utf-8") as handle:
            for line in handle:
                if "=" in line:
                    key, value = line.rstrip("\n").split("=", 1)
                    limits[key] = value
    except OSError:
        pass
    return limits


def when_resets(stamp):
    moment = parse_time(stamp or "")
    if moment is None:
        return ""
    at = datetime.fromtimestamp(moment)
    clock = at.strftime("%I:%M%p").lstrip("0").lower()
    if moment - time.time() < 20 * 3600:
        return clock
    return at.strftime("%a ") + clock


def main():
    cache = load_cache()
    seen_files = {}
    changed = False

    for path in log_files():
        try:
            stat = os.stat(path)
        except OSError:
            continue
        stamp = [stat.st_mtime, stat.st_size]
        old = cache["files"].get(path)
        if old and old.get("stamp") == stamp:
            seen_files[path] = old
            continue
        try:
            seen_files[path] = {"stamp": stamp, "entries": read_log(path)}
            changed = True
        except OSError:
            continue

    if changed or len(seen_files) != len(cache["files"]):
        cache["files"] = seen_files
        save_cache(cache)

    now = time.time()
    midnight = datetime.now().replace(hour=0, minute=0, second=0, microsecond=0).timestamp()
    windows = {"h5": now - 5 * 3600, "today": midnight, "d7": now - 7 * 86400}
    sums = {name: 0 for name in windows}
    total = {"in": 0, "out": 0, "cw": 0, "cr": 0}
    models = {}
    days = {}
    first = None
    seen = set()
    replies = 0

    for info in seen_files.values():
        for when, model, tin, tout, cw, cr, key in info["entries"]:
            if key != ":" and key in seen:
                continue  # the same reply logged twice, e.g. in a resumed session
            seen.add(key)
            tokens = tin + tout + cw + cr
            replies += 1
            total["in"] += tin
            total["out"] += tout
            total["cw"] += cw
            total["cr"] += cr
            models[model] = models.get(model, 0) + tokens
            day = datetime.fromtimestamp(when).strftime("%Y-%m-%d")
            days[day] = days.get(day, 0) + tokens
            first = when if first is None else min(first, when)
            for name, since in windows.items():
                if when >= since:
                    sums[name] += tokens

    all_tokens = sum(total.values())
    out = {
        "total_tokens": all_tokens,
        "total_input": total["in"],
        "total_output": total["out"],
        "total_cache_write": total["cw"],
        "total_cache_read": total["cr"],
        "h5_tokens": sums["h5"],
        "today_tokens": sums["today"],
        "d7_tokens": sums["d7"],
        "replies": replies,
        "sessions": len(seen_files),
        "first_day": datetime.fromtimestamp(first).strftime("%b %d, %Y") if first else "",
        "burn_per_hour": sums["d7"] // (7 * 24),
    }
    real_models = {m: t for m, t in models.items() if m and not m.startswith("<")}
    if real_models:
        top = max(real_models, key=real_models.get)
        out["top_model"] = top
        out["top_model_tokens"] = real_models[top]
    if days:
        peak = max(days, key=days.get)
        out["peak_day"] = datetime.strptime(peak, "%Y-%m-%d").strftime("%b %d, %Y")
        out["peak_day_tokens"] = days[peak]

    limits = read_limits()
    if limits:
        updated = int(limits.get("updated", "0") or 0) / 1000
        out["limits_age_min"] = int((now - updated) // 60) if updated else ""
        for kind in ("five_hour", "seven_day"):
            if kind in limits:
                out[kind] = limits[kind]
                out[kind + "_resets"] = when_resets(limits.get(kind + "_resets"))
        if "context" in limits:
            out["context"] = limits["context"]

    for key, value in out.items():
        print(f"{key}={value}")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)
