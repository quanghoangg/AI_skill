# Root Cause Tracing

Adapted from `obra/superpowers` (`skills/systematic-debugging/root-cause-tracing.md`).

## Principle

Errors often surface deep in execution (a timeout in a reader test, a CRC mismatch, a CPU bus fault, or a failed assertion). Never patch only the symptom site — trace backward until you reach the original trigger, fix at the source, and optionally add defense-in-depth validation at key boundaries.

## Backward Tracing Steps

1. **Observe the exact symptom**: capture the failing line, register value, cycle count, or wire bytes.
2. **Find the immediate cause**: what exact statement or signal produced the bad state?
3. **Step one level up**: who called this function or drove this signal, and with what inputs?
4. **Repeat upward**: keep asking *"where did this wrong value/state come from?"* until you hit the first place where valid input turned invalid (wrong init order, missing mask, stale flag, off-by-one length, uninitialized struct, wrong linker address).
5. **Fix at the source**: correct the originating defect, then verify that downstream boundaries fail loudly if an invariant is ever violated again.

## Multi-Layer Embedded Tracing Example

- **Symptom**: `ISO14443 FAIL (REQA): response timed out` on Secure Boot build.
- **Immediate cause**: `Iso14443Reader` reached `kMaxReqaPolls` (600) while waiting for ATQA.
- **One level up**: Chip did not respond to REQA because `ISO14443->CTRL.ENABLE` was still `0`.
- **One level up**: Firmware `main()` had not started yet — `UART1` log showed Boot ROM ECDSA-P256 verification only at `40%`.
- **Root cause**: `kMaxReqaPolls = 600` (~2.2M SoC cycles) was shorter than ECDSA-P256 Secure Boot (~5.6M cycles).
- **Source fix**: Raise `kMaxReqaPolls` to cover Secure Boot + CSRNG init with margin, instead of weakening FDT checks or skipping Secure Boot.
