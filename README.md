# claude-cli-session-monitor

A tiny terminal monitor for **multi-session Claude Code CLI** workflows.

It shows, in one screen:

- Git status across multiple worktrees/branches
- Live output snippets from tmux windows running Claude CLI sessions

Designed for orchestration scenarios like “6 parallel Claude sessions, one branch per session”.

---

## Features

- **Full view**: detailed pane tails + per-worktree file changes
- **Compact view**: always-on dashboard for long-running monitoring
- Works with any tmux session name and any worktree root
- `--once` mode for CI/log snapshots

---

## Requirements

- `bash` (macOS/Linux/WSL)
- `tmux`
- `git`

---

## Installation

### Option A: clone

```bash
git clone https://github.com/MackDing/claude-cli-session-monitor.git
cd claude-cli-session-monitor
chmod +x scripts/*.sh
```

### Option B: copy scripts only

Copy `scripts/monitor-full.sh` and `scripts/monitor-compact.sh` into your own repo/tooling folder.

---

## Usage

### 1) Full dashboard

```bash
./scripts/monitor-full.sh \
  --session athena-6x \
  --worktrees ../Athena-worktrees
```

Single snapshot:

```bash
./scripts/monitor-full.sh --once
```

### 2) Compact dashboard (recommended for always-on)

```bash
./scripts/monitor-compact.sh \
  --session athena-6x \
  --worktrees ../Athena-worktrees \
  --refresh 5
```

Single snapshot:

```bash
./scripts/monitor-compact.sh --once
```

---

## Common flags

- `--session <name>`: tmux session name
- `--worktrees <path>`: root directory containing worktrees
- `--refresh <seconds>`: auto-refresh interval
- `--lines <N>`: lines captured from pane tail
- `--once`: print once and exit

---

## Typical workflow

1. Create worktrees (`../Athena-worktrees/*`)
2. Start tmux session with N Claude windows
3. Run compact monitor in another terminal
4. Use full monitor for deeper inspection when needed

---

## Keep in project or not?

Recommended:

- **Keep this tool in its own open-source repo** as the canonical source.
- In project repos, keep only a **thin wrapper script** (or pinned copy) for local convenience.

Why:

- Reusable across projects
- Easier versioning and maintenance
- Avoids project-specific bloat while preserving local DX

---

## License

MIT


---

## 🦞 OPC Ecosystem

> Built by [@MackDing](https://github.com/MackDing) — One-Person Company infrastructure powered by AI agents.

| Project | What it does |
|---------|-------------|
| [**opc.ren**](https://opc.ren) | OPC founder hub — tools, signals, community |
| [**CodexClaw**](https://github.com/MackDing/CodexClaw) | Telegram bot for remote Codex access with MCP + subagent routing |
| [**awesome-ai-api**](https://github.com/MackDing/awesome-ai-api) | Leaderboard of 200+ AI API gateways & relays |
| [**claude-context-health**](https://github.com/MackDing/claude-context-health) | Diagnose & fix Claude Code session degradation |
| [**opc-daily-signal**](https://github.com/MackDing/opc-daily-signal) | AI-powered daily decision intelligence for OPC founders |
| [**doc-preprocess-hub**](https://github.com/MackDing/doc-preprocess-hub) | Enterprise document preprocessing — MinerU + docling |
