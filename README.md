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
- **Plugins / Installers (`install.sh`, `scripts/`)**
  - `install.sh` — One-command installer for `skills/`, `rules/`, `hooks/`, `hooks.json`, and the Understand-Anything plugin
  - `scripts/install-understand-anything.sh` — Installs [`KnowifyLab/Understand-Anything`](https://github.com/KnowifyLab/Understand-Anything) as a native Antigravity plugin (10 skills, 12 agents), auto-provisions user-space Node.js 22 and `pnpm` 10 when missing, builds `@understand-anything/core` from the root lockfile, and links/validates the plugin

## Quick Install on a New Machine

### Linux / macOS

```bash
git clone https://github.com/quanghoangg/AI_skill.git
./AI_skill/install.sh
```

Common options:

```bash
./AI_skill/install.sh --skip-understand-anything   # Only copy skills, rules, and hooks
./AI_skill/install.sh --with-graphify              # Also install Graphify CLI
./AI_skill/install.sh --update                     # Sync files + update Understand-Anything
```

Manage Understand-Anything standalone:

```bash
./AI_skill/scripts/install-understand-anything.sh --update
./AI_skill/scripts/install-understand-anything.sh --uninstall
```

### Windows (PowerShell)

```powershell
git clone https://github.com/quanghoangg/AI_skill.git
New-Item -ItemType Directory -Force "$env:USERPROFILE\.gemini\config" | Out-Null
Copy-Item -Recurse -Force AI_skill\skills, AI_skill\rules, AI_skill\hooks, AI_skill\hooks.json "$env:USERPROFILE\.gemini\config\"
```

> **Windows note:** Windows does not execute Python shebangs directly. Update `hooks.json` commands from `"./hooks/graphify-....py"` to `"python ./hooks/graphify-....py"`.
>
> **Understand-Anything on Windows:** Ensure Node.js ≥ 22 and `pnpm` ≥ 10 are installed, then clone and build core:
> ```powershell
> git clone --depth 1 https://github.com/KnowifyLab/Understand-Anything.git "$env:USERPROFILE\.understand-anything\repo"
> cd "$env:USERPROFILE\.understand-anything\repo"
> pnpm install --filter @understand-anything/core... --filter @understand-anything/skill --frozen-lockfile
> pnpm --filter @understand-anything/core build
> New-Item -ItemType Junction -Path "$env:USERPROFILE\.understand-anything-plugin" -Target "$env:USERPROFILE\.understand-anything\repo\understand-anything-plugin"
> New-Item -ItemType Directory -Force "$env:USERPROFILE\.gemini\config\plugins" | Out-Null
> New-Item -ItemType Junction -Path "$env:USERPROFILE\.gemini\config\plugins\understand-anything" -Target "$env:USERPROFILE\.understand-anything\repo\understand-anything-plugin"
> ```

### Optional Dependency (for `graphify` skill & hooks)

```bash
pipx install graphifyy
# or: pip install --user graphifyy
```
