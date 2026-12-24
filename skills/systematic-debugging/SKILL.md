---
name: systematic-debugging
description: >-
  Root-cause-first debugging methodology adapted from obra/superpowers for agy CLI
  and embedded/firmware/VP/RTL systems. Use whenever encountering any bug, test
  failure, build/link error, hang, or unexpected behavior — before proposing any fix.
  Triggers on 'debug', 'why is this failing', 'bug', 'test failed', 'tìm lỗi',
  'debug lỗi', 'tại sao lỗi', 'treo chip', or '/systematic-debugging'.
---

# Systematic Debugging (`agy` CLI & Embedded Edition)

Adapted from [`obra/superpowers`](https://github.com/obra/superpowers) (`skills/systematic-debugging`, MIT License) with embedded/firmware/VP/RTL checkpoints.

## The Iron Law

```text
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

Symptom fixes are failure. If you have not completed Phase 1, you may not propose or edit code.

## When to Use

Use for ANY technical failure — test failure, hang/timeout, build or linker error, protocol mismatch, hardware/VP fault, or unexpected register behavior — especially when under time pressure, when a "quick fix" looks obvious, or after a prior fix failed.

## The Four Phases

Complete each phase in order before moving to the next:

### Phase 1: Root Cause Investigation

1. **Read errors and logs completely**: exact error message, failing step, line number, register/cycle/UART log, exit code. Never skim past compiler or Verilator warnings.
2. **Reproduce consistently**: confirm exact command, inputs, and whether it fails deterministically. If intermittent, gather more telemetry before guessing.
3. **Inspect recent changes**: run `git diff` / `git log -n 5` to see what changed in code, build flags, linker scripts, or config.
4. **Instrument component boundaries** (crucial for multi-layer embedded systems: Host/Test → VP/Reader → RTL/Bus → Boot ROM → HAL → Middleware → App):
   - Observe what enters and exits **each** boundary once to pinpoint **which** layer breaks before editing anything.
   - **Embedded / Hardware checkpoints**:
     - Clock, reset, and CDC sync state (are both clock domains running? is a ready/ack pulse lost?).
     - MMIO register access (`volatile`, correct base address/offset, W1C/W1P bit preservation, read-modify-write hazards).
     - Linker map, memory bounds, alignment, and SRAM stack usage (`objdump`/`nm`/`.ld`).
     - Wire-protocol timing & framing (baud rate, parity, CRC, FDT cycles, FIFO overrun).
5. **Trace backward to the source**: follow the invalid value or wrong state backward through the call/signal chain until you find where it originated. See [references/root-cause-tracing.md](./references/root-cause-tracing.md).

### Phase 2: Pattern Analysis

1. Find a **working reference** in the same codebase (e.g., working driver, protocol step, or test).
2. Read the reference completely — do not skim.
3. List every concrete difference between the working path and the failing path (init order, flags, timing, masks, types).

### Phase 3: Single Hypothesis & Minimal Test

1. State one explicit hypothesis: *"Root cause is X because evidence Y shows Z."*
2. Test with the **smallest possible** experiment (one variable at a time).
3. If the evidence refutes the hypothesis, discard it and form a new hypothesis — never stack speculative edits on top of each other.
4. If you don't know, say so plainly and inspect further.

### Phase 4: Fix, Verify & 3-Fix Circuit Breaker

1. **Reproduce with a test first** (automated test or minimal reproducer script that fails before the fix).
2. **Apply one surgical fix** at the root cause — no bundled unrelated refactors.
3. **Verify with fresh evidence**: run the reproducer AND full relevant build/lint/regression suite after editing; never claim fixed without seeing fresh passing output.
4. **3-Fix Architecture Circuit Breaker**:
   - If **≥ 3 fix attempts fail**, or each fix reveals a new break in a different place: **STOP**.
   - Do not try Fix #4. Re-examine the underlying architecture/interface and discuss with the user.

## Red Flags (STOP and Return to Phase 1)

- "Quick fix for now, investigate later"
- "Just try changing X and see if it works"
- Applying multiple speculative changes in one test run
- Skipping the failing reproduction or claiming "should work" without running verification
- Trying a 4th fix after 3 failed attempts

## Quick Reference

| Phase | Core Activity | Exit Criterion |
|---|---|---|
| **1. Root Cause** | Read full logs, repro, inspect diff, instrument boundaries, trace backward | Know exact **where** and **why** |
| **2. Pattern** | Compare against working reference | Concrete list of differences |
| **3. Hypothesis** | One explicit theory, minimal check | Confirmed or cleanly refuted |
| **4. Fix & Verify** | Repro test → single root-cause fix → run full build & tests | Fresh green verification (or escalate at 3 failures) |
