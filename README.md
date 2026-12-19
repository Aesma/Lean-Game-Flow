<p align="right">
  <b>English</b> | <a href="./README.zh-CN.md">简体中文</a>
</p>

# Lean-Game-Flow

> **Thin guardrails over heavy bureaucracy — a lightweight, five-platform AI coding workflow for indie game developers who want AI-speed iteration without losing architectural control.**

Configured out of the box for **Godot 4.x (GDScript + C#)** on Windows PowerShell and easy to adapt for Unity or Unreal. One single source of rules, skills, and guard scripts natively supports **Codex, Antigravity, Claude Code, Cursor, and Pi** with zero duplicated maintenance.

---

## Why Lean-Game-Flow?

Most AI game-dev workflows fall into one of two failure modes:

- **Heavy Studio Bureaucracy** (dozens of role-playing subagents, 70+ skills, multi-stage document gates): you spend months generating megabytes of GDDs, ADRs, traceability registries, and review reruns before writing a single line of gameplay code. Maintaining the process costs more than building the game.
- **Pure Vibe Coding**: you get a flashy demo in hours, then slam into the **Demo Cliff** as soon as 5+ systems interact — tangled state, hardcoded numbers everywhere, broken save data, and an unmaintainable codebase.

**Lean-Game-Flow** targets the high-leverage sweet spot:

1. **Clean Code From Line One, Strict Scope Discipline**: Modern AI takes almost the same time to write clean decoupled code as throwaway spaghetti. We drop the outdated "write dirty prototype then rewrite from scratch" dogma. During exploration (`proto`), we cut **scope and outer shells** (no main menu, settings, save UI, or localization), so validated gameplay evolves directly into the shipping game with zero rewrite.
2. **Thin Guardrails Instead of Heavy Gates**: Zero always-on role-playing directors. Instead, a `<120`-line `AGENTS.md`, 4 directory-level rules, **Golden Examples**, and deterministic PowerShell hooks keep AI output firmly within your architectural expectations.
3. **Code & Playable Builds Are the Single Source of Truth**: Legacy GDDs and ADRs are frozen as a **read-only reference library** — never reverse-synced across half a dozen metadata tables. The rolling status board (`NEXT.md`) is strictly overwritten and capped at 30 lines.
4. **Build Only Reachable Gameplay Paths**: On logic errors, return/assert directly instead of stacking defensive fallbacks for impossible edge cases. Audits hunt only real bugs, architectural boundary violations, state-machine defects, and hot-path performance issues.
5. **Grow Cleanly From Prototype to Shippable Game**: A 1-page `ROADMAP.md` (5 milestones: `M0 → M4`), a `milestone` shift skill used only 4 times across the whole project, and mandatory `Data-Driven` + `Save Impact` lines in every slice plan carry you past the Demo Cliff into content production and release.

---

## Five-Platform Native Support (Single Source of Truth)

| Platform | Rules Entry | Skills Directory | Lifecycle Guard | Shared Guard Core |
|---|---|---|---|---|
| **Codex** | `AGENTS.md` + nested `AGENTS.md` | `.agents/skills/` (`$skill`) | `.codex/hooks.json` + `config.toml` | `tools/workflow/hook-guard.ps1` |
| **Antigravity** | `AGENTS.md` + nested `AGENTS.md` | `.agents/skills/` | `.agents/hooks.json` | `tools/workflow/hook-guard.ps1` |
| **Claude Code** | `CLAUDE.md` (`@AGENTS.md`) | `.claude/skills/` (mirrored) | `.claude/settings.json` | `tools/workflow/hook-guard.ps1` |
| **Cursor** | `AGENTS.md` + `.cursor/rules/*.mdc` | `.cursor/skills/` (mirrored) | `.cursor/hooks.json` | `tools/workflow/hook-guard.ps1` |
| **Pi (`pi-coding-agent`)** | `AGENTS.md` | `.agents/skills/` (native) | `.pi/extensions/lean-game-flow.ts` | `tools/workflow/hook-guard.ps1` |

> **Shared PowerShell Guard Core** (`tools/workflow/hook-guard.ps1`, zero Git Bash or `jq` dependency):
> - **Hard Deny on Destructive Commands**: Blocks `git push --force / -f`, `git reset --hard`, `git clean -f`, recursive deletion of core folders (`src/assets/design`), and `git add -f` on excluded workflow paths.
> - **Pre-Commit Mechanical Checks**: Blocks commits with invalid staged JSON or leaked excluded framework paths; in `slice` mode, warns on `src/gameplay/` → UI coupling or obvious hardcoded gameplay constants.
> - **Human Confirmation Gate**: Triggers interactive confirmation (`force_ask` / `ask` / `ctx.ui.confirm`) on `git commit` and `git push` in Antigravity, Cursor, and Pi, paired with strict explicit-approval rules in `AGENTS.md` for Codex and Claude Code.
> - **Lightweight Session Resume**: Automatically injects the current Git branch and ≤30-line `docs/workflow/NEXT.md` at session start.

---

## Core Workflow: 7 Skills + 5 Lean Living Docs

### The 7 Core Skills (Canonical source: `.agents/skills/`)

| Skill | When to Use | What It Does |
|---|---|---|
| `init-game` | Starting a new game from scratch | Converges a 1-page `GAME_BRIEF`, `ROADMAP`, initial `ARCHITECTURE`, and first playable core-kernel slice in ~10 minutes |
| `adopt-docs` | Adopting a doc-heavy legacy project | Freezes existing `design/` and `docs/architecture/` as read-only reference, distills lean docs, and slices a 3–5 day playable core kernel |
| `proto` | `M0` core-loop validation | Builds the minimal playable core with clean code while strictly banning premature outer-shell work (menus, settings, localization) |
| `slice` | `M1`–`M4` production delivery | Small tweaks execute directly; structural changes align via a **≤20-line plan** (including data config & save impact), then implement + self-verify in one pass |
| `milestone` | Stage transitions (used ~4× per game) | `M0→M1` hardens golden examples, save entry & tests; `M1→M2` sets up data validation & headless balance simulation; `M2→M3` integrates outer UX & blind playtesting; `M3→M4` runs release audit & standalone export smoke test |
| `audit` | On-demand skeptical review | Read-only check for layer violations, Godot pitfalls, state-machine bugs, hot-path allocations, and dead code — explicitly bans pedantic nitpicking |
| `wrap` | End-of-session handoff | Runs `run-verify.ps1`, overwrites `NEXT.md` (≤30 lines), verifies Git delivery boundaries, and asks explicit user approval before commit/push |

### 5-Milestone Progression (`docs/workflow/ROADMAP.md`)

```text
M0 · Core Kernel Validation (proto, 3–7 days)
   └─► milestone: prune dead experiments + mark golden examples + wire unified save & core tests (no rewrite)
M1 · Hardened Skeleton & Full Run Loop (slice, 2–4 weeks)
   └─► milestone: full data-driven content (.tres/JSON) + content validator script + headless balance simulator
M2 · Systems Completion & Content Production (slice, 1–3 months)
   └─► milestone: integrate main menu/settings/save UI/onboarding/localization + blind playtest issue list
M3 · Productization & External Blind Playtesting (slice, 2–6 weeks)
   └─► milestone: full read-only audit + standalone Windows export build smoke test (outside Godot editor)
M4 · Release Freeze & Ship (slice + audit, 1–2 weeks)
```

---

## Quick Start

### 1. Clone the Template

```powershell
git clone https://github.com/Aesma/Lean-Game-Flow.git
```

### 2. Install Into Your Game Project

```powershell
# Scenario A: Install into a new game repo (all 5 platforms; isolates workflow paths via .git/info/exclude by default)
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGame" -Platform all

# Scenario B: Switch from a heavy legacy workflow (e.g., ChatGPT-Game-Studios)
# Recommended: clone a clean copy of your game repo from Git first, then run install.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGameClean" -Platform all

# Scenario C: Install only specific platforms (choices: all, codex, antigravity, claude, cursor, pi)
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGame" -Platform codex,antigravity,pi

# Scenario D: Track workflow files directly in the target Git repository (skip .git/info/exclude)
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Lean-Game-Flow\install.ps1" -Target "D:\Workspace\MyGame" -Platform all -TrackWorkflowInGit
```

> By default, `install.ps1` **preserves** existing `docs/workflow/*.md` files in the target repo (pass `-ForceDocs` to overwrite them). If the target repo already tracks a legacy `AGENTS.md` in Git, the installer reminds you how to untrack it (`git rm --cached AGENTS.md`).

### 3. Run Your First Workflow Skill

- **New project**: invoke `init-game` (`$init-game` in Codex, `/init-game` in Claude Code/Cursor, or mention `init-game` in Antigravity/Pi).
- **Existing doc-heavy project**: invoke `adopt-docs` to freeze legacy docs and carve out the minimal playable kernel.
- **Daily loop**: use `proto` in `M0`, `slice` in `M1`–`M4`, `audit` on demand, and `wrap` before committing.

---

## Repository Structure

```text
Lean-Game-Flow/
├── AGENTS.md                        # Unified root rules (<120 lines)
├── CLAUDE.md                        # Claude Code entry (@AGENTS.md)
├── README.md                        # English README
├── README.zh-CN.md                  # Simplified Chinese README
├── install.ps1                      # One-command installer for all 5 platforms
├── .agents/
│   ├── hooks.json                   # Antigravity lifecycle hooks
│   └── skills/                      # Canonical source of all 7 skills (SSOT)
├── .codex/
│   ├── config.toml                  # Lean Codex runtime defaults
│   └── hooks.json                   # Codex lifecycle hooks
├── .claude/
│   ├── settings.json                # Claude Code hooks
│   └── skills/                      # Mirrored from .agents/skills/
├── .cursor/
│   ├── hooks.json                   # Cursor beforeShellExecution hook
│   ├── rules/*.mdc                  # Cursor root & Godot directory rules
│   └── skills/                      # Mirrored from .agents/skills/
├── .pi/
│   └── extensions/lean-game-flow.ts # Zero-dependency Pi extension (before_agent_start + tool_call)
├── docs/workflow/                   # 5 lean living doc templates
│   ├── GAME_BRIEF.md
│   ├── ROADMAP.md
│   ├── ARCHITECTURE.md
│   ├── GODOT_GOTCHAS.md
│   └── NEXT.md
├── src-rules/                       # 4 directory-scoped AGENTS.md templates (gameplay/core/ui/prototypes)
└── tools/workflow/
    ├── hook-guard.ps1               # Unified 5-platform guard core
    ├── run-verify.ps1               # Unified verifier (JSON / dotnet build / custom content check / tests)
    ├── git-boundary-check.ps1       # Prevents excluded workflow files from leaking into staged commits
    └── sync-adapters.ps1            # Mirrors .agents/skills/ -> .claude/skills/ and .cursor/skills/
```

---

## Customization & Maintenance

- **Evolve Your Guardrails**: Whenever an AI makes an unexpected mistake, don't add a new workflow step — append a single 1-line rule to Section 6 of `AGENTS.md`.
- **Edit Skills in One Place**: Always edit `.agents/skills/<name>/SKILL.md`, then sync the Claude Code and Cursor mirrors:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\tools\workflow\sync-adapters.ps1"
```

- **Plug In Project Checks**: Once you reach `M1`/`M2`, add `tools/run-tests.ps1` (e.g., GdUnit4) or `tools/validate-content.ps1` (content schema & ID link checks) to your game repo — `tools/workflow/run-verify.ps1` discovers and runs them automatically.
