#!/bin/bash
# Claude Code status line — model, branch, context usage
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name // "?"')
CWD=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
USED_PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0')

RESET="\033[0m"
DIM="\033[2m"
BOLD="\033[1m"
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
BLUE="\033[34m"

BRANCH=""
if [ -n "$CWD" ] && [ -d "$CWD" ]; then
    BRANCH=$(git -C "$CWD" branch --show-current 2>/dev/null)
fi
[ -z "$BRANCH" ] && BRANCH=$(git branch --show-current 2>/dev/null)

BRANCH_PART=""
[ -n "$BRANCH" ] && BRANCH_PART=" ${DIM}on${RESET} ${CYAN}${BRANCH}${RESET}"

CTX_COLOR="$GREEN"
USED_INT=${USED_PCT%.*}
if [ "$USED_INT" -ge 80 ] 2>/dev/null; then
    CTX_COLOR="$RED"
elif [ "$USED_INT" -ge 50 ] 2>/dev/null; then
    CTX_COLOR="$YELLOW"
fi

echo -e "${BOLD}${BLUE}${MODEL}${RESET}${BRANCH_PART} ${DIM}|${RESET} ${CTX_COLOR}${USED_PCT}%${RESET} ${DIM}ctx${RESET}"
