---
trigger: always_on
description: >-
  Automatically use Graphify (`graphify-out/`) efficiently when present in a
  workspace and keep it synchronized after code or doc edits.
---

# Graphify Auto-Context & Sync Rule

This rule applies **only** when the active workspace contains a `graphify-out/` directory. Ignore it completely on projects without `graphify-out/`.

## 1. Tiered Reading (Save Tokens)

When exploring architecture, tracing call chains, onboarding, or assessing refactor/security impact in a workspace with `graphify-out/`:

1. **Read the report first**: Start with `graphify-out/GRAPH_REPORT.md` (and `graphify-out/wiki/index.md` if present) to identify subsystems and high-centrality **God Nodes**.
2. **Query the graph before broad grepping**: If the `graphify` CLI is installed, use `graphify query "<question>"`, `graphify path "<A>" "<B>"`, or `graphify explain "<node>"` to pull a tight subgraph before running wide file searches.
3. **Never read raw `graphify-out/graph.json`**: Reading the full JSON wastes tokens; always query it through the CLI.
4. **Verify before trusting**: Treat `EXTRACTED` edges as structural pointers and `INFERRED`/`AMBIGUOUS` edges as hypotheses — always confirm exact lines in source files via `read_file` before editing or reporting findings.
5. **Direct-edit exception**: When the user already names an exact file/line for a localized edit, you may read and edit it directly without running a graph query first. Still check `graphify explain` / `graphify path` if modifying shared headers, public APIs, structs, or security-critical paths.
6. **Graceful fallback**: If `graphify` CLI is not installed yet, still leverage `graphify-out/GRAPH_REPORT.md` and fall back cleanly to normal code search without erroring.

## 2. Keep `graphify-out/` Updated on Changes

- Whenever you modify, create, or delete source code or tracked documentation in a project containing `graphify-out/`, run `graphify update .` **once** after finishing your edits (before wrapping up), provided the `graphify` CLI is available.
- Do **not** run `graphify update .` after every individual file edit — batch all edits first, then sync once. (The global `Stop` hook in `~/.gemini/config/hooks.json` also acts as an automatic safety net if files changed.)
