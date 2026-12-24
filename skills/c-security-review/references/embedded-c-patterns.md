# Embedded C & Firmware Vulnerability Patterns

Quick checklist for auditing bare-metal C/C++, Boot ROM, HAL drivers, crypto, and wire-protocol parsers.

## 1. Integer Overflow & Bounds Checks
- **Pattern**: `if (addr + len > FLASH_SIZE)` wraps around when `addr` or `len` is near `UINT32_MAX`.
- **Safe form**: `if (addr > FLASH_SIZE || len > FLASH_SIZE - addr)`.
- **Truncation**: passing `size_t` / `uint32_t` into `uint8_t` / `uint16_t` length fields (e.g., APDU `Lc`, frame `len`) silently modulo-truncates oversized payloads.

## 2. Untrusted Wire / Protocol Parsers
- **Targets**: UART bootloader frames, ISO 7816 T=0, ISO 14443-4 T=CL chaining, ISO 7816-4 APDU.
- **Check**:
  - Header length vs actual received bytes (`raw_len < min_len`).
  - Cumulative length across chained blocks (`rx_apdu_len + inf_len > sizeof(rx_apdu)`).
  - Protocol state reset on error, field-off, or abort (prevent stale partial buffer reuse across sessions).
  - Reject reserved/RFU fields (`CID=15`, non-zero reserved header bytes) cleanly.

## 3. Secure Boot & Flash Protection
- **Check**:
  - Verify manifest `magic`, `version`, `entry_offset`, `image_bytes` bounds (non-zero, aligned, fits below manifest page).
  - Verify ECDSA signature components strictly: `1 <= r < n` and `1 <= s < n`; check public key point is on curve and not point-at-infinity.
  - Ensure flash write/erase permissions are revoked (or locked via `REGWEN`) before jumping to untrusted firmware.
  - Check `VERIFIED` / fast-boot flag cannot be forged by application firmware or survive partial re-flashing.
  - Ensure failure paths **fail closed** (halt/lock, never fall through to jump).

## 4. Cryptography & Randomness
- **Constant-time comparisons**: compare MACs, digests, PINs, keys, and AIDs with accumulating XOR (`diff |= a[i] ^ b[i]`) rather than `memcmp` early-exit.
- **RNG failure handling**: if TRNG/CSRNG init or generate fails, abort/return error (`0x6F00`) — never silently fall back to zeros or deterministic counters.
- **Zeroization**: scrub temporary private keys/shared secrets on stack before returning (using a `volatile` wipe loop so the compiler cannot optimize it away).

## 5. MMIO, Timing & Bare-Metal Hazards
- **Volatile**: every MMIO register pointer and shared ISR/hardware flag must be `volatile` (`__I`/`__O`/`__IO`).
- **RMW on W1P/W1C registers**: writing `regs->CTRL |= BIT` can accidentally re-trigger self-clearing pulse bits or clear unrelated W1C status flags; mask with explicit `CONFIG_MASK`.
- **Polling timeouts**: hardware status polls should bound iterations or check session/field-active flags so a pulled card or stalled peripheral cannot brick the main loop.
- **Small SRAM stack**: avoid large local arrays (`uint8_t buf[512]` nested across call frames) on 16 KiB SRAM targets; check `.bss`/stack budget.
