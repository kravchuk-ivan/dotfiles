#!/bin/bash
# Get a frozen Google Chrome back without restarting the Mac.
#
#   chrome-kill.sh         Offload tabs: kill every tab (renderer) process.
#                          Chrome stays open with all its windows and tabs;
#                          each tab shows "Aw, Snap!" and reloads on Cmd+R or
#                          a click. Extensions are left running.
#   chrome-kill.sh --all   Force-quit Chrome entirely. Reopen it and the tabs
#                          come back (Settings > On startup > "Continue where
#                          you left off", or click "Restore" on the prompt).
#
# Both use SIGKILL: a normal quit asks the frozen browser to cooperate and
# waits; SIGKILL is carried out by the kernel, so it works however busy Chrome
# is. Tabs survive because Chrome writes its session to disk as it goes.
#
# Bound in Karabiner: ctrl + opt + cmd + k (offload), plus shift (all). Four
# or five keys on purpose: both lose unsaved text in open tabs.
set -u

# Karabiner runs shell_command with a bare environment.
export PATH="/usr/bin:/bin:/usr/sbin:/sbin"

# "/Google Chrome.app/" matches the browser and its helpers but not
# "Google Chrome Canary.app".
APP='/Google Chrome\.app/'

case "${1:-}" in
    --all)
        pids=$(ps -axo pid=,command= | awk -v app="$APP" '$0 ~ app {print $1}')
        ;;
    "")
        pids=$(ps -axo pid=,command= | awk -v app="$APP" \
            '$0 ~ app && /--type=renderer/ && !/--extension-process/ {print $1}')
        ;;
    *)
        echo "usage: $(basename "$0") [--all]" >&2
        exit 2
        ;;
esac

[ -n "$pids" ] && kill -9 $pids 2>/dev/null
exit 0
