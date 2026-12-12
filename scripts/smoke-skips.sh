#!/usr/bin/env bash
# Smoke test for the player skip row (prev | -1m | -10s | play | +10s | +1m | next).
#
# Before running:
#   - one device/emulator on adb, app installed and signed in
#   - a book open in the FULLSCREEN player, at least ~12 min long, paused
#
# The script taps each skip button, long-presses the 1m buttons, and checks the
# playback position (read from `dumpsys media_session`) moved by the expected
# amount. Order: +10m (hold), +1m, +10s, -10s, -1m, -10m (hold), so it never
# clamps at the start of the book.
#
# Usage: [ANDROID_SERIAL=emulator-5554] scripts/smoke-skips.sh [package]
#        (default package: com.audiobookshelf.app.debug)
# Expected amounts must match plugins/constants.js SkipButtons.
set -euo pipefail

PKG="${1:-com.audiobookshelf.app.debug}"
SMALL=10
LARGE=60
LARGE_HOLD=600
HOLD_MS=1000      # long-press length sent to the device (> LONG_PRESS_MS)
SETTLE_S=2        # wait after an action before reading the position
TOLERANCE_MS=2000

fail() { echo "FAIL: $*" >&2; exit 1; }

# Playback position (ms) and state of $PKG's media session.
session_field() {
  adb shell dumpsys media_session | awk -v pkg="package=$PKG" -v f="$1" '
    $0 ~ pkg "$" { found = 1 }
    found && /state=PlaybackState/ {
      if (match($0, f "=[^,}]*")) { print substr($0, RSTART + length(f) + 1, RLENGTH - length(f) - 1); exit }
    }'
}
position_ms() { session_field position; }
# Playback state name (PLAYING, PAUSED, ...) from "{state=PLAYING(3), ...".
state() {
  adb shell dumpsys media_session | awk -v pkg="package=$PKG" '
    $0 ~ pkg "$" { found = 1 }
    found && /state=PlaybackState/ {
      if (match($0, /[{]state=[A-Z_]+/)) { print substr($0, RSTART + 7, RLENGTH - 7); exit }
    }'
}

# Center "x y" of the WebView node whose text/content-desc is exactly $1.
center_of() {
  local label="$1" node
  node=$(adb exec-out uiautomator dump /dev/tty 2>/dev/null | tr '>' '\n' |
    grep -E "(text|content-desc)=\"$label\"" | head -1) || true
  [[ -n "$node" ]] || fail "button '$label' not on screen (is the fullscreen player open?)"
  echo "$node" | sed -E 's/.*bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]".*/\1 \2 \3 \4/' |
    awk '{ printf "%d %d\n", ($1 + $3) / 2, ($2 + $4) / 2 }'
}

check() {
  local name="$1" label="$2" gesture="$3" expect_s="$4" x y before after delta
  read -r x y < <(center_of "$label")
  before=$(position_ms)
  if [[ "$gesture" == hold ]]; then
    adb shell input swipe "$x" "$y" "$x" "$y" "$HOLD_MS"
  else
    adb shell input tap "$x" "$y"
  fi
  sleep "$SETTLE_S"
  after=$(position_ms)
  delta=$((after - before))
  local want=$((expect_s * 1000)) off
  off=$((delta - want)); off=${off#-}
  if ((off > TOLERANCE_MS)); then
    fail "$name: moved ${delta} ms, expected ${want} ms (before ${before}, after ${after})"
  fi
  printf 'PASS  %-10s %-5s moved %7d ms (expected %7d)\n' "$name" "$gesture" "$delta" "$want"
}

if [[ -z "${ANDROID_SERIAL:-}" ]]; then
  [[ "$(adb devices | grep -c 'device$')" -eq 1 ]] || fail "need exactly one adb device (or set ANDROID_SERIAL)"
fi
[[ -n "$(position_ms)" ]] || fail "no media session for $PKG (open a book first)"
if [[ "$(state)" != PAUSED ]]; then
  echo "pausing playback (state: $(state))"
  adb shell input keyevent KEYCODE_MEDIA_PAUSE
  sleep "$SETTLE_S"
  [[ "$(state)" == PAUSED ]] || fail "could not pause (state: $(state))"
fi

check "+10 min" "Skip forward 1m"  hold "$LARGE_HOLD"
check "+1 min"  "Skip forward 1m"  tap  "$LARGE"
check "+10 s"   "Skip forward 10s" tap  "$SMALL"
check "-10 s"   "Skip back 10s"    tap  "-$SMALL"
check "-1 min"  "Skip back 1m"     tap  "-$LARGE"
check "-10 min" "Skip back 1m"     hold "-$LARGE_HOLD"
echo "ALL PASS"
