#!/usr/bin/env python3
"""Repo quality & safety checks (no dependencies).

Checks:
 1. Relative markdown links resolve.
 2. Every getElementById/$("...") in app.js exists in sibling index.html.
 3. No real-looking secrets (long API-key/token patterns, private-key blocks).
 4. No unexpectedly large tracked files (> 5 MB) that might be accidental exports.

Run locally:  python3 tools/check-repo.py
This script also runs in GitHub Actions on every push/PR.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAILURES = []

SECRET_PATTERNS = [
    (re.compile(r"sk-[A-Za-z0-9_\-]{20,}"), "OpenAI-style API key"),
    (re.compile(r"ghp_[A-Za-z0-9]{20,}"), "GitHub token"),
    (re.compile(r"AKIA[0-9A-Z]{12,}"), "AWS access key id"),
    (re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"), "private key block"),
    (re.compile(r"\bBearer\s+[A-Za-z0-9_\-\.]{20,}"), "bearer token"),
]
TEXT_SUFFIXES = {".md", ".js", ".html", ".css", ".ps1", ".bat", ".py", ".yml", ".yaml", ".txt", ".json"}
# Lines that talk ABOUT secrets (docs/tests) rather than containing one.
ALLOW_LINE = re.compile(r"example|fake|placeholder|REMOVED|your[_-]|abc123|123456789012|pattern", re.I)


def iter_files():
    for path in ROOT.rglob("*"):
        if ".git" in path.parts or not path.is_file():
            continue
        yield path


def check_links(files):
    broken = 0
    for md in [f for f in files if f.suffix == ".md"]:
        text = md.read_text(errors="ignore")
        for url in re.findall(r"\[[^\]]*\]\(([^)]+)\)", text):
            url = url.strip()
            if url.startswith(("http", "mailto:", "#")):
                continue
            target = url.split("#")[0]
            if target and not (md.parent / target).exists():
                print(f"BROKEN LINK: {md.relative_to(ROOT)} -> {url}")
                broken += 1
    print(f"markdown links: {'OK' if broken == 0 else str(broken) + ' broken'}")
    return broken


def check_ids(files):
    missing_total = 0
    for js in [f for f in files if f.name == "app.js"]:
        html_path = js.parent / "index.html"
        if not html_path.exists():
            print(f"MISSING HTML for {js.relative_to(ROOT)}")
            missing_total += 1
            continue
        html = html_path.read_text(errors="ignore")
        code = js.read_text(errors="ignore")
        ids = set(re.findall(r'getElementById\(["\']([\w-]+)["\']\)', code))
        ids |= set(re.findall(r'\$\("([\w-]+)"\)', code))
        missing = [i for i in ids if f'id="{i}"' not in html]
        if missing:
            print(f"MISSING IDS in {js.parent.name}: {sorted(missing)}")
            missing_total += len(missing)
    print(f"html/js id wiring: {'OK' if missing_total == 0 else str(missing_total) + ' missing'}")
    return missing_total


def check_secrets(files):
    hits = 0
    for path in files:
        if path == Path(__file__).resolve() or path.suffix not in TEXT_SUFFIXES:
            continue
        try:
            lines = path.read_text(errors="ignore").splitlines()
        except OSError:
            continue
        for lineno, line in enumerate(lines, 1):
            if ALLOW_LINE.search(line):
                continue
            for pattern, label in SECRET_PATTERNS:
                if pattern.search(line):
                    print(f"POSSIBLE SECRET ({label}): {path.relative_to(ROOT)}:{lineno}")
                    hits += 1
    print(f"secret scan: {'OK' if hits == 0 else str(hits) + ' hit(s)'}")
    return hits


def check_sizes(files):
    big = [f for f in files if f.stat().st_size > 5 * 1024 * 1024]
    for f in big:
        print(f"LARGE FILE (>5MB): {f.relative_to(ROOT)} ({f.stat().st_size // (1024 * 1024)} MB)")
    print(f"large-file scan: {'OK' if not big else str(len(big)) + ' large file(s)'}")
    return len(big)


def main():
    files = list(iter_files())
    total = check_links(files) + check_ids(files) + check_secrets(files) + check_sizes(files)
    if total:
        print(f"\nFAILED: {total} issue(s). Fix them, or if a hit is a false positive, document why in the PR.")
        return 1
    print("\nALL CHECKS PASSED ✅")
    return 0


if __name__ == "__main__":
    sys.exit(main())
