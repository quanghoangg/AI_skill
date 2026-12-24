---
name: codebase-design
description: >-
  Shared vocabulary and principles for designing deep modules with small,
  stable interfaces and clean seams. Adapted from mattpocock/skills
  (codebase-design) for agy CLI and embedded/HAL/VP architecture. Use when
  designing or restructuring modules, HAL/BSP interfaces, SoC wrappers, or
  deciding where a seam/adapter belongs. Triggers on 'codebase design',
  'deep module', 'design interface', 'where should the seam go', 'thiết kế
  kiến trúc', 'tách module', 'thiết kế HAL', or '/codebase-design'.
---

# Codebase Design (`agy` CLI & Embedded Edition)

Adapted from [`mattpocock/skills`](https://github.com/mattpocock/skills) (`codebase-design`).

Design **deep modules**: substantial behavior hidden behind a small, stable interface placed at a clean seam, testable through that interface. Goal: **leverage** for callers, **locality** for maintainers, and **swappability** when hardware or backends change.

## Core Glossary (Use Precisely)

- **Module**: anything with an interface and an implementation (a function, C file pair, HAL driver, RTL wrapper, or subsystem).
- **Interface**: *everything* a caller must know to use the module correctly — function signatures, types, invariants, init ordering, error modes, timing constraints, and required config.
- **Implementation**: what lives inside the module behind the interface.
- **Depth**: leverage at the interface — how much behavior a caller (or test) gets per unit of interface they must learn.
  - **Deep module** = small interface + rich hidden implementation (aim for this).
  - **Shallow module** = large interface + thin pass-through implementation (avoid).
- **Seam**: the exact place where you can swap behavior or hardware without editing callers — where a module's interface lives.
- **Adapter**: a concrete implementation sitting at a seam to satisfy an interface (e.g., `soc_wrapper.sv` adapting a vendor SoC to `vp_top.sv`, or `cccd_hal_rng.c` adapting OpenTitan `ENTROPY_SRC+CSRNG` to a simple RNG interface).
- **Leverage**: callers write less code and learn fewer concepts; one deep implementation pays back across N apps and M tests.
- **Locality**: hardware quirks, register layouts, and bugs stay inside one module — fix once, fixed everywhere.

## Deep vs Shallow Modules

```text
  DEEP MODULE (Good)                     SHALLOW MODULE (Avoid)
  +------------------------+             +-----------------------------------+
  | Small, stable interface|             | Wide interface leaking HW details |
  | e.g. HAL_RNG_GetBytes  |             | InitEntropy, RouteToSw, CsSeed... |
  +------------------------+             +-----------------------------------+
  | Hides ENTROPY_SRC +    |             | Thin 1-to-1 register wrappers     |
  | CSRNG init, polling,   |             | forcing every app to repeat flow  |
  | error handling, words  |             +-----------------------------------+
  +------------------------+
```

## Design Principles

1. **The Deletion Test**: Imagine deleting the module. If complexity disappears, it was a useless pass-through wrapper; if complexity scatters across N callers, the module earns its keep.
2. **Real Seams vs Speculative Seams**: *One adapter means a hypothetical seam; two adapters (or an imminent concrete swap, like incoming HW IPs) means a real seam.* Never add speculative indirection layers that nothing varies across.
3. **The Interface Is the Test Surface**: Callers and tests cross the same seam. If tests or apps must reach *past* the interface into raw hardware registers or internal struct fields (e.g., reading `ISO7816->STATUS` directly from `main.c`), the interface is missing a capability.
4. **Accept Dependencies, Don't Hardcode Internals**:
   - Pass handles/callbacks/configs across the seam (e.g., `CCCD_Applet_Init(&applet, rng, wtx_cb, ...)`), so middleware stays transport-agnostic and testable on host without hardware.
5. **Shrink Surface Area Before Adding Helpers**:
   - Can callers avoid knowing *which* hardware sub-blocks exist behind the seam?
   - Can ordering constraints or multi-step register sequences be folded inside one function?
   - Can config/memmap live in one source of truth instead of leaking magic addresses across layers?

## Applying to Embedded / SoC / VP Design

- **VP ↔ SoC seam**: keep `vp_top.sv` fixed at a clean Pin Contract (`clk`, `rst`, `uart0/1`, `card_*`, `rf_*`); isolate vendor-specific hierarchy paths (`u_rom.mem`, flash loader, noise source) inside a single `soc_wrapper.sv` adapter.
- **Middleware ↔ HAL seam**: keep `sw/drivers/hal/include/*.h` free of vendor-specific register concepts; swap only `regs/cccd_<ip>_regs.h` + `hal/src/cccd_hal_<ip>.c` when hardware changes.
- **Transport ↔ Applet seam**: keep application logic (`cccd_apdu.c`) independent of physical transport (`ISO 7816 T=0` vs `ISO 14443 T=CL`) by passing a clean request/response struct and optional callbacks.

## Leveraging Graphify (When `graphify-out/` Exists)

- Inspect `graphify-out/GRAPH_REPORT.md` (communities & **God Nodes**) and run `graphify explain <module>` before restructuring to spot high-centrality coupling hubs, shallow pass-through wrappers, and natural module seams. Never read raw `graph.json`.
