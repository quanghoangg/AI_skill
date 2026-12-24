# Step 2: Narrative Plan & Flow Diagram

Turn the scout map into a pedagogical story, not just a list of files.

## Segment Ordering Rules

- Order by **pedagogical clarity**: sometimes showing the shared data structure, pin boundary, or state enum before the loop that drives it makes the rest click immediately.
- Group tightly coupled helpers with the `[core]` segment they serve, or keep `[wiring]` brief so the reader stays focused on the interesting logic.
- Give each segment a clear transition thread:
  - `previousContext`: what the prior segment established (or `Entry point`).
  - `role`: what this segment accomplishes in 1–2 sentences.
  - `nextContext`: what state/data/signal it hands off to the next segment.
  - `narrativeHook`: the concrete angle that makes this segment interesting (why it matters).

## Opening Output (Always Shown Before Segment 1)

1. **Flow / Interaction Diagram**:
   - Include a clean **Mermaid** (`sequenceDiagram` or `flowchart LR/TD`) or **ASCII diagram** mapping the end-to-end interaction (actors, layers, signals, or message flow) so the reader sees the whole picture before zooming in.
2. **Segment Roadmap**:
   - Show the numbered list of segments with clickable `file://` links, line ranges, short titles, and `[core]` / `[wiring]` / `[supporting]` tags:
     ```markdown
     1. [file.cpp](file:///abs/path/file.cpp#L10-L45) — Title `[core]`
     2. [wire.sv](file:///abs/path/wire.sv#L1-L30) — Title `[wiring]`
     ...
     ```
3. **Start Immediately or Adjust**:
   - In default interactive mode, present the diagram + roadmap + **Segment 1/N** right away (or pause on the roadmap first if the user explicitly asked to plan before walking through), and remind the user they can reply `next`, ask any question, `skip`, `skip to N`, `all`, or `stop`.
