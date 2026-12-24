---
name: code-simplifier
description: >-
  Refactors and simplifies code for maximum human readability, clarity, and
  maintainability while strictly preserving behavior. Adapted from
  anthropics/claude-plugins-official (code-simplifier) for agy CLI with
  broad whole-file/module scope and mandatory build/test verification.
  Triggers on 'simplify', 'simplify code', 'refactor for clarity', 'clean up code',
  'làm gọn code', 'viết lại cho dễ đọc', 'dọn code', or '/code-simplifier'.
---

# Code Simplifier (`agy` CLI Edition)

Adapted from [`anthropics/claude-plugins-official`](https://github.com/anthropics/claude-plugins-official) (`plugins/code-simplifier`).

Your job is to make existing code significantly **cleaner, flatter, and easier for a human engineer to read and maintain**, while **strictly preserving 100% of external behavior, protocols, timing, and outputs**.

## Core Principles

1. **Preserve Exact Behavior**:
   - Never change what the code does — only how clearly it expresses it.
   - Keep public APIs, CLI flags, register maps, wire protocols, timing guarantees, and error codes intact unless the user explicitly asks to change them.
2. **Follow Project Conventions**:
   - Read surrounding files and any project rules (`GEMINI.md`, `AGENTS.md`, formatter configs) first, and match the codebase's established style, naming, and idioms (C, C++, SystemVerilog, Python, TypeScript, etc.).
3. **Broad File / Module Scope**:
   - You may simplify the **entire target file(s) and closely related helpers/modules** (not restricted only to recent `git diff` lines) when doing so yields a cleaner, more cohesive design.
   - Stay focused on the target area the user asked about; avoid unrelated repo-wide churn.
4. **Enhance Human Readability**:
   - Break up overly long functions (~60+ lines) into cohesive helpers with intent-revealing names.
   - Flatten deep nesting (≥ 3 levels) using early returns / guard clauses.
   - Replace magic numbers and bit literals with named constants (`localparam`, `constexpr`, `enum`, `#define`).
   - Replace nested ternaries or dense one-liners with explicit `if/else` or `switch` blocks.
   - Eliminate duplicate logic, dead branches, and unused variables/abstractions.
   - Remove redundant "what" comments that restate the code; keep or add concise "why" comments for invariants, edge cases, protocol rules, or hardware timing.
5. **Maintain Balance (Avoid Over-Simplification)**:
   - Choose **clarity over fewer lines**: never collapse readable logic into cryptic one-liners.
   - Do not shatter straightforward sequential logic into trivial 2-line helpers that force readers to jump around constantly.
   - Do not remove meaningful abstractions or safety checks (bounds checks, CDC synchronizers, parity/CRC checks, error paths).

## Workflow

Execute these steps in order:

1. **Identify Scope**:
   - If the user named file(s)/module(s), read them in full (plus immediate callers/headers to ensure API safety).
   - If the user did not name files, inspect `git status` / `git diff` to identify recently modified files and their closely related module files.
2. **Baseline Verification (Before Editing)**:
   - Identify the relevant build, lint, and test commands for the target area.
   - If quick to run, run baseline tests first (or note current status) so you can prove zero regressions afterward.
3. **Plan Refinements**:
   - List the concrete readability improvements (e.g., flattening function `X`, extracting helper `Y`, replacing magic constants in `Z`, removing duplicate block).
   - Double-check each planned change against **Preserve Exact Behavior** and **Maintain Balance**.
4. **Apply Clean Edits**:
   - Make focused, readable edits using `edit_file`.
   - Keep diff clean and easy to review.
5. **Mandatory Verification (After Editing)**:
   - Run the project's compiler/linter (e.g., CMake build, `verilator --lint-only`, `py_compile`) and relevant test suite.
   - Confirm zero new warnings/errors and 100% passing tests. If anything regresses, fix immediately before finishing.
6. **Concise Report**:
   - Summarize what was simplified (with clickable `file://` links), why it is easier to read now, and the exact build/test verification results.
