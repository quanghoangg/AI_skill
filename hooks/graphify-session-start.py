#!/usr/bin/python3
"""Antigravity SessionStart hook: detects `graphify-out/` in the active workspace
and injects a concise 1-line notice only when present. Zero output noise otherwise.
"""
import json
import os
import shutil
import sys


def find_graphify_root(candidates):
    for base in candidates:
        if not base or not os.path.isdir(base):
            continue
        cur = os.path.abspath(base)
        while True:
            if os.path.isdir(os.path.join(cur, "graphify-out")):
                return cur
            if os.path.exists(os.path.join(cur, ".git")):
                break
            parent = os.path.dirname(cur)
            if parent == cur:
                break
            cur = parent
    return None


def has_graphify_cli():
    if shutil.which("graphify"):
        return True
    local_bin = os.path.expanduser("~/.local/bin/graphify")
    return os.path.isfile(local_bin) and os.access(local_bin, os.X_OK)


def main():
    raw = sys.stdin.read().strip()
    payload = {}
    if raw:
        try:
            payload = json.loads(raw)
        except Exception:
            print("{}")
            return

    candidates = []
    if payload.get("cwd"):
        candidates.append(payload["cwd"])
    for p in payload.get("workspacePaths") or []:
        if p not in candidates:
            candidates.append(p)

    root = find_graphify_root(candidates)
    if not root:
        print("{}")
        return

    graph_dir = os.path.join(root, "graphify-out")
    has_report = os.path.isfile(os.path.join(graph_dir, "GRAPH_REPORT.md"))
    has_wiki = os.path.isfile(os.path.join(graph_dir, "wiki", "index.md"))
    cli_ok = has_graphify_cli()

    parts = [f"Knowledge graph detected at `{graph_dir}`"]
    parts.append(f"CLI: {'installed' if cli_ok else 'not installed'}")
    if has_report:
        parts.append("report: `graphify-out/GRAPH_REPORT.md`")
    if has_wiki:
        parts.append("wiki: `graphify-out/wiki/index.md`")

    hint = (
        "Use `GRAPH_REPORT.md` and `graphify query|path|explain` before broad grepping; "
        "never read raw `graph.json`."
        if cli_ok
        else "Read `GRAPH_REPORT.md` first for orientation (CLI not yet installed; "
        "use skill `graphify` when ready to install)."
    )

    msg = f"[Graphify] {'; '.join(parts)}. {hint}"
    print(json.dumps({
        "injectSteps": [
            {
                "systemMessage": {
                    "systemMessage": msg
                }
            }
        ]
    }))


if __name__ == "__main__":
    main()
