#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

XRES_FILE="${XRES_FILE:-$HOME/.Xresources}"
ALACRITTY_COLORS="${ALACRITTY_COLORS:-$HOME/.config/alacritty/colors.toml}"
ROFI_COLORS="${ROFI_COLORS:-$HOME/.config/rofi/colors.rasi}"

[ -f "$XRES_FILE" ] || XRES_FILE="$SCRIPT_DIR/.Xresources"

XRDB_OUT=""
if command -v xrdb >/dev/null 2>&1; then
    if [ -f "$XRES_FILE" ]; then
        xrdb -merge "$XRES_FILE" 2>/dev/null || true
    fi
    XRDB_OUT=$(xrdb -query 2>/dev/null || true)
fi

get_col() {
    local key="$1"
    printf '%s\n' "$XRDB_OUT" | awk -v k="$key:" '$1 == k {val = $2} END {print val}'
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

# Synthweave defaults if xrdb is empty or missing a key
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

mkdir -p "$(dirname "$ALACRITTY_COLORS")" "$(dirname "$ROFI_COLORS")"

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

echo "Wrote $ALACRITTY_COLORS"

cat > "$ROFI_COLORS" <<EOF
* {
    background:  $BG;
    foreground:  $FG;
    cursor:      $CURSOR;

    black:       $BLACK;
    red:         $RED;
    green:       $GREEN;
    yellow:      $YELLOW;
    blue:        $BLUE;
    magenta:     $MAGENTA;
    cyan:        $CYAN;
    white:       $WHITE;

    bblack:      $B_BLACK;
    bred:        $B_RED;
    bgreen:      $B_GREEN;
    byellow:     $B_YELLOW;
    bblue:       $B_BLUE;
    bmagenta:    $B_MAGENTA;
    bcyan:       $B_CYAN;
    bwhite:      $B_WHITE;
}
EOF

echo "Wrote $ROFI_COLORS"
