# AI_skill — Antigravity (`~/.gemini/config`) Customizations

Portable global configuration bundle (skills, rules, and lifecycle hooks) for **Google Antigravity**.

## Contents

- **Skills (`skills/`)**
  - `c-security-review` — Risk-first, evidence-based security audit for C/C++ firmware, bare-metal, bootloaders, crypto, and git diffs
  - `code-explainer` — Interactive, narrative code walkthroughs
  - `code-simplifier` — Refactoring for human readability while strictly preserving behavior
  - `codebase-design` — Deep module & clean seam/HAL architecture design principles
  - `graphify` — Local codebase knowledge-graph workflow (`graphify-out/`)
  - `karpathy-guidelines` — Behavioral coding guidelines (Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution) with before/after reference examples
  - `systematic-debugging` — Root-cause-first debugging methodology
- **Rules (`rules/`)**
  - `karpathy-clean-code.md` — Balanced clean-code and embedded/RTL readability guidelines
  - `graphify-auto-context.md` — Tiered reading & auto-sync rules when `graphify-out/` is present
- **Hooks (`hooks/`, `hooks.json`)**
  - `graphify-session-start.py` — Injects graph context on session start when `graphify-out/` exists
  - `graphify-stop-sync.py` — Auto-updates `graphify-out/` when tracked files change

## Quick Install on a New Machine

### Linux / macOS

```bash
git clone https://github.com/quanghoangg/AI_skill.git
mkdir -p ~/.gemini/config
cp -a AI_skill/skills AI_skill/rules AI_skill/hooks AI_skill/hooks.json ~/.gemini/config/
chmod +x ~/.gemini/config/hooks/*.py
```

### Windows (PowerShell)

```powershell
git clone https://github.com/quanghoangg/AI_skill.git
New-Item -ItemType Directory -Force "$env:USERPROFILE\.gemini\config" | Out-Null
Copy-Item -Recurse -Force AI_skill\skills, AI_skill\rules, AI_skill\hooks, AI_skill\hooks.json "$env:USERPROFILE\.gemini\config\"
```

> **Windows note:** Windows does not execute Python shebangs directly. Update `hooks.json` commands from `"./hooks/graphify-....py"` to `"python ./hooks/graphify-....py"`.

### Optional Dependency (for `graphify` skill & hooks)

```bash
pipx install graphifyy
# or: pip install --user graphifyy
```
