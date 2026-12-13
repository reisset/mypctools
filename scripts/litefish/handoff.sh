# shellcheck shell=bash
# LiteFish hand-off, sourced from ~/.bashrc. Terminal windows and interactive
# SSH logins switch to fish; bash stays the login shell, so scripts, `bash -c`
# and anything that reads $SHELL keep getting bash.
#
# Each check keeps bash where fish would be wrong:
#   $- has i, -t 0, -t 1    interactive and on a terminal (not a pipe, not a
#                           tool capturing bash's environment)
#   BASH_EXECUTION_STRING   not `bash -c '...'`
#   LITEFISH_ACTIVE         `bash` typed inside fish stays bash
#   fish -c true            fish is installed and actually starts
# To get bash anyway: `bash --norc`, or `LITEFISH_ACTIVE=1 bash`.
if [[ $- == *i* && -t 0 && -t 1 && -z ${BASH_EXECUTION_STRING:-} && -z ${LITEFISH_ACTIVE:-} ]] \
    && command fish --no-config -c true &>/dev/null; then
    export LITEFISH_ACTIVE=1
    if shopt -q login_shell; then
        exec fish --login
    fi
    exec fish
fi
