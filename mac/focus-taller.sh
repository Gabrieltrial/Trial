#!/bin/bash
# El fa servir Taller musical.app. Si el Taller musical ja és obert en una pestanya del navegador, hi va
# i NO n'obre una altra; si no hi ha cap pàgina oberta, n'obre una de nova.
URL="http://127.0.0.1:8765/"
PREFIX="http://127.0.0.1:8765"
DIR="$(cd "$(dirname "$0")" && pwd)"
LOG="$DIR/focus-taller.log"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; tail -n 200 "$LOG" > "$LOG.tmp" 2>/dev/null && mv "$LOG.tmp" "$LOG"; }

# El servidor sap quantes pàgines hi ha obertes (cada pàgina li fa un senyal) i en quin navegador.
info="$(curl -fs --max-time 2 "${URL}api/pages" 2>/dev/null)"
OPEN="$(printf '%s' "$info" | sed -n 's/.*"open": *\([0-9][0-9]*\).*/\1/p')"
BROWSER="$(printf '%s' "$info" | sed -n 's/.*"browser": *"\([^"]*\)".*/\1/p')"
log "servidor: pàgines obertes='${OPEN:-?}' navegador='${BROWSER:-?}'"

# Navegadors tipus Chrome: cerca la pestanya per l'adreça.
try_chromium() {
  pgrep -x "$1" >/dev/null 2>&1 || return 1
  local r
  r="$(osascript 2>>"$LOG" <<APPLESCRIPT
tell application "$1"
  repeat with w in windows
    set i to 0
    repeat with t in tabs of w
      set i to i + 1
      try
        if (URL of t) starts with "$PREFIX" then
          set active tab index of w to i
          set index of w to 1
          activate
          return "ok"
        end if
      end try
    end repeat
  end repeat
  return "no"
end tell
APPLESCRIPT
)"
  log "$1: $r"
  [ "$r" = "ok" ]
}

try_safari() {
  pgrep -x "Safari" >/dev/null 2>&1 || return 1
  local r
  r="$(osascript 2>>"$LOG" <<APPLESCRIPT
tell application "Safari"
  repeat with w in windows
    repeat with t in tabs of w
      try
        if (URL of t) starts with "$PREFIX" then
          set current tab of w to t
          set index of w to 1
          activate
          return "ok"
        end if
      end try
    end repeat
  end repeat
  return "no"
end tell
APPLESCRIPT
)"
  log "Safari: $r"
  [ "$r" = "ok" ]
}

CHROMIUMS=("Google Chrome" "Brave Browser" "Microsoft Edge" "Arc" "Chromium" "Vivaldi" "Opera")

try_safari && exit 0
for b in "${CHROMIUMS[@]}"; do
  try_chromium "$b" && exit 0
done

# No s'ha pogut anar a la pestanya (per exemple, Firefox no es pot consultar, o el Mac no ha donat permís
# per controlar el navegador). Si el servidor diu que hi ha una pàgina oberta, només es porta el navegador
# al davant: no s'obre cap pestanya nova.
if [ -n "$OPEN" ] && [ "$OPEN" -gt 0 ]; then
  app=""
  case "$BROWSER" in
    Safari) app="Safari" ;;
    Firefox) app="Firefox" ;;
    Edge) app="Microsoft Edge" ;;
    Opera) app="Opera" ;;
  esac
  if [ -z "$app" ]; then
    for b in "${CHROMIUMS[@]}"; do pgrep -x "$b" >/dev/null 2>&1 && { app="$b"; break; }; done
  fi
  if [ -n "$app" ] && open -a "$app" 2>>"$LOG"; then
    log "pàgina oberta: porto '$app' al davant (sense pestanya nova)"
    exit 0
  fi
  log "pàgina oberta, però no trobo el navegador: no n'obro cap de nova"
  exit 0
fi

log "cap pàgina oberta: n'obro una de nova"
open "$URL"
exit 0
