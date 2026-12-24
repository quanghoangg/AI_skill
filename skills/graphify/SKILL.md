---
name: graphify
description: >-
  Local knowledge-graph workflow for codebases and technical docs using Graphify
  (`graphifyy`). Use when the user asks to build, inspect, query, trace paths,
  check blast radius / God Nodes, or update a project knowledge graph in
  `graphify-out/`, or to install Graphify CLI on Linux. Triggers on 'graphify',
  '/graphify', 'knowledge graph', 'bản đồ codebase', 'god nodes', 'blast radius
  graph', 'cập nhật graph', or 'graphify-out'.
---

# Graphify Knowledge Graph (`agy` CLI Edition)

Workflow for turning a repository (code, Markdown, PDF specs, SQL schemas, diagrams) into a local, queryable knowledge graph inside `graphify-out/` so Antigravity can map architecture and blast radius without grepping the entire codebase from scratch.

## Prerequisites & Quick Install

Check if `graphify` is available:
```bash
command -v graphify || ls -l ~/.local/bin/graphify
```

If **not installed yet**, either:
- Run the bundled Python 3.12 isolated installer:
  ```bash
  ~/.gemini/config/skills/graphify/scripts/install_graphify.sh
  # Add --all for optional multimodal/PDF/media extras if supported:
  ~/.gemini/config/skills/graphify/scripts/install_graphify.sh --all
  ```
- Or, if `graphify-out/GRAPH_REPORT.md` already exists in the repo, read `GRAPH_REPORT.md` directly while waiting to install the CLI.

## Core Workflows

### 1. Initialize a Project Graph (Safe Setup)

Before running `graphify .` on a new repository, always run these safety checks first:

1. **Hygiene & `.gitignore`**:
   - Check whether `graphify-out/` is ignored in `.gitignore`. Suggest adding `graphify-out/` (unless the user explicitly wants to commit the graph).
2. **Sensitive & Heavy-Artifact Check** (important for embedded / firmware / RTL repos):
   - Inspect top-level directories and warn/exclude secrets (`.env`, `*.pem`, `*.key`, `*.p12`, credentials) and heavy generated directories (`build/`, `out/`, `simv*`, `*.vcd`, `*.fsdb`, `csrc/`, `*.log`, `node_modules/`, vendor tool outputs). See [references/commands-and-safety.md](./references/commands-and-safety.md).
3. **Build the Graph**:
   ```bash
   graphify .
   # Optional flags when requested:
   # graphify . --wiki       # Also generate Markdown wiki under graphify-out/
   # graphify . --obsidian   # Also export Obsidian-compatible notes
   ```
4. **Verify Outputs**:
   - Confirm `graphify-out/GRAPH_REPORT.md`, `graphify-out/graph.json`, and `graphify-out/graph.html` exist.
   - Summarize key communities and top **God Nodes** from `GRAPH_REPORT.md` for the user.

### 2. Query Efficiently (Tiered Reading — Save Tokens)

Follow this exact order — **never dump raw `graphify-out/graph.json` into context**:

1. **Orientation**: Read `graphify-out/GRAPH_REPORT.md` (and `graphify-out/wiki/index.md` if present) to see subsystems and high-centrality God Nodes.
2. **Targeted Graph Queries** (via `run_command`):
   - Concept / subsystem lookup: `graphify query "<question or subsystem>"`
   - Dependency / call path between two symbols: `graphify path "<SourceNode>" "<TargetNode>"`
   - Local topology & incoming/outgoing callers: `graphify explain "<NodeName>"`
3. **Verify in Source Code**:
   - Pay attention to edge confidence tags (`EXTRACTED` = AST-verified, `INFERRED` = heuristic/semantic, `AMBIGUOUS` = unverified).
   - Always confirm `INFERRED`/`AMBIGUOUS` links and exact line numbers with targeted `read_file` before making code changes or security claims.

### 3. Keep the Graph Synchronized

- **Manual incremental update** (fast local AST parse for changed files):
  ```bash
  graphify update .
  ```
- **Automatic sync in Antigravity**:
  - The global rule + `~/.gemini/config/hooks.json` (`Stop` hook) automatically runs `graphify update .` at the end of a turn whenever `graphify-out/` exists, `graphify` CLI is installed, and source files changed.
- **Optional Git Hook** (for manual edits/commits outside Antigravity):
  ```bash
  graphify hook install
  ```

## Common Mistakes to Avoid

| Mistake | Fix |
|---|---|
| Reading `graphify-out/graph.json` directly | Always use `GRAPH_REPORT.md` + `graphify query/path/explain` instead |
| Trusting `INFERRED`/`AMBIGUOUS` edges blindly | Verify exact symbols/lines with `read_file` before editing or auditing |
| Scanning build/sim artifacts or secrets | Check `.gitignore` / ignore patterns before running `graphify .` |
| Running `graphify update .` after every single edit | Batch edits and update once at the end of the task (or let the `Stop` hook handle it) |
| Assuming `graphify` CLI is installed | Check `command -v graphify`; fall back cleanly to `GRAPH_REPORT.md` or offer `install_graphify.sh` |
