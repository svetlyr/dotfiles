#!/usr/bin/env bash
# Claude Code status line — cwd | branch | cache
# Colors sourced from Ghostty "Horizon" theme
# Theme file: /Applications/Ghostty.app/Contents/Resources/ghostty/themes/Horizon

input=$(cat)

# -- colours: Horizon true-color palette --
RESET='\033[0m'

C_BRANCH='\033[38;2;238;100;172m'  # palette 5  #ee64ac  magenta      — git branch
C_CTX_OK='\033[38;2;41;211;152m'  # palette 2  #29d398  green        — cache green
C_CTX_WARN='\033[38;2;250;183;149m' # palette 3 #fab795 peach/amber  — cache yellow
C_CTX_LOW='\033[38;2;233;86;120m'  # palette 1  #e95678  red         — cache red
C_TIMER='\033[38;2;38;187;217m'   # palette 4  #26bbd9  blue         — cache timer
C_CWD='\033[38;2;250;230;150m'    # palette 11 #fae696  yellow       — cwd
C_SEP='\033[38;2;102;102;102m'    # palette 8  #666666  bright black — separators

SEP="${C_SEP}│${RESET}"

# -- 2. cwd --
cwd=$(echo "$input" | jq -r '.cwd // .workspace.current_dir // empty')
[ -z "$cwd" ] && cwd="$(pwd)"
# Abbreviate home directory as ~
display_cwd="${cwd##*/}"
CWD_PART="${C_CWD}${display_cwd}${RESET}"

# -- 3. git branch (from transcript path or direct git query) --
branch=""
if git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null \
          || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
fi
if [ -n "$branch" ]; then
    BRANCH_PART="${C_BRANCH}$(printf '\xee\x82\xa0') ${branch}${RESET}"
else
    BRANCH_PART=""
fi

# -- 5. prompt cache: prompt-cache-control mod writes "<color>\t<text>" per session --
CACHE_PART=""
sid=$(echo "$input" | jq -r '.session_id // empty')
cache_file="$HOME/.claude/cache-status/$sid"
if [ -n "$sid" ] && [ -f "$cache_file" ] && IFS=$'\t' read -r cache_color cache_text < "$cache_file"; then
    case "$cache_color" in
        green)  c="$C_CTX_OK" ;;
        yellow) c="$C_CTX_WARN" ;;
        red)    c="$C_CTX_LOW" ;;
        *)      c="$C_SEP" ;;
    esac
    CACHE_PART="${c}${cache_text%% · *}${RESET}"
    [[ $cache_text == *" · "* ]] && CACHE_PART+=" ${C_SEP}·${RESET} ${C_TIMER}${cache_text##* · }${RESET}"
fi

# -- assemble --
line=""
add() { [ -z "$1" ] && return; [ -z "$line" ] && line="$1" || line="${line} ${SEP} $1"; }
add "$CWD_PART"
add "$BRANCH_PART"
add "$CACHE_PART"

printf "%b\n" "$line"
