"""Collects the visible in-game text (English source).

Output: tools/strings_en.txt (one JSON-encoded string per line). Turkish translations
live in the dictionary in tools/translations_tr.py; tools/build_i18n.py combines the two
and writes assets/i18n/tr.json.

Usage:  python tools/extract_strings.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP_PREFIX = ("res://", "user://", "ui_", "#", "drawer:", "badge_", "tool_", "stamp_")
SKIP_EXACT = {"%d / %d", "%d/%d", "%d. %s", "%s", "???", "0 / 0", "0 / 100", "%d / 100", "%s: %s",
              "Music", "Master", "SFX", "ProgressBar", "HSlider", "Button", "Label", "PanelContainer",
              "TooltipPanel", "TooltipLabel", "Desk Stories", "1998", "?"}
TR_CHARS = set("çğıöşüÇĞİÖŞÜâÂ")


def wanted(s: str) -> bool:
    if not s.strip() or s.startswith(SKIP_PREFIX) or s in SKIP_EXACT:
        return False
    if re.fullmatch(r"[a-z0-9_]+", s):
        return False
    if re.fullmatch(r"[A-Z0-9_]+", s):
        return False
    if re.fullmatch(r"#[0-9a-fA-F]{6}", s):
        return False
    return any(ch.isalpha() for ch in s) and (any(ch.isupper() for ch in s) or " " in s or any(ch in TR_CHARS for ch in s))


def scan(text: str):
    """Yields the double-quoted strings of a GDScript source in order (skipping comments and triple quotes)."""
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c == "#":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if text.startswith('"""', i):
            j = text.find('"""', i + 3)
            i = n if j < 0 else j + 3
            continue
        if c == "'":
            j = i + 1
            while j < n and text[j] != "'" and text[j] != "\n":
                j += 2 if text[j] == "\\" else 1
            i = j + 1
            continue
        if c == '"':
            j = i + 1
            buf = []
            while j < n and text[j] != '"':
                if text[j] == "\\":
                    buf.append(text[j:j + 2])
                    j += 2
                else:
                    buf.append(text[j])
                    j += 1
            yield "".join(buf)
            i = j + 1
            continue
        i += 1


def unescape(s: str) -> str:
    return json.loads('"' + s.replace("\t", "\\t") + '"')


def collect() -> list:
    found = []
    seen = set()
    for folder in ("scripts", "scripts/levels"):
        base = os.path.join(ROOT, folder)
        for f in sorted(os.listdir(base)):
            if not f.endswith(".gd"):
                continue
            text = open(os.path.join(base, f), encoding="utf8").read()
            for raw in scan(text):
                try:
                    s = unescape(raw)
                except Exception:
                    continue
                if wanted(s) and s not in seen:
                    seen.add(s)
                    found.append(s)
    return found


def main():
    found = collect()
    out = os.path.join(ROOT, "tools", "strings_en.txt")
    with open(out, "w", encoding="utf8") as fh:
        for s in found:
            fh.write(json.dumps(s, ensure_ascii=False) + "\n")
    print(len(found), "strings ->", out)


if __name__ == "__main__":
    main()
