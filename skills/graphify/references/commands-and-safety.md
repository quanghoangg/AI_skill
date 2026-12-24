# Graphify CLI Commands & Safety Reference

## CLI Quick Reference

| Command | Purpose |
|---|---|
| `graphify .` | Build initial knowledge graph into `graphify-out/` |
| `graphify . --wiki` | Build graph + agent-crawlable Markdown wiki (`index.md` + community pages) |
| `graphify . --obsidian` | Build graph + Obsidian-compatible linked Markdown notes |
| `graphify update .` | Incremental AST update for files changed since last run |
| `graphify query "<question>"` | Search concepts/subsystems and return a tight relevant subgraph |
| `graphify path "<NodeA>" "<NodeB>"` | Trace dependency / call path between two nodes |
| `graphify explain "<Node>"` | Show local topology, incoming callers, and outgoing dependencies of a node |
| `graphify hook install` | Install Git hook to auto-update `graphify-out/` on commits |

## Output Files in `graphify-out/`

- `graph.json`: Full graph database (nodes + typed edges). **Query via CLI; never read raw file into LLM context.**
- `GRAPH_REPORT.md`: Concise architecture report (communities, God Nodes, surprising cross-links). Safe to read directly.
- `graph.html`: Interactive browser visualization for human exploration.
- `manifest.json` & `cache/`: SHA-256 + mtime tracking for incremental updates.

## Edge Confidence Labels

- **`EXTRACTED`**: Deterministically parsed from AST (Tree-sitter) — high trust.
- **`INFERRED`**: Derived semantically or via heuristics — verify in source before relying on it.
- **`AMBIGUOUS`**: Uncertain link — always double-check with `read_file` / `grep`.

## Safety & Ignore Checklist (Embedded / Firmware / RTL Repos)

Before indexing a repository with `graphify .`:

1. **Prevent committing generated graph files** — add to `.gitignore`:
   ```gitignore
   graphify-out/
   ```
2. **Avoid scanning secrets & credentials** — verify these are ignored or kept out of the scan path:
   - `.env`, `.env.*`, `*.pem`, `*.key`, `*.p12`, `*.pfx`, `*secret*`, `id_rsa*`
3. **Avoid scanning heavy generated/simulation artifacts** (slows parsing & pollutes graph):
   - Build outputs: `build/`, `out/`, `dist/`, `*.o`, `*.elf`, `*.bin`, `*.hex`, `*.map`
   - RTL / EDA simulation dumps: `simv*`, `csrc/`, `*.vcd`, `*.fsdb`, `*.shm/`, `*.wlf`, `work/`, `xsim.dir/`, `verdiLog/`, `novas*`
   - Dependencies: `node_modules/`, `.venv/`, `venv/`, `__pycache__/`

## Troubleshooting

- **Hook didn't update `graphify-out/`**: Check `graphify-out/.agy-hook.log` for errors from the `Stop` hook, or run `graphify update .` manually.
- **`graphify` command not found**: Ensure `~/.local/bin` is in `PATH`, or run `~/.gemini/config/skills/graphify/scripts/install_graphify.sh`.
