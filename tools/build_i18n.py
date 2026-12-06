"""Builds the translation files: assets/i18n/tr.json (English source -> Turkish).

Usage:  python tools/extract_strings.py && python tools/build_i18n.py
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from translations_tr import TR  # noqa: E402


def main():
    src = os.path.join(ROOT, "tools", "strings_en.txt")
    keys = [json.loads(line) for line in open(src, encoding="utf8") if line.strip()]
    missing = [k for k in keys if k not in TR]
    unused = [k for k in TR if k not in keys]
    out_dir = os.path.join(ROOT, "assets", "i18n")
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "tr.json"), "w", encoding="utf8") as fh:
        json.dump(TR, fh, ensure_ascii=False, indent=0, sort_keys=True)
    print("tr.json:", len(TR), "translations")
    if missing:
        print("MISSING TRANSLATIONS (%d):" % len(missing))
        for k in missing:
            print("  ", json.dumps(k, ensure_ascii=False))
    if unused:
        print("unused translations: %d" % len(unused))


if __name__ == "__main__":
    main()
