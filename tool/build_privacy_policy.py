#!/usr/bin/env python3
"""Builds docs/privacy-policy.html from assets/legal/privacy_policy.md.

The Markdown file is the single source: the app shows it in-app, and the
generated HTML page is what you host and link from Google Play.
Run from the project root:  python3 tool/build_privacy_policy.py
"""
import html
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets/legal/privacy_policy.md"
OUT = ROOT / "docs/privacy-policy.html"


def inline(text: str) -> str:
    text = html.escape(text, quote=False)
    # Emails first, while the text has no tags yet.
    text = re.sub(r"(?<![\w.+-])([\w.+-]+@[\w-]+(?:\.[\w-]+)+)",
                  r'<a href="mailto:\1">\1</a>', text)
    text = re.sub(r"\[([^\]]+)\]\((https?://[^)\s]+)\)",
                  r'<a href="\2" rel="noopener">\1</a>', text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    return text


def convert(md: str) -> tuple[str, str]:
    out, para, items, title = [], [], [], "Privacy Policy"

    def flush():
        nonlocal para, items
        if para:
            out.append("<p>" + "<br>".join(inline(l) for l in para) + "</p>")
            para = []
        if items:
            out.append("<ul>" + "".join(f"<li>{inline(i)}</li>" for i in items) + "</ul>")
            items = []

    for raw in md.splitlines():
        line = raw.rstrip()
        if not line.strip():
            flush()
        elif line.startswith("# "):
            flush()
            title = line[2:].strip()
            out.append(f"<h1>{inline(title)}</h1>")
        elif line.startswith("## "):
            flush()
            out.append(f"<h2>{inline(line[3:].strip())}</h2>")
        elif line.startswith("- "):
            if para:
                flush()
            items.append(line[2:].strip())
        else:
            if items:
                flush()
            para.append(line.strip())
    flush()
    return title, "\n".join(out)


def main():
    title, body = convert(SRC.read_text(encoding="utf-8"))
    page = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)} – CV Builder Tool</title>
<style>
  :root {{ color-scheme: light dark; --ink:#16152a; --muted:#5b5a6e; --accent:#5b4be7; --line:#e6e5ef; --bg:#ffffff; }}
  @media (prefers-color-scheme: dark) {{ :root {{ --ink:#ecebf5; --muted:#a9a7bd; --accent:#a99dff; --line:#2c2b3d; --bg:#121120; }} }}
  * {{ box-sizing: border-box; }}
  body {{ margin:0; background:var(--bg); color:var(--ink); font:16px/1.65 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif; }}
  main {{ max-width:720px; margin:0 auto; padding:48px 22px 72px; }}
  h1 {{ font-size:2rem; line-height:1.2; margin:0 0 12px; letter-spacing:-.02em; }}
  h2 {{ font-size:1.2rem; margin:36px 0 8px; padding-top:20px; border-top:1px solid var(--line); }}
  p, li {{ color:var(--muted); }}
  strong {{ color:var(--ink); }}
  ul {{ padding-left:1.2em; }}
  li {{ margin:4px 0; }}
  a {{ color:var(--accent); }}
</style>
</head>
<body>
<main>
{body}
</main>
</body>
</html>
"""
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(page, encoding="utf-8")
    print(f"Wrote {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
