#!/usr/bin/python3
"""Antigravity Stop hook: runs `graphify update .` at the end of a turn ONLY when:
  1. Active workspace contains `graphify-out/`
  2. `graphify` CLI is installed
  3. Workspace files outside `graphify-out/` actually changed since the last graph sync
Skips duplicate updates if the agent already ran `graphify update .` during the turn.
Always prints valid `{}` JSON on stdout so the agent loop terminates cleanly.
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys


SKIP_REASONS = {
    "USER_CANCELED",
    "ERROR",
    "MAX_TOKEN_BUDGET_EXCEEDED",
}

NON_GIT_SKIP_DIRS = {
    "graphify-out", ".git", "node_modules", ".venv", "venv",
    "__pycache__", "build", "dist", "csrc",
}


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


def resolve_graphify_cli():
    found = shutil.which("graphify")
    if found:
        return found
    local_bin = os.path.expanduser("~/.local/bin/graphify")
    if os.path.isfile(local_bin) and os.access(local_bin, os.X_OK):
        return local_bin
    return None


def latest_graph_mtime(graph_dir):
    latest = 0.0
    for name in ("graph.json", "manifest.json", "GRAPH_REPORT.md"):
        p = os.path.join(graph_dir, name)
        if os.path.isfile(p):
            try:
                latest = max(latest, os.path.getmtime(p))
            except OSError:
                pass
    return latest


def inspect_workspace(root):
    """Return (fingerprint, max_changed_mtime, has_deletions) excluding graphify-out/."""
    git_dir = os.path.join(root, ".git")
    hasher = hashlib.sha256()
    max_mtime = 0.0
    has_deletions = False

    if os.path.exists(git_dir):
        try:
            head = subprocess.run(
                ["git", "-C", root, "rev-parse", "HEAD"],
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
                timeout=3,
            )
            hasher.update(head.stdout.encode("utf-8", errors="ignore"))

            commit_ts = subprocess.run(
                ["git", "-C", root, "show", "-s", "--format=%ct", "HEAD"],
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
                timeout=3,
            )
            if commit_ts.stdout.strip().isdigit():
                max_mtime = max(max_mtime, float(commit_ts.stdout.strip()))

            status = subprocess.run(
                [
                    "git", "-C", root, "status", "--porcelain", "-uall",
                    "--", ".", ":!graphify-out", ":!graphify-out/**",
                ],
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
                timeout=5,
            )
            lines = sorted(l for l in status.stdout.splitlines() if l.strip())
            for line in lines:
                hasher.update(line.encode("utf-8", errors="ignore"))
                code = line[:2]
                if "D" in code:
                    has_deletions = True
                rel = line[3:].strip()
                if " -> " in rel:
                    rel = rel.split(" -> ", 1)[1]
                rel = rel.strip('"')
                full = os.path.join(root, rel)
                if os.path.exists(full):
                    try:
                        st = os.stat(full)
                        max_mtime = max(max_mtime, st.st_mtime)
                        hasher.update(f"{st.st_mtime_ns}:{st.st_size}".encode())
                    except OSError:
                        pass
            return "git:" + hasher.hexdigest(), max_mtime, has_deletions
        except Exception:
            pass

    count = 0
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in NON_GIT_SKIP_DIRS)
        for fn in sorted(filenames):
            full = os.path.join(dirpath, fn)
            try:
                st = os.stat(full)
                max_mtime = max(max_mtime, st.st_mtime)
                rel = os.path.relpath(full, root)
                hasher.update(f"{rel}:{st.st_mtime_ns}:{st.st_size}\n".encode())
            except OSError:
                pass
            count += 1
            if count > 20000:
                return None, 0.0, False
    return "fs:" + hasher.hexdigest(), max_mtime, False


def write_state(path, value):
    try:
        with open(path, "w", encoding="utf-8") as f:
            f.write(value + "\n")
    except OSError:
        pass


def main():
    raw = sys.stdin.read().strip()
    payload = {}
    if raw:
        try:
            payload = json.loads(raw)
        except Exception:
            print("{}")
            return

    if payload.get("terminationReason") in SKIP_REASONS:
        print("{}")
        return

    cli = resolve_graphify_cli()
    if not cli:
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
    state_file = os.path.join(graph_dir, ".agy-last-sync")
    log_file = os.path.join(graph_dir, ".agy-hook.log")

    fp, max_changed_mtime, has_deletions = inspect_workspace(root)
    if fp is None:
        print("{}")
        return

    prev_fp = ""
    if os.path.isfile(state_file):
        try:
            with open(state_file, "r", encoding="utf-8") as f:
                prev_fp = f.read().strip()
        except OSError:
            pass

    if fp == prev_fp:
        print("{}")
        return

    graph_mtime = latest_graph_mtime(graph_dir)
    if graph_mtime > 0 and not has_deletions and max_changed_mtime <= graph_mtime:
        write_state(state_file, fp)
        print("{}")
        return

    try:
        with open(log_file, "a", encoding="utf-8") as lf:
            proc = subprocess.run(
                [cli, "update", "."],
                cwd=root,
                stdout=lf,
                stderr=lf,
                timeout=20,
            )
        if proc.returncode == 0:
            write_state(state_file, fp)
    except Exception as exc:
        try:
            with open(log_file, "a", encoding="utf-8") as lf:
                lf.write(f"[graphify-stop-sync] error: {exc}\n")
        except OSError:
            pass

    print("{}")


if __name__ == "__main__":
    main()
