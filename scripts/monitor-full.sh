#!/usr/bin/env bash
set -euo pipefail

SESSION_NAME="${SESSION_NAME:-athena-6x}"
WT_ROOT="${WT_ROOT:-../Athena-worktrees}"
TAIL_LINES="${TAIL_LINES:-20}"
REFRESH_INTERVAL="${REFRESH_INTERVAL:-8}"
MODE="watch"

usage() {
  cat <<'USAGE'
Claude CLI Session Monitor (full view)

Usage:
  monitor-full.sh [options]

Options:
  -s, --session <name>     tmux session name (default: athena-6x)
  -w, --worktrees <path>   worktree root path (default: ../Athena-worktrees)
  -n, --lines <num>        tail lines per tmux window (default: 20)
  -r, --refresh <sec>      refresh interval in seconds (default: 8)
      --once               print once and exit
  -h, --help               show help
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--session) SESSION_NAME="$2"; shift 2 ;;
    -w|--worktrees) WT_ROOT="$2"; shift 2 ;;
    -n|--lines) TAIL_LINES="$2"; shift 2 ;;
    -r|--refresh) REFRESH_INTERVAL="$2"; shift 2 ;;
    --once) MODE="once"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

command -v tmux >/dev/null 2>&1 || { echo "tmux not found" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git not found" >&2; exit 1; }

print_worktree_status() {
  echo "## Worktree Git Status ($WT_ROOT)"

  if [[ ! -d "$WT_ROOT" ]]; then
    echo "  - worktree root not found"
    echo
    return
  fi

  local found=0
  for d in "$WT_ROOT"/*; do
    [[ -d "$d" ]] || continue
    if git -C "$d" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      found=1
      local name branch count state
      name="$(basename "$d")"
      branch="$(git -C "$d" rev-parse --abbrev-ref HEAD 2>/dev/null || echo '-')"
      count="$(git -C "$d" status --short | wc -l | tr -d ' ')"
      if [[ "$count" -gt 0 ]]; then
        state="dirty:$count"
      else
        state="clean"
      fi
      echo
      echo "### [$name] branch=$branch $state"
      git -C "$d" status --short | sed 's/^/  /' | head -n 12
    fi
  done

  if [[ "$found" -eq 0 ]]; then
    echo "  - no git worktrees found"
  fi
  echo
}

print_tmux_windows() {
  echo "## tmux Session Output (session: $SESSION_NAME, tail=$TAIL_LINES)"

  if ! tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
    echo "  - tmux session not found"
    echo
    return
  fi

  local line idx name
  while IFS= read -r line; do
    idx="${line%%:*}"
    name="${line#*:}"
    echo
    echo "### [$idx] $name"
    tmux capture-pane -pt "${SESSION_NAME}:${idx}" -S "-${TAIL_LINES}" 2>/dev/null | sed 's/^/  /'
  done < <(tmux list-windows -t "$SESSION_NAME" -F '#I:#W')

  echo
}

render() {
  if [[ "$MODE" != "once" ]]; then
    clear
  fi
  echo "Claude CLI Session Monitor (full)"
  echo "Generated: $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "----------------------------------------------------------------"
  print_worktree_status
  print_tmux_windows
  echo "Tip: Ctrl+C to stop"
}

if [[ "$MODE" == "once" ]]; then
  render
  exit 0
fi

while true; do
  render
  sleep "$REFRESH_INTERVAL"
done
