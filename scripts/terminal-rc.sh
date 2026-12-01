# Startup file for the 🖥 Terminal app (opened on the game screen from the Apps panel).
# Adds a couple of easy commands on top of a normal Linux shell.
[ -f ~/.bashrc ] && . ~/.bashrc
export PATH="$PATH:/usr/games"
RUNNER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# name -> what gets installed (Ubuntu packages, or our own installer for chrome/minecraft/steam)
declare -A EASY=(
  [minecraft]="@minecraft"  [chrome]="@chrome"  [steam]="@steam"
  [minetest]="minetest"     [supertuxkart]="supertuxkart"   [supertux]="supertux"
  [doom]="chocolate-doom freedoom"  [wesnoth]="wesnoth"     [openttd]="openttd openttd-opengfx"
  [hedgewars]="hedgewars"   [teeworlds]="teeworlds"         [openarena]="openarena"   [0ad]="0ad"
  [vlc]="vlc"               [gimp]="gimp"                   [htop]="htop"
)

apps() {
  echo "Easy installs:  install <name>"
  for k in $(printf '%s\n' "${!EASY[@]}" | sort); do printf '  %-14s %s\n' "$k" "${EASY[$k]//@/(installer) }"; done
  echo "Anything else:  install <ubuntu-package-name>"
}

install() {
  [ $# -eq 0 ] && { apps; return 1; }
  local failed=()
  for name in "$@"; do
    local what="${EASY[$name]:-$name}"
    if [[ "$what" == @* ]]; then
      bash "$RUNNER_DIR/scripts/install-apps.sh" "${what#@}" || failed+=("$name")
    else
      # first try with the current package list; if that fails, refresh it and try once more
      sudo apt-get install -y $what 2>/dev/null || { sudo apt-get update && sudo apt-get install -y $what; } || failed+=("$name")
    fi
  done
  if [ ${#failed[@]} -gt 0 ]; then
    echo "✗ Couldn't install: ${failed[*]}  (check the spelling, or try again: Ubuntu's servers can be busy)"
    return 1
  fi
  echo "✓ Installed. Start it by typing its name, e.g.  minetest &"
}

cat <<'EOF'
 ┌──────────────────────────────────────────────────────────┐
 │  Game Runner terminal: a normal Linux command line       │
 │                                                          │
 │   apps               list easy installs                  │
 │   install minetest   install a game or app               │
 │   minetest &         start it (shows on this screen)     │
 │   Ctrl+C             stop what's running                 │
 └──────────────────────────────────────────────────────────┘
EOF
cd ~
