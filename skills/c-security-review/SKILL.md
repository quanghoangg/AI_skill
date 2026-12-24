---
name: c-security-review
description: >-
  Risk-first, evidence-based security review for C/C++ firmware, bare-metal,
  bootloaders, crypto, and git diffs. Adapted from trailofbits/skills
  (differential-review) for agy CLI and embedded systems. Use when auditing C/C++
  code, Boot ROM, protocol parsers, HAL/drivers, or reviewing a git diff/PR for
  memory safety, integer overflow, security regressions, and blast radius.
  Triggers on 'security review', 'audit', 'differential review', 'c review',
  'kiểm tra bảo mật', 'soi lỗ hổng', 'review diff', or '/c-security-review'.
---

# C & Embedded Security Review (`agy` CLI Edition)

Adapted from [`trailofbits/skills`](https://github.com/trailofbits/skills) (`differential-review`, Apache-2.0/MIT) and tailored for **embedded C/C++, bare-metal firmware, Boot ROM, crypto, protocol parsers, and SoC drivers**.

## Core Principles

1. **Risk-First, Not Size-First**: A 2-line change in auth, signature verification, flash protection, or length checks is **HIGH RISK**.
2. **Evidence-Based**: Every finding must cite exact `file:line`, commit/diff context, and a concrete trigger or attack scenario — no vague warnings.
3. **Blast Radius Matters**: Count callers and downstream consumers of modified functions/structs before judging impact.
4. **Honest Coverage**: Explicitly state what files/paths were checked and what was out of scope.
5. **Refactors Can Break Security Invariants**: Treat refactors touching security-critical code as HIGH risk until invariants are re-verified.

## Workflow

### Phase 0: Scope & Risk Triage
- Identify target files (either explicit paths named by the user, or `git diff` / commit range).
- Classify each file/function by risk:
  - **HIGH**: Boot ROM / Secure Boot, signature/crypto/RNG, flash write/erase/lock (`REGWEN`), untrusted input parsers (UART bootloader, ISO 7816/14443 T=CL/APDU), pointer/buffer/length arithmetic, privilege/state transitions.
  - **MEDIUM**: HAL drivers, state machines, shared middleware, public API changes.
  - **LOW**: Pure comments, formatting, test vectors, docs.

### Phase 1: Git Context & Regression Check (for Diffs)
- Check `git log -n 5` / `git blame` on modified or removed checks.
- Flag immediately if any check removed came from a prior `fix`, `security`, or edge-case commit without an equivalent replacement.

### Phase 2: Deep Code & Embedded Vulnerability Analysis
Consult [references/embedded-c-patterns.md](./references/embedded-c-patterns.md) and systematically inspect HIGH/MEDIUM units for:
1. **Memory & Integer Safety**: buffer overflows, off-by-one, `addr + len` wrap-around, `size_t` vs `uint16_t`/`uint8_t` truncation, signed/unsigned comparisons, uninitialized stack buffers, stack exhaustion on small SRAM.
2. **Untrusted Input / Protocol Parsers**: malformed headers, `Lc`/`Le` mismatches, chained packet overflow, missing CRC/parity/length validation, state-machine desync.
3. **Secure Boot, Flash & Access Control**: fail-open branches, missing signature bounds (`r, s in [1, n-1]`), flag/manifest spoofing, TOCTOU, unlocked flash write/exec regions (`REGWEN`), fault-injection single-check bypasses.
4. **Cryptography & RNG**: non-constant-time secret/MAC/AID comparisons, weak/uninitialized RNG fallback, secret key material left on stack/SRAM, nonce reuse.
5. **MMIO, Concurrency & Hardware Interfaces**: missing `volatile`, non-atomic RMW wiping W1C/W1P bits, unbounded polling loops without timeout, CDC race conditions across clock domains.

### Phase 3: Blast Radius & Test Coverage
- If `graphify-out/` exists, check God Nodes in `GRAPH_REPORT.md` and (when `graphify` CLI is installed) run `graphify explain` / `graphify path` on modified functions/structs to map cross-module callers, then verify exact call sites in source code (`INFERRED`/`AMBIGUOUS` edges are never sufficient evidence alone).
- Search callers of modified functions/structs (`grep`/code search) to verify callers honor updated preconditions, return codes, and buffer sizes.
- Identify modified HIGH/MEDIUM logic that lacks a negative/boundary test (e.g., bad CRC, oversized `Lc`, invalid signature, timeout).

### Phase 4: Adversarial Validation & Report
- For every HIGH finding, write a concrete **Attack / Failure Scenario** (exact input bytes or register sequence → resulting failure/exploit).
- Separate confirmed issues by severity (`Critical` / `High` / `Medium` / `Low` / `Info`), include clickable `file://` links, and propose the minimal safe fix.
- For large audits (> 5 findings), write a structured Markdown report artifact; for targeted reviews, report concisely in chat with exact fixes and missing test cases.

## Red Flags (Never Skip)

- Removed bounds check, status check, or error return during a "cleanup/refactor"
- Arithmetic like `addr + len <= LIMIT` (can overflow — must be `addr <= LIMIT && len <= LIMIT - addr`)
- Ignored return values `(void)HAL_...` on security-critical paths (RNG, flash lock, signature verify, WTX)
- Parsing external bytes into fixed stack arrays without verifying `len <= sizeof(buf)` first
