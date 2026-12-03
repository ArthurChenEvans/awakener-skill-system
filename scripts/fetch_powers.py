#!/usr/bin/env python3
"""
Download every power article from the Superpower Wiki (powerlisting.fandom.com)
as raw wikitext, one file per page.

Usage:
    python3 fetch_powers.py              # saves into ./pages
    python3 fetch_powers.py --out data   # custom output folder

Safe to stop (Ctrl+C) and re-run. Progress is kept in state.json, so it
resumes from the last finished batch.
"""

import argparse
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API_URL = "https://powerlisting.fandom.com/api.php"
USER_AGENT = "PowerlistingLocalArchive/1.0 (personal offline copy; contact: your-email@example.com)"
BATCH_SIZE = 50          # MediaWiki max pages-with-content per request for normal users
DELAY_SECONDS = 1.0      # pause between requests
MAX_RETRIES = 6


def safe_filename(title: str) -> str:
    """Turn a page title into a filesystem-safe filename."""
    name = re.sub(r'[\\/:*?"<>|]', "_", title).strip()
    return (name or "_untitled")[:200] + ".wiki"


def api_get(params: dict) -> dict:
    """GET the API with retries, exponential backoff and maxlag handling."""
    query = urllib.parse.urlencode(params)
    request = urllib.request.Request(f"{API_URL}?{query}", headers={"User-Agent": USER_AGENT})
    wait = 5.0

    for attempt in range(1, MAX_RETRIES + 1):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                data = json.loads(response.read().decode("utf-8"))

            error = data.get("error", {})
            if error.get("code") == "maxlag":
                print(f"  server busy (maxlag), waiting {wait:.0f}s")
                time.sleep(wait)
                wait *= 2
                continue
            if error:
                raise RuntimeError(f"API error: {error}")
            return data

        except urllib.error.HTTPError as http_error:
            if http_error.code in (429, 500, 502, 503, 504):
                retry_after = http_error.headers.get("Retry-After")
                pause = float(retry_after) if retry_after and retry_after.isdigit() else wait
                print(f"  HTTP {http_error.code}, retry {attempt}/{MAX_RETRIES} in {pause:.0f}s")
                time.sleep(pause)
                wait *= 2
                continue
            raise
        except (urllib.error.URLError, TimeoutError) as network_error:
            print(f"  network error ({network_error}), retry {attempt}/{MAX_RETRIES} in {wait:.0f}s")
            time.sleep(wait)
            wait *= 2

    raise RuntimeError("Gave up after too many retries")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--out", default="pages", help="output folder (default: pages)")
    args = parser.parse_args()

    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    state_path = out_dir / "state.json"
    index_path = out_dir / "index.jsonl"

    state = json.loads(state_path.read_text()) if state_path.exists() else {"continue": {}, "saved": 0}
    if state.get("done"):
        print("Already finished. Delete state.json to start over.")
        return

    base_params = {
        "action": "query",
        "format": "json",
        "formatversion": "2",
        "generator": "allpages",
        "gapnamespace": "0",               # articles only
        "gapfilterredir": "nonredirects",  # skip redirect pages
        "gaplimit": str(BATCH_SIZE),
        "prop": "revisions",
        "rvprop": "content|timestamp",
        "rvslots": "main",
        "maxlag": "5",
    }

    batch_number = 0
    while True:
        params = {**base_params, **state["continue"]}
        data = api_get(params)
        pages = data.get("query", {}).get("pages", [])

        with index_path.open("a", encoding="utf-8") as index_file:
            for page in pages:
                revisions = page.get("revisions")
                if not revisions:
                    continue
                revision = revisions[0]
                content = revision.get("slots", {}).get("main", {}).get("content", "")
                filename = safe_filename(page["title"])
                (out_dir / filename).write_text(content, encoding="utf-8")
                index_file.write(json.dumps({
                    "pageid": page["pageid"],
                    "title": page["title"],
                    "file": filename,
                    "timestamp": revision.get("timestamp"),
                }) + "\n")
                state["saved"] += 1

        batch_number += 1
        last_title = pages[-1]["title"] if pages else "-"
        print(f"batch {batch_number}: {len(pages)} pages (total {state['saved']}), last: {last_title}")

        if "continue" in data:
            state["continue"] = data["continue"]
            state_path.write_text(json.dumps(state))
            time.sleep(DELAY_SECONDS)
        else:
            state["done"] = True
            state_path.write_text(json.dumps(state))
            print(f"Done. {state['saved']} pages saved to {out_dir.resolve()}")
            break


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nStopped. Re-run to resume.")
        sys.exit(1)
