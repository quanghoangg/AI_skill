# Step 3: Read Mode (Terminal Interactive Walkthrough)

Pure terminal/markdown walkthrough — no VS Code sidebar or macOS TTS required.

For each segment in the plan:

## 1. Read the Exact Segment

Use `read_file` with `StartLine` and `EndLine` matching the segment's boundaries (if not already in context) so every line citation and symbol name is verified verbatim.

## 2. Explain According to Complexity Tag

- **`[core]`** — Full 5-part explanation:
  1. **Intent** (1–2 sentences): What problem does this solve? What breaks without it?
  2. **Mechanism**: Walk through by concept, citing exact lines and symbols (`[file.cpp](file:///abs/path#Lstart-Lend)`).
     - Overview: 3–6 sentences.
     - Deep Dive: 6–12 sentences (or crisp bullet trace for state machines / multi-step protocols).
  3. **Concrete scenario** (1–2 sentences): Trace a real input/packet/cycle through this code (e.g., exact bytes on the wire or register write).
  4. **Non-obvious decisions** *(only if genuine)*: Highlight subtle timing, CDC, security, or protocol invariants; omit if straightforward.
  5. **Thread forward** (1 sentence): Mental model bridging into the next segment (not just "next we look at file X").
- **`[wiring]`** — 1–2 sentences summarizing what it connects and moving on.
- **`[supporting]`** — Brief explanation focused purely on what it enables for `[core]` segments.

Skip routine includes, boilerplate guards, and obvious loops unless they ARE the key point.

## 3. Interactive Stepping Controls

At the end of each segment in interactive mode, pause with:

```text
Segment {current}/{total} — gõ `next` để tiếp tục, đặt câu hỏi bất kỳ, `skip` / `skip to N`, `all` để xem hết các phần còn lại, hoặc `stop` để tổng kết.
```
*(Use English wording if the conversation is in English: `Segment {current}/{total} — say "next" to continue, ask any question, "skip" / "skip to N", "all" for all remaining segments, or "stop" to wrap up.`)*

Handle user replies:
- **`next`** (or `"tiếp"` / `"ok"`): advance to segment `current + 1`.
- **Any question**: answer grounded in the exact code of the current segment, then ask if ready for the next segment.
- **`skip`**: jump over the next segment.
- **`skip to N`**: jump directly to segment `N`.
- **`all`** (or `"xem hết"`): deliver all remaining segments (`current + 1 .. total`) in one response, followed by the **Wrap Up**.
- **`stop`**: skip remaining segments and deliver the **Wrap Up**.
