#!/usr/bin/env bash
set -euo pipefail

SESSION_NAME="${SESSION_NAME:-athena-6x}"
WT_ROOT="${WT_ROOT:-../Athena-worktrees}"
REFRESH_INTERVAL="${REFRESH_INTERVAL:-5}"
TAIL_LINES="${TAIL_LINES:-12}"
MODE="watch"

usage() {
  cat <<'USAGE'
Claude CLI Session Monitor (compact view)

Usage:
  monitor-compact.sh [options]

Options:
  -s, --session <name>     tmux session name (default: athena-6x)
  -w, --worktrees <path>   worktree root path (default: ../Athena-worktrees)
  -r, --refresh <sec>      refresh interval in seconds (default: 5)
  -n, --lines <num>        pane capture lines for summary (default: 12)
      --once               print once and exit
  -h, --help               show help
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--session) SESSION_NAME="$2"; shift 2 ;;
    -w|--worktrees) WT_ROOT="$2"; shift 2 ;;
    -r|--refresh) REFRESH_INTERVAL="$2"; shift 2 ;;
    -n|--lines) TAIL_LINES="$2"; shift 2 ;;
    --once) MODE="once"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

command -v tmux >/dev/null 2>&1 || { echo "tmux not found" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git not found" >&2; exit 1; }

trim_line() {
  sed -E 's/\x1B\[[0-9;]*[A-Za-z]//g; s/[[:cntrl:]]//g; s/[[:space:]]+/ /g; s/^ //; s/ $//'
}

pane_last_line() {
  local pane="$1"
  tmux capture-pane -pt "$pane" -S "-${TAIL_LINES}" 2>/dev/null | trim_line | awk 'NF {last=$0} END {print last}'
}

print_worktrees() {
  echo "Worktrees"
  printf '%-30s %-30s %-10s\n' "NAME" "BRANCH" "CHANGES"
  printf '%-30s %-30s %-10s\n' "------------------------------" "------------------------------" "----------"

  if [[ ! -d "$WT_ROOT" ]]; then
    printf '%-30s %-30s %-10s\n' "(missing)" "-" "-"
    return
  fi

  local any=0
  for d in "$WT_ROOT"/*; do
    [[ -d "$d" ]] || continue
    if ! git -C "$d" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      continue
    fi
    any=1
    local name branch changes
    name="$(basename "$d")"
    branch="$(git -C "$d" rev-parse --abbrev-ref HEAD 2>/dev/null || echo '-')"
    changes="$(git -C "$d" status --short | wc -l | tr -d ' ')"
    [[ "$changes" == "0" ]] && changes="clean" || changes="dirty:$changes"
    printf '%-30s %-30s %-10s\n' "$name" "$branch" "$changes"
  done

  [[ "$any" -eq 0 ]] && printf '%-30s %-30s %-10s\n' "(no worktrees)" "-" "-"
}

print_sessions() {
  echo "Sessions (tmux: $SESSION_NAME)"
  printf '%-5s %-20s %-8s %s\n' "IDX" "WINDOW" "ACT" "LAST OUTPUT"
  printf '%-5s %-20s %-8s %s\n' "-----" "--------------------" "--------" "------------------------------"

  if ! tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
    printf '%-5s %-20s %-8s %s\n' "-" "(session missing)" "-" "-"
    return
  fi

  while IFS='|' read -r idx win_name act; do
    local pane="${SESSION_NAME}:${idx}" last
    last="$(pane_last_line "$pane")"
    [[ -n "$last" ]] || last="(no output yet)"
    [[ "$act" == "1" ]] && act="active" || act="-"
    printf '%-5s %-20s %-8s %s\n' "$idx" "$win_name" "$act" "$last"
  done < <(tmux list-windows -t "$SESSION_NAME" -F '#I|#W|#{window_activity_flag}')
}

render() {
  [[ "$MODE" != "once" ]] && clear
  echo "Claude CLI Session Monitor (compact) | $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "Refresh: ${REFRESH_INTERVAL}s | Ctrl+C to exit"
  echo
  print_worktrees
  echo
  print_sessions
}

if [[ "$MODE" == "once" ]]; then
  render
  exit 0
fi

while true; do
  render
  sleep "$REFRESH_INTERVAL"
done
