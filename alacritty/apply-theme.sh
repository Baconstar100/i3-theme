#!/usr/bin/env bash
set -euo pipefail

XRES_FILE="${XRES_FILE:-$HOME/theme/i3-theme/.Xresources}"
ALACRITTY_COLORS="${ALACRITTY_COLORS:-$HOME/.config/alacritty/colors.toml}"
PICOM_CONF="${PICOM_CONF:-$HOME/.config/picom/picom.conf}"

# Load ~/.Xresources into X11 if present
if [ -f "$XRES_FILE" ]; then
    xrdb -merge "$XRES_FILE"
fi

get_col() {
    local key="$1"
    xrdb -query | awk -v k="$key:" '$1 == k {val = $2} END {print val}'
}

BG=$(get_col "*background")
FG=$(get_col "*foreground")
CURSOR=$(get_col "*cursorColor")

BLACK=$(get_col "*black")
RED=$(get_col "*red")
GREEN=$(get_col "*green")
YELLOW=$(get_col "*yellow")
BLUE=$(get_col "*blue")
MAGENTA=$(get_col "*magenta")
CYAN=$(get_col "*cyan")
WHITE=$(get_col "*white")

B_BLACK=$(get_col "*b-black")
B_RED=$(get_col "*b-red")
B_GREEN=$(get_col "*b-green")
B_YELLOW=$(get_col "*b-yellow")
B_BLUE=$(get_col "*b-blue")
B_MAGENTA=$(get_col "*b-magenta")
B_CYAN=$(get_col "*b-cyan")
B_WHITE=$(get_col "*b-white")

# Fallbacks matching your Synthweave palette
BG="${BG:-#140c2e}"
FG="${FG:-#e0aaff}"
CURSOR="${CURSOR:-#00ffff}"
BLACK="${BLACK:-#140c2e}"
RED="${RED:-#ff0055}"
GREEN="${GREEN:-#72f1b8}"
YELLOW="${YELLOW:-#ffee00}"
BLUE="${BLUE:-#00ffff}"
MAGENTA="${MAGENTA:-#ff1ead}"
CYAN="${CYAN:-#03edf9}"
WHITE="${WHITE:-#e0aaff}"
B_BLACK="${B_BLACK:-#2a2f45}"
B_RED="${B_RED:-#ff2a85}"
B_GREEN="${B_GREEN:-#72f1b8}"
B_YELLOW="${B_YELLOW:-#fede5d}"
B_BLUE="${B_BLUE:-#00ffff}"
B_MAGENTA="${B_MAGENTA:-#ff1ead}"
B_CYAN="${B_CYAN:-#03edf9}"
B_WHITE="${B_WHITE:-#ffffff}"

mkdir -p "$(dirname "$ALACRITTY_COLORS")"

# 1. Generate Alacritty color file
cat > "$ALACRITTY_COLORS" <<EOF
[colors.primary]
background = "$BG"
foreground = "$FG"

[colors.cursor]
cursor = "$CURSOR"
text = "$BG"

[colors.normal]
black   = "$BLACK"
red     = "$RED"
green   = "$GREEN"
yellow  = "$YELLOW"
blue    = "$BLUE"
magenta = "$MAGENTA"
cyan    = "$CYAN"
white   = "$WHITE"

[colors.bright]
black   = "$B_BLACK"
red     = "$B_RED"
green   = "$B_GREEN"
yellow  = "$B_YELLOW"
blue    = "$B_BLUE"
magenta = "$B_MAGENTA"
cyan    = "$B_CYAN"
white   = "$B_WHITE"
EOF

# 2. Update Picom shadow-color if configured
if [ -f "$PICOM_CONF" ]; then
    if grep -q '^shadow-color =' "$PICOM_CONF"; then
        sed -i -E "s|^shadow-color = .*|shadow-color = \"$BLUE\";|" "$PICOM_CONF"
    fi
fi

# 3. Reload i3, Picom, and Polybar
i3-msg reload >/dev/null 2>&1 || true

if pgrep -x picom >/dev/null 2>&1 && [ -f "$PICOM_CONF" ]; then
    pkill -x picom
    picom --config "$PICOM_CONF" -b
fi

if [ -x "$HOME/.config/polybar/launch.sh" ]; then
    "$HOME/.config/polybar/launch.sh" >/dev/null 2>&1 &
fi
