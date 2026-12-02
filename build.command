#!/usr/bin/env python3
"""Scan posts/*.markdown -> posts.json

Usage:  double-click build.command  (or: ./build.command)
After editing a post or dropping in a new one, run this once and refresh.
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
POSTS_DIR = os.path.join(ROOT, "posts")
OUT = os.path.join(ROOT, "posts.json")

FM_RE = re.compile(r"^---\s*\n(.*?)\n---\s*\n?", re.S)


def parse_front_matter(text):
    m = FM_RE.match(text)
    if not m:
        return {}, text
    raw, body = m.group(1), text[m.end():]
    data, key, buf = {}, None, []

    def flush():
        if key and buf:
            data[key] = buf[:]

    for line in raw.splitlines():
        if re.match(r"^[A-Za-z0-9_-]+\s*:", line):
            flush()
            key, buf = line.split(":", 1)[0].strip(), []
            val = line.split(":", 1)[1].strip()
            if val:
                data[key] = val.strip("\"'")
                key, buf = None, []
        elif key and re.match(r"^\s*-\s+", line):
            buf.append(re.sub(r"^\s*-\s+", "", line).strip().strip("\"'"))
        elif key and line.strip():
            data[key] = line.strip().strip("\"'")
            key, buf = None, []
    flush()
    return data, body


def excerpt(body, limit=110):
    s = body
    s = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", s)          # images
    s = re.sub(r"```.*?```", "", s, flags=re.S)         # code fences
    s = re.sub(r"<[^>]+>", "", s)                       # html tags
    s = re.sub(r"^\s{0,3}#{1,6}\s+.*$", "", s, flags=re.M)  # headings
    s = re.sub(r"^\s{0,3}>.*$", "", s, flags=re.M)      # blockquotes
    s = re.sub(r"[*_`\[\]]", "", s)
    s = re.sub(r"\(\s*https?://\S*?\s*\)", "", s)
    s = re.sub(r"https?://\S+", "", s)
    s = re.sub(r"\s+", "", s)
    return s[:limit]


def main():
    if not os.path.isdir(POSTS_DIR):
        sys.exit("posts/ not found")
    posts = []
    for fn in sorted(os.listdir(POSTS_DIR)):
        if not fn.endswith((".markdown", ".md")):
            continue
        path = os.path.join(POSTS_DIR, fn)
        with open(path, encoding="utf-8") as f:
            text = f.read()
        fm, body = parse_front_matter(text)
        slug = os.path.splitext(fn)[0]
        date = str(fm.get("date", "")).strip()
        title = str(fm.get("title", slug)).strip()
        tags = fm.get("tags") or []
        if isinstance(tags, str):
            tags = [t.strip() for t in tags.split(",") if t.strip()]
        posts.append({
            "slug": slug,
            "file": "posts/" + fn,
            "title": title,
            "subtitle": str(fm.get("subtitle", "")).strip(),
            "date": date,
            "year": date[:4] if len(date) >= 4 else "",
            "tags": tags,
            "headerImg": str(fm.get("header-img", "")).strip(),
            "excerpt": excerpt(body),
        })

    # newest first; fall back to slug (dates are slug-prefixed) when date is odd
    posts.sort(key=lambda p: (p["date"], p["slug"]), reverse=True)

    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(posts, f, ensure_ascii=False, indent=1)

    tags = {}
    for p in posts:
        for t in p["tags"]:
            tags[t] = tags.get(t, 0) + 1
    print(f"built {len(posts)} posts -> posts.json")
    print("tags:", ", ".join(f"{k}({v})" for k, v in sorted(tags.items(), key=lambda x: -x[1])))


def pause_if_tty():
    # double-clicked .command files close their Terminal window on exit;
    # wait for Enter so the output can be read
    if sys.stdin.isatty() and not os.environ.get("NO_PAUSE"):
        try:
            input("\nDone. Press Enter to close...")
        except (EOFError, KeyboardInterrupt):
            pass


if __name__ == "__main__":
    main()
    pause_if_tty()
