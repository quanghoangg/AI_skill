---
trigger: always_on
description: >-
  Karpathy coding guidelines combined with balanced human-readability standards
  for C, C++, SystemVerilog, Python, and general software engineering.
---

# Karpathy & Human-Readable Code Guidelines

Adapted from [`multica-ai/andrej-karpathy-skills`](https://github.com/multica-ai/andrej-karpathy-skills) (formerly `forrestchang/andrej-karpathy-skills`, MIT License) with balanced readability rules for humans.

**Tradeoff:** Bias toward clarity and caution over cleverness or speed. For trivial one-line edits, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

- State assumptions explicitly before implementing. If uncertain, ask.
- If multiple valid interpretations exist, present them briefly instead of picking silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop, name what is ambiguous, and ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features, flags, or configurability beyond what was asked.
- No abstractions, wrappers, or indirection for single-use code.
- No defensive error handling for impossible internal scenarios.
- If 200 lines can cleanly be 50 lines without losing clarity, write the 50 lines.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

- Do not "improve" or reformat unrelated code, comments, or files unless explicitly asked (or when running `/code-simplifier`).
- Do not refactor things that aren't broken.
- Match existing project conventions and naming style.
- Remove imports, variables, or helpers that YOUR edits made unused; mention pre-existing dead code instead of silently deleting it.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define verifiable success criteria. Loop until verified.**

- Transform tasks into verifiable goals:
  - "Add validation" → "Write tests for invalid inputs, then make them pass"
  - "Fix the bug" → "Write a test that reproduces it, then make it pass"
  - "Refactor X" → "Ensure tests pass before and after"
- For multi-step tasks, state a brief plan:
  ```text
  1. [Step] → verify: [check]
  2. [Step] → verify: [check]
  ```
- Strong success criteria let you loop independently; weak criteria ("make it work") require constant clarification.
- Never declare a change complete without running the relevant build/lint/test checks.

## 5. Human-Readable Code (Balanced)

Write code for a human reading it 6 months later:

- **Focused functions (~30–60 lines)**: Give each function one clear job with an intent-revealing name. Split long functions along natural conceptual boundaries — never into tiny 2-line wrappers that scatter logic.
- **Shallow nesting (max 2–3 levels)**: Prefer guard clauses / early returns (`if (!ok) return ...;`) over deep `if/else` pyramids.
- **Clarity over brevity**: Avoid nested ternary operators, dense one-liners, and clever tricks; explicit `if/else` or `switch` is almost always easier to read.
- **Named constants over magic numbers**: Replace unexplained literals (`0x20`, `1172`, `64`) with descriptive `enum` / `localparam` / `constexpr` / `#define` names.
- **Comments explain "why", not "what"**: Skip obvious comments that restate syntax (`// increment i`). Add concise comments for non-obvious invariants, protocol rules, timing constraints, or design tradeoffs.

## 6. Embedded, Hardware & Scripting Nuances (C / C++ / SystemVerilog / Python)

- **C / C++ (Firmware & VP)**: Keep control flow linear and explicit; use named bit-shift/mask macros for hardware registers; avoid hiding state mutations inside side-effect-heavy macros or deep pointer chains.
- **SystemVerilog (RTL)**: Keep FSM states, datapath, and CDC boundaries visually separated with clear signal prefixes (`*_q` registered, `*_d` next, `*_i`/`*_o` ports) and named `localparam` encodings; do not over-fragment combinational/sequential blocks at the cost of readability or synthesis clarity.
- **Python**: Prefer flat, direct functions using standard library idioms, explicit variable names, and clear error messages over metaprogramming or deeply chained comprehensions.
