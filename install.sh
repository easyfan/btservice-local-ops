#!/usr/bin/env bash
# install.sh — btservice-local-ops Claude Code plugin installer
#
# Usage:
#   ./install.sh              # install to ~/.claude/
#   ./install.sh --dry-run    # preview without writing
#   ./install.sh --uninstall  # remove installed files
#   CLAUDE_DIR=/path ./install.sh       # custom target (env var)
#   ./install.sh --target=/path         # custom target (flag)

set -euo pipefail

# ── Resolve real script dir (symlink-safe) ────────────────────────────────────
SCRIPT_PATH="$0"
while [ -L "$SCRIPT_PATH" ]; do
  link_dir="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
  SCRIPT_PATH="$(readlink "$SCRIPT_PATH")"
  [[ "$SCRIPT_PATH" != /* ]] && SCRIPT_PATH="$link_dir/$SCRIPT_PATH"
done
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"

# ── Config ────────────────────────────────────────────────────────────────────
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
DRY_RUN=false
UNINSTALL=false

for arg in "$@"; do
  case "$arg" in
    --dry-run)    DRY_RUN=true ;;
    --uninstall)  UNINSTALL=true ;;
    --target=*)   CLAUDE_DIR="${arg#--target=}" ;;
    --target)     shift; CLAUDE_DIR="$1" ;;
    --help|-h)
      echo "Usage: ./install.sh [--dry-run] [--uninstall] [--target=<path>]"
      echo "  CLAUDE_DIR=/path ./install.sh   # custom Claude config dir (env var)"
      echo "  ./install.sh --target=/path     # custom Claude config dir (flag)"
      exit 0 ;;
  esac
done

# ── Helpers ───────────────────────────────────────────────────────────────────
info()  { printf "  %s\n" "$*"; }
ok()    { printf "  \033[32m✓\033[0m %s\n" "$*"; }
skip()  { printf "  \033[2m– %s (up to date)\033[0m\n" "$*"; }
warn()  { printf "  \033[33m! %s\033[0m\n" "$*"; }
run()   { $DRY_RUN || "$@"; }

# ── Files to install: src relative to SCRIPT_DIR → dst relative to CLAUDE_DIR
SRCS=(
  "agents/btservice-local-ops.md"
)
DSTS=(
  "agents/btservice-local-ops.md"
)

# ── Header ────────────────────────────────────────────────────────────────────
echo ""
echo "  btservice-local-ops — Claude Code plugin"
echo "  Target: $CLAUDE_DIR"
$DRY_RUN && echo "  Mode: DRY RUN (no files modified)"
echo ""

# ── Check Claude Code ─────────────────────────────────────────────────────────
if ! command -v claude &>/dev/null; then
  warn "'claude' CLI not found. Install Claude Code first: https://claude.ai/code"
  echo ""
fi

# ── Uninstall ─────────────────────────────────────────────────────────────────
if $UNINSTALL; then
  echo "  Uninstalling..."
  for rel_dst in "${DSTS[@]}"; do
    dst="$CLAUDE_DIR/$rel_dst"
    if [ -f "$dst" ]; then
      run rm "$dst"
      ok "Removed $dst"
    else
      skip "$(basename "$dst") (not found)"
    fi
  done
  echo ""
  echo "  Uninstall complete."
  echo ""
  exit 0
fi

# ── Install ───────────────────────────────────────────────────────────────────
changed=0

for i in "${!SRCS[@]}"; do
  rel_src="${SRCS[$i]}"
  rel_dst="${DSTS[$i]}"
  src="$SCRIPT_DIR/$rel_src"
  dst="$CLAUDE_DIR/$rel_dst"
  dst_dir="$(dirname "$dst")"

  [ -d "$dst_dir" ] || run mkdir -p "$dst_dir"

  if [ -f "$dst" ] && diff -q "$src" "$dst" &>/dev/null; then
    skip "$(basename "$dst")"
  else
    [ -f "$dst" ] && info "Updating  $rel_src..." || info "Installing $rel_src..."
    run cp "$src" "$dst"
    ok "$(basename "$dst") → $dst"
    changed=$((changed + 1))
  fi
done

# ── Footer ────────────────────────────────────────────────────────────────────
echo ""
if $DRY_RUN; then
  echo "  $changed file(s) would be modified."
else
  echo "  Done! $changed file(s) installed."
  echo ""
  echo "  Quick start (needs Docker/colima):"
  echo "    Ask Claude: \"搭建 btservice\" / \"bootstrap btservice\"  → §0 clones + builds"
  echo "    Ask Claude: \"检查 btservice\" / \"btservice 状态\"        → health check"
fi
echo ""
