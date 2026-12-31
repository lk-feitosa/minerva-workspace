<div align="center">

<img src="assets/logo.png" alt="Minerva Logo" width="200" style="border-radius: 20px; box-shadow: 0 8px 24px rgba(0,0,0,0.4);" />

# Minerva & AI Agents Ecosystem

**Unified Multi-Agent `init` Hub (`/minerva-setup` & `/minerva`), Single Global Root (`~/.minerva`), Per-Project Context Economy & Obsidian Vault.**

**[English](README.en.md)** | **[Português](README.md)**

[![Platform: Windows | Linux | macOS](https://img.shields.io/badge/platform-Windows%20|%20Linux%20|%20macOS-informational.svg?style=flat-square)](#-pc-installation-1x-per-machine)
[![skills.sh](https://skills.sh/b/lk-feitosa/minerva-workspace)](https://skills.sh/lk-feitosa/minerva-workspace)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg?style=flat-square)](LICENSE)

</div>

---

## Why This Project Exists

AI coding tools evolve every week, and every CLI or IDE creates its own isolated folder (`~/.claude`, `~/.codex`, `~/.gemini`, `~/.agents`). For anyone getting started — or switching between models daily — this forces you to re-download the same skills across different paths, reconfigure MCP servers, and repeat project rules over and over.

**`minerva-workspace`** is built as a centralized **`init` in `~/.minerva`**:

1. **One Global Root (`~/.minerva` / `%USERPROFILE%\.minerva`):** install once via **`/minerva-setup`** (or `setup.ps1`/`setup.sh`); the installer scans pre-existing **skills and global MCPs** across your system (migrating and merging with zero duplicates), installs all curated project skills from `skills.sh`, and links **Claude Code**, **Codex**, **Antigravity / Gemini CLI**, and **[Maestri](https://www.themaestri.app/pt-br)** to the exact same folder.
2. **Lean Per-Project Bootstrap (`/minerva`):** outside a project your shell stays clean; inside any repo, select the **Minerva Persona** and run **`/minerva`** to execute the deterministic project setup in **default lean mode (~1-2s)**: `.gitignore`, `.agents/`, `docs/`, `.mcp.json`, `ponytail`, `ai-memory`, `context-mode`, `.kanban/board.json` — without starting servers or probing quotas. Use **`/minerva --full`** when you want the Dashboard `:3333` + Kanban `:3334` + quotas + Maestri Portals. The host is detected in `.agents/runtime.json` (`mode: "governance"` by default, `"full"` with `--full`).
3. **Smart Multi-Model Orchestration (Anti-Monoculture + Automatic AI Failover):** when delegating tasks to **Team CODES**, Minerva queries local CLIs directly to pick the best model per role based on your **live accounts and quotas** (never spawning a monoculture team on a single AI) and, if a terminal fails, **automatically switches to another available AI** and hands off the task (instead of throwing an error or coding it herself).

---

## Skill Commands (`skills.sh`)

Installing via `skills.sh` (`npx skills add lk-feitosa/minerva-workspace -g -y`) gives you the following slash commands:

| Command | Scope | Purpose |
| :--- | :--- | :--- |
| **`/minerva-setup`** | **1x on PC** (Any terminal) | Clones/updates `~/.minerva`, migrates existing skills & global MCPs without duplicates, creates CLI junctions, and installs the full catalog + `painel-agents` & `kanban-agents`. |
| **`/minerva`** | **Inside each Project Workspace** | **Default lean mode (~1-2s):** auto-detects the host (`Maestri`, `Antigravity App`, IDE, or CLI), scaffolds governance (`MINERVA.md`, `roles/`, `docs/`, `.mcp.json` with `context-mode` + `ai-memory`, `.kanban/board.json`, `.agents/skills.json`), enables `ponytail`, and activates token-saving orchestration, Gate Triplo, and native subagents / Team CODES. **No** Dashboard/Kanban servers and **no** quota probing. `--lite`/`--no-services` remain accepted as legacy aliases. |
| **`/minerva --full`** | **Inside a Project Workspace (UI + Quotas opt-in)** | Runs the default bootstrap **and** starts/recovers Dashboard `:3333+`, Kanban `:3334+`, Maestri Portals, and queries CLI quotas. Persists `mode: "full"` in `.agents/runtime.json`. |
| **`/minerva-clean`** | **Inside a Project Workspace** | Surgically removes Minerva artifacts from the project (`--clean` / `/minervaend`) while preserving source code and edited `docs/`. |
| **`/painel-agents`** | Project / Global | Opens, inspects quotas, or auto-heals the **Agent Dashboard** (`http://127.0.0.1:3333`). |
| **`/kanban-agents`** | Project | Opens or manages the project's **Minimalist Kanban** (`http://127.0.0.1:3334` / `.kanban/board.json`). |

---

## Global Structure (`~/.minerva`)

```text
~/.minerva/ (or %USERPROFILE%\.minerva -> single canonical root)
│
├── skills/                            <-- All centralized skills (5 authorial + 20 packages via skills.sh)
│   ├── minerva-setup/                 <-- /minerva-setup (Global PC setup)
│   ├── minerva/                       <-- /minerva (Per-project multi-host bootstrap & orchestration)
│   ├── minerva-clean/                 <-- /minerva-clean (Safely remove Minerva from a project)
│   ├── painel-agents/                 <-- /painel-agents (Dashboard :3333)
│   └── kanban-agents/                 <-- /kanban-agents (Kanban :3334)
├── templates/project/                 <-- /minerva bootstrap templates (.agents/, docs/, .kanban/, .mcp.json, rtk)
├── skills-manifest.json               <-- Single unified skills list (no core/full split)
├── mcp_config.json                    <-- Global MCP servers (ai-memory, rea, agent-desktop)
├── toolkits/                          <-- minerva_bootstrap.py, minerva_quotas.py, agent_sort.py & statusline
├── setup.bat                          <-- Windows installer (CMD)
├── setup.ps1                          <-- Windows installer (PowerShell)
└── setup.sh                           <-- Linux & macOS installer
```

---

## PC Installation (1x per Machine)

### Option A — Via `skills.sh` + `/minerva-setup`:
```bash
npx skills add lk-feitosa/minerva-workspace -g -y
```
Then open your agent in the terminal and run **`/minerva-setup`**.

### Option B — Direct Clone + Native Installer:

**Windows (PowerShell):**
```powershell
git clone https://github.com/lk-feitosa/minerva-workspace.git $HOME\.minerva
cd $HOME\.minerva
.\setup.ps1
```

**Linux / macOS:**
```bash
git clone https://github.com/lk-feitosa/minerva-workspace.git ~/.minerva
cd ~/.minerva
chmod +x setup.sh && ./setup.sh
```

**What `/minerva-setup` (`setup.ps1` / `setup.sh`) automates:**
1. **Deduplicated Skill Migration:** scans `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/config/skills`, and `~/.agents/skills`, moving them into `~/.minerva/skills` with zero duplicates.
2. **Deduplicated Global MCP Sync:** merges global MCPs (`ai-memory`, `rea`, `agent-desktop`) into `~/.gemini/mcp_config.json` and `~/.claude.json` while preserving your existing custom MCPs (keeping `context-mode` scoped to each project's `.mcp.json`).
3. **Full Catalog Install:** installs all 20 curated skill packages from `skills-manifest.json` via `npx skills add` and checks/clones `painel-agents` & `kanban-agents` in `~/.minerva/tools/`.
4. **Antigravity/Gemini skill links:** creates per-skill links in `~/.gemini/skills`, `~/.gemini/antigravity/skills`, and `~/.gemini/antigravity-cli/skills`, preserving third-party skills already installed. **Already installed before?** Run `/minerva-setup` (or `setup.ps1`/`setup.sh`) again to create these links and restart the Antigravity App.

> **Prerequisites:** Python 3.8+ (3.10+ recommended; on Windows try `python`, `py -3`, or `python3`) for `/minerva` and, in `--full` mode, for Dashboard/Kanban; Node.js/npx to install skills and MCPs; Git for the branch flow.

---

## How to Use Inside a Project (Step by Step)

Whenever you open a new or existing project:

1. **Step 1 — Open your project terminal or IDE:** works in **[Maestri Canvas](https://www.themaestri.app/pt-br)** (select the **"Minerva - Orquestrador Central"** role/persona), **Antigravity App**, IDEs, or standalone CLI terminals.
2. **Step 2 — Run `/minerva`:** `minerva_bootstrap.py` detects the active host in `.agents/runtime.json`, persists the mode (`governance` by default) and adapts orchestration automatically. Use `/minerva --full` only when you want Dashboard + Kanban + quotas.

> **New chat in the same project (Antigravity App, IDE, or CLI):** governance lives on disk (`.agents/`, `AGENTS.md`, `docs/`, `.kanban/`, `ai-memory`), so **nothing needs to be recreated**. An agent that loads `AGENTS.md`/`.agents/MINERVA.md` continues where you left off; if the Minerva persona is not active in the new chat (or `/` does not list `minerva`), run `/minerva` again (fast/idempotent, ~1-2s: never overwrites docs, board, or roles and in default mode never starts services) or tell the agent **"follow `.agents/MINERVA.md`"**. If the command does not exist, run `/minerva-setup` and restart the app.

### What `/minerva` (default mode) executes inside the project workspace:
1. **1-Command Bootstrap (`minerva_bootstrap.py`):** detects the host and writes `.agents/runtime.json` (`mode: "governance"`), shields `.gitignore`, scaffolds `.agents/` (`AGENTS.md`, `MINERVA.md`, `roles/` for every on-demand role), `docs/` (`spec.md`, `architecture.md`, `adr/`), `.kanban/board.json`, and classifies project skills in `.agents/skills.json` (**DAILY vs. LIBRARY** via `agent_sort.py`, only when missing/stale).
2. **Active Token Economy:** configures workspace `.mcp.json` (`context-mode` + `ai-memory`), enables the optional local `rtk` hook in `.claude/settings.local.json` (when installed/applicable), and enforces **`ponytail`** minimal-diff discipline.
3. **No servers by default:** does **not** start Dashboard/Kanban, does **not** probe quotas, and does **not** touch Maestri portals. The board lives in `.kanban/board.json` (updated in real time by Minerva); the team runs via native subagents (or Team CODES in Maestri) with short handoffs. *(To remove Minerva from a project later, run `/minerva-clean`).*
4. **Templates preserved:** re-running `/minerva` never overwrites `.agents/MINERVA.md`, `roles/*.md`, `docs/`, `AGENTS.md`, or `.kanban/board.json`; pass `--force` to re-sync the governance templates (`.agents/` and `AGENTS.md`; `docs/` and `board.json` are never overwritten).
5. **Mandatory Backlog Approval Gate, `feature/* → test → main` Git Flow + Previous Sprint Archiving (`--archive-sprint`):** upon receiving a request, archives the previous sprint into `.kanban/archive/`, creates **the complete task Backlog in `.kanban/board.json`**, and **waits for your explicit Backlog approval ("OK")** before the team starts executing tasks. After OK, `--start-feature "<slug>"` initializes git if needed, commits pending governance on `test`, and creates `feature/<slug>`; after QA + build + Reviewer approval, `--merge-to-test` integrates it into `test`; and `test → main` happens only via `--promote-test` after your explicit approval.
6. **On-Demand Team + Per-Role Skill & MCP Plan (`agent_sort.py --team-plan` + Opt-In `find-skills`):** before the team starts, Minerva infers active roles from the demand signals (e.g., UI+API → Front-End, Back-End, Test & QA and Reviewer; docs-only → Docs & Spec and Reviewer), then outputs each active role's Tier N-1 model alongside its exact skills and MCPs (Local-First) so you can approve, add, swap, or remove them at the Gate — triggering **`find-skills`** (`npx skills find`) only on local gaps or explicit request, never installing without approval.

### What `/minerva --full` (opt-in) adds:
1. **Dashboard (`3333+`), Kanban (`3334+`) & Multi-Project Isolation:** starts/recovers both background servers scoped strictly to the active project (if multiple workspaces run simultaneously, each project automatically gets its own free ports — e.g., `3333/3334`, `3335/3336` — and isolated cache without colliding or mixing boards). Inside **Maestri**, it reuses/reloads existing Portals without duplicates; inside **Antigravity App / IDEs**, it runs standalone via native subagents without touching unrelated `~/.maestri/` workspaces.
2. **All Models & Quotas Directly from Local CLIs + Tier N-1 Policy (`minerva_quotas.py` — Anti-Monoculture):** queries installed CLIs directly (`agy`, `codex`, `claude`) to list **every available model** and defaults to the **Tier N-1 / daily workhorse model** of each account (e.g., `Hydrogen` below `Neon`/`Argon` on Gemini; `Sonnet` below `Fable`/`Opus` on Claude; `medium` effort on Codex), reserving the flagship top model only when explicitly requested (`--top-tier`), **without spawning an all-same-AI monoculture team**.
3. **Configurable Ephemeral vs. Persistent Sessions + Automatic Terminal AI Failover (Maestri):** lets you choose between **ephemeral workspace-isolated sessions in `.agents/cache/`** (so your global CLI `/resume` list is never polluted by sub-agent sessions) or **persistent sessions** (1 reused session per role). If a terminal fails in Maestri, Minerva **replaces it in-place (`--replace`) with another available AI and hands off the task** (never erroring out or coding it herself).
4. **Already-running services:** running default `/minerva` after a `--full` does **not** stop Dashboard/Kanban that were already running; the script reports the active URLs and records `services_running` in `.agents/runtime.json`. To stop them, use `/minerva-clean` (or close the processes).

### What Minerva replies when `/minerva` completes:

1. The workspace checklist and exact file paths created (`.gitignore`, `.agents/`, `docs/`, `.mcp.json`, `rtk`, `skills.json`, `.kanban/board.json`) plus the mode saved in `.agents/runtime.json`. In `--full` mode, also the real Dashboard `:3333+` and Kanban `:3334+` URLs.
2. In `--full` mode (including inside Maestri): the **live Accounts, Models & Quotas table** pulled directly from your local CLIs (`agy`, `codex`, `claude`) with the **Anti-Monoculture + Failover** recommendation for Team CODES. In default mode, only the host's static Tier N-1 allocation (no quota probe).
3. **One question to get started:** **What is the first feature or task we are building?** (In `--full` mode inside Maestri, also the session mode: `ephemeral` recommended or `persistent`.)

---

## Complete Map of Saved Paths & Local Ports

| Component | Local Path / URL | Scope |
| :--- | :--- | :--- |
| **Minerva Single Root** | `~/.minerva` (`%USERPROFILE%\.minerva`) | Global (PC) |
| **Centralized Skills** | `~/.minerva/skills` *(linked via junction/symlink to `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/config/skills`, and `~/.agents/skills`; per-skill links in `~/.gemini/skills`, `~/.gemini/antigravity/skills`, and `~/.gemini/antigravity-cli/skills`)* | Global (PC) |
| **Global MCP Config** | `~/.minerva/mcp_config.json` *(merged into `~/.gemini/mcp_config.json` and `~/.claude.json`)* | Global (PC) |
| **Agent Dashboard (Web / Portal)** | `http://localhost:3333` *(optional, `/minerva --full` only; installed at `~/.minerva/tools/painel-agents`)* | Local Server |
| **Minimalist Kanban (Web / Portal)** | `http://localhost:3334` *(optional, `/minerva --full` only; installed at `~/.minerva/tools/kanban-agents`)* | Local Server |
| **Governance, Roles & Laws (`/minerva`)** | `<PROJECT>/.agents/MINERVA.md`, `.agents/AGENTS.md`, `.agents/roles/` | Per Project |
| **Project Skills & Session Mode** | `<PROJECT>/.agents/skills.json` & `<PROJECT>/.agents/session-mode.json` (cache in `.agents/cache/`) | Per Project |
| **Spec, Architecture & ADRs** | `<PROJECT>/docs/spec.md`, `<PROJECT>/docs/architecture.md`, `<PROJECT>/docs/adr/` | Per Project |
| **Project Kanban Board File** | `<PROJECT>/.kanban/board.json` | Per Project |
| **Workspace MCPs & Context Economy** | `<PROJECT>/.mcp.json` (`context-mode` + `ai-memory`) & `<PROJECT>/.claude/settings.local.json` (`rtk`) | Per Project |

### How to Clear Minerva's Context Without Losing Connections or Project State

When the context window fills after several sprints (or when opening a new chat in the same project), **you lose nothing by clearing the conversation**, because identity and state live in project files (`.agents/MINERVA.md`, `docs/spec.md`, `.kanban/board.json`, `.ai-memory/`) and in the Maestri Role. In Antigravity App/IDE, the new chat continues from those files; running `/minerva` again is optional and idempotent:

1. **Full Cleanup Keeping the Ropes in Maestri *(Recommended)*:**
   * In the **same Minerva terminal** on the Maestri Canvas (to keep the ropes connected to Team CODES), confirm the **`Minerva - Orquestrador Central`** Role is selected at the top.
   * Type **`/clear`** (or **`/new`**, or click **Restart** in the terminal) and then type **`/minerva`** (or send your next request directly). It restarts with **0% context**, automatically loading `.agents/MINERVA.md`, `docs/spec.md`, and `.kanban/board.json`.
2. **Quick Compaction (`/compact`):**
   * Type **`/compact`** in the terminal to summarize the old history and free context window without ending the current chat.

---

## Official Companion Apps

Full installation guides and technical specs live in each upstream repository:

| Project | Port | Role in Ecosystem | Official Repository |
| :--- | :--- | :--- | :--- |
| **Painel de Agentes** | `127.0.0.1:3333` | Passive telemetry, 3D quotas, live logs, and architecture graph | [`lk-feitosa/painel-agents`](https://github.com/lk-feitosa/painel-agents) |
| **Kanban Agents** | `127.0.0.1:3334` | Lightweight offline board saved to `.kanban/board.json` per repo | [`lk-feitosa/kanban-agents`](https://github.com/lk-feitosa/kanban-agents) |

---

## Credits, Attribution & Licenses

All intellectual property, trademarks, and third-party code belong strictly to their original authors. Full attribution links:  
**[CREDITS.md](CREDITS.md)** *(Português: [CREDITS.pt-br.md](CREDITS.pt-br.md))*
