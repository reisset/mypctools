#!/usr/bin/env bash
# Claude Code statusline: model, context use, session time, effort, git, directory

command -v jq &>/dev/null || { printf "statusline requires jq"; exit 0; }

# One jq call. \x1f separates the fields because, unlike a tab, read keeps
# the empty ones.
input=$(cat)
IFS=$'\x1f' read -r model current_dir session_id used_pct effort < <(
    jq -r '[.model.display_name // "Claude", .workspace.current_dir // "~",
            .session_id // "", .context_window.used_percentage // "",
            .effort.level // ""] | map(tostring) | join("\u001f")' <<<"$input")

dir="${current_dir/#$HOME/\~}"

# Session duration, from a start time stamped on the first call
duration="0m"
if [[ -n "$session_id" ]]; then
    start_file="/tmp/claude_session_${session_id}_start"
    now=$(date +%s)
    [[ -f "$start_file" ]] || echo "$now" > "$start_file"
    minutes=$(( (now - $(<"$start_file")) / 60 ))
    if (( minutes >= 60 )); then
        duration="$((minutes / 60))h$((minutes % 60))m"
    else
        duration="${minutes}m"
    fi
fi

# Git: branch, changed tracked files, ahead/behind, all from one call
export GIT_OPTIONAL_LOCKS=0
git_branch="" changes=0 ahead=0 behind=0
if status=$(git -C "$current_dir" status --porcelain=v2 --branch --untracked-files=no 2>/dev/null); then
    while IFS= read -r line; do
        case "$line" in
            "# branch.head "*) git_branch="${line#"# branch.head "}" ;;
            "# branch.ab "*)   read -r _ _ ahead behind <<<"$line"; ahead="${ahead#+}"; behind="${behind#-}" ;;
            "#"*) ;;
            ?*) changes=$((changes + 1)) ;;
        esac
    done <<<"$status"
    [[ "$git_branch" == "(detached)" ]] && git_branch="detached"
fi

# Truecolor, matching the Starship palette
GRAY='\033[38;2;120;124;153m'
CYAN='\033[38;2;22;244;208m'
LCYAN='\033[38;2;159;255;245m'
ORANGE='\033[38;2;241;127;41m'
YELLOW='\033[38;2;237;246;125m'
RED='\033[38;2;206;66;87m'
GREEN='\033[38;2;42;195;125m'
PURPLE='\033[38;2;187;154;247m'
RESET='\033[0m'
SEP=" ${GRAY}│${RESET} "

# Context: green below 50%, yellow below 70%, red from 70%
if [[ -n "$used_pct" ]]; then
    used_int="${used_pct%%.*}"
    if (( used_int >= 70 )); then CTX_COLOR="$RED"
    elif (( used_int >= 50 )); then CTX_COLOR="$YELLOW"
    else CTX_COLOR="$GREEN"
    fi
    ctx_display="${used_int}%"
else
    CTX_COLOR="$GRAY"
    ctx_display="--"
fi

output="${GRAY}╭╴${RESET} ${PURPLE}◆ ${model}${RESET}${SEP}${CTX_COLOR}CTX ${ctx_display}${RESET}${SEP}${CYAN}⏱ ${duration}${RESET}"

[[ -n "$effort" ]] && output+="${SEP}${YELLOW}⚡ ${effort}${RESET}"

if [[ -n "$git_branch" ]]; then
    output+="${SEP}${ORANGE}⎇ ${git_branch}"
    if (( changes > 0 )); then
        output+=" ${RED}✗${changes}"
    else
        output+=" ${GREEN}✓"
    fi
    output+="${RESET}"
    if (( ahead > 0 || behind > 0 )); then
        output+="${GRAY}("
        (( ahead > 0 )) && output+="${GREEN}↑${ahead}${RESET}"
        (( ahead > 0 && behind > 0 )) && output+="${GRAY}/"
        (( behind > 0 )) && output+="${RED}↓${behind}${RESET}"
        output+="${GRAY})${RESET}"
    fi
fi

output+="${SEP}${LCYAN}📁 ${dir}${RESET}"

printf "%b" "$output"
