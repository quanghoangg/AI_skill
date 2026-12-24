---
name: code-explainer
description: >-
  Interactive, narrative code walkthrough adapted from Royal-lobster/code-explainer
  for Linux and agy CLI. Use when the user asks to explain, walk through, trace,
  or understand a feature, protocol, module, or code flow in a codebase. Triggers
  on 'explain', 'walk me through', 'how does X work', 'what does this code do',
  'giải thích luồng', 'giải thích code', 'tương tác như thế nào', or '/code-explainer'.
---

# Code Explainer (Linux / `agy` CLI Edition)

Adapted from [`Royal-lobster/code-explainer`](https://github.com/Royal-lobster/code-explainer) (MIT License) for terminal-first `agy` CLI workflows on Linux: keeps the full **Scout → Plan → Narrative Walkthrough (Read Mode)** methodology, removes macOS-only TTS and VS Code sidebar dependencies, and adds a top-level flow diagram plus flexible stepping (`next` or `all`).

## Language & Formatting Rules

- Respond in the **same language as the user** (Vietnamese if the user writes in Vietnamese, English if in English).
- Reference code with clickable `file://` links including exact line ranges: `[filename.cpp](file:///abs/path/filename.cpp#L10-L45)`.
- Always explain **why / intent before mechanism**. Skip boilerplate (imports, trivial getters, routine null checks) unless they are central to the behavior.

## Checklist

Complete these steps in order:

1. **Scope & Preferences (lightweight)**:
   - If the user has not specified depth (`Overview` vs `Deep Dive`) or delivery (`interactive` step-by-step vs `all` at once), either:
     - Ask briefly (using `ask_question` when starting a large multi-module codebase), **or**
     - Default to **Deep Dive + Interactive Read Mode** (starting immediately with the flow diagram, segment roadmap, and **Segment 1/N**) when the user already named specific files/flows to trace.
2. **Scout** — Follow [references/scan.md](./references/scan.md):
   - If the workspace has `graphify-out/`, check `GRAPH_REPORT.md` and (when `graphify` CLI is installed) run `graphify path` / `graphify explain` / `graphify query` first to map entry points and call chains before broad searching. Never read raw `graph.json`.
   - Discover relevant files, entry points, and call/signal chains (use `read_file` directly for 1–5 known files, or `invoke_subagent` with `TypeName: "research"` for larger codebases).
   - Tag each segment with a complexity label: `[core]`, `[wiring]`, or `[supporting]`.
3. **Plan + Flow Diagram** — Follow [references/plan.md](./references/plan.md):
   - Build a pedagogically ordered segment list (not merely alphabetical or raw call order) with `previousContext`, `role`, `nextContext`, and `narrativeHook`.
   - Present a concise **Mermaid or ASCII flow diagram** showing how the components/layers interact, followed by the numbered **Segment Roadmap** (`1..N`).
4. **Execute Walkthrough (Read Mode)** — Follow [references/read.md](./references/read.md):
   - Read only the exact line range of each segment (`StartLine`/`EndLine`).
   - Apply the complexity-scaled explanation format (`[core]` 5-part breakdown, `[wiring]` 1–2 sentences, `[supporting]` brief context).
   - **Interactive (default)**: pause after each segment with `Segment {current}/{total}` controls (`next`, question, `skip`, `skip to N`, `all`, `stop`).
   - **All-at-once** (when user requests `all` or full dump): deliver all remaining segments in order in one structured response, then wrap up.
5. **Wrap Up**:
   - Summarize 3–5 key takeaways, show how the traced flow fits the broader architecture, and offer related flows to explore next.

## Common Mistakes to Avoid

| Mistake | Fix |
|---|---|
| Segment too large | Keep segments focused: Overview max ~80 lines, Deep Dive max ~40–60 lines; split if larger |
| Disconnected segments | Always include a **Thread forward** bridge linking the mental model to the next segment |
| Explaining syntax instead of intent | Lead with **Intent** (what problem it solves & what breaks without it) before **Mechanism** |
| Ignoring complexity tags | `[core]` = full 5-part explanation; `[wiring]` = 1–2 sentences; `[supporting]` = brief |
| Flooding terminal when user wants interactive pace | In interactive mode, present one segment at a time unless the user asks for `all` |
| Missing real line numbers | Always read exact `StartLine`/`EndLine` and cite real symbols/lines from the codebase |
