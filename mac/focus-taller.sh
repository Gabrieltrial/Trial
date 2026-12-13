#!/bin/bash
# El fa servir Taller musical.app: si el Taller musical ja és obert en una pestanya del navegador,
# hi va (la mostra i la posa al davant); si no, n'obre una de nova.
URL="http://127.0.0.1:8765/"
PREFIX="http://127.0.0.1:8765"

# Navegadors tipus Chrome: cerca la pestanya per l'adreça.
try_chromium() {
  pgrep -x "$1" >/dev/null 2>&1 || return 1
  local r
  r="$(osascript 2>/dev/null <<APPLESCRIPT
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
  [ "$r" = "ok" ]
}

try_safari() {
  pgrep -x "Safari" >/dev/null 2>&1 || return 1
  local r
  r="$(osascript 2>/dev/null <<APPLESCRIPT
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
  [ "$r" = "ok" ]
}

try_safari && exit 0
for b in "Google Chrome" "Brave Browser" "Microsoft Edge" "Chromium" "Vivaldi" "Opera"; do
  try_chromium "$b" && exit 0
done

# No hi ha cap pestanya oberta (o el navegador no es pot consultar, com Firefox): n'obre una.
open "$URL"
exit 0
