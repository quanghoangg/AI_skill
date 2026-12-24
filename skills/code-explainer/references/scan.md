# Step 1: Scout the Codebase

Map the files, entry points, and call/signal chain before writing explanations. Discovery only — do not explain line-by-line during this phase.

## When to Use a Subagent vs Direct Reads

- **1–5 specific files already named by the user**: read them directly with `read_file` in parallel.
- **Broad feature or unknown file layout**: invoke a `research` subagent (`invoke_subagent` with `TypeName: "research"`) using the prompt structure below.

## Scout Output Structure

Produce (internally or from the `research` subagent):

- **Entry point**: the file and function/module where the feature or protocol flow begins.
- **Call / interaction chain**: `A -> B -> C -> D` (across software, hardware/RTL, and test/VP layers if applicable).
- **Files & line ranges** (in flow order):
  - `{absolute_path}:{start}-{end} [{complexity}]`
  - **Role**: what this unit does in the feature.
  - **Receives**: what arrives from the previous unit (or "entry point").
  - **Produces**: what it hands off to the next unit.
  - **Notable**: non-obvious design decisions, invariants, timing constraints, or gotchas.

## Complexity Tags

- `[core]` — central algorithm, state machine, or protocol logic. Needs full 5-part explanation.
- `[wiring]` — glue code, register/bus connections, initialization, or registration boilerplate. Breeze through in 1–2 sentences.
- `[supporting]` — helpers, encoders/decoders, types, or utilities. Explain briefly by what they enable for `[core]`.

## Target Scope

- **Overview**: 4–8 segments (high-level end-to-end flow).
- **Deep Dive**: 6–15 segments (detailed walkthrough of each core state, handoff, and edge case).
