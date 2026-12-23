#!/bin/sh
# Installs leftoff into ~/.local/bin. With `--remind HH:MM` it also sets a daily alarm;
# add `--gentle` for a pop-up instead of the full-screen alarm. `--meetings` sets an alarm before
# every meeting in your Google Calendar.
set -eu
cd "$(dirname "$0")"
usage() {
  echo "usage: ./install.sh [--remind HH:MM [--gentle | --color purple|blue|pink|green|orange|red]]" >&2
  echo "       ./install.sh --meetings [--before MINUTES]" >&2
  exit 2
}
at=""
how="--scream"
before=""
if [ "${1-}" = --meetings ]; then
  before=5
  if [ $# -eq 3 ] && [ "$2" = --before ]; then before=$3; elif [ $# -ne 1 ]; then usage; fi
  case "$before" in [1-9]|[1-5][0-9]) ;; *) usage ;; esac
elif [ $# -gt 0 ]; then
  [ "$1" = --remind ] && [ $# -ge 2 ] || usage
  at=$2
  case "$at" in
    [01][0-9]:[0-5][0-9]|2[0-3]:[0-5][0-9]) ;;
    *) usage ;;
  esac
  shift 2
  case "$*" in
    "") ;;
    --gentle) how="--notify" ;;
    "--color purple"|"--color blue"|"--color pink"|"--color green"|"--color orange"|"--color red") how="--scream $*" ;;
    *) usage ;;
  esac
fi

if [ ! -x leftoff ]; then
  command -v blood >/dev/null || { echo "Building leftoff needs Blood: https://github.com/anomalyco/blood#get-started" >&2; exit 1; }
  blood build -o leftoff
fi
mkdir -p "$HOME/.local/bin"
install -m 755 leftoff "$HOME/.local/bin/leftoff"
"$HOME/.local/bin/leftoff" --version
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "Add this to your shell profile: export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac
[ -n "$at$before" ] || exit 0

command -v notify-send >/dev/null || echo "Reminders need notify-send (package: libnotify-bin on Ubuntu/Debian, libnotify elsewhere)."
units="$HOME/.config/systemd/user"
mkdir -p "$units"

if [ -n "$before" ]; then
  command -v curl >/dev/null || { echo "Meeting alarms need curl. Install it and run this again." >&2; exit 1; }
  config="$HOME/.config/leftoff"
  mkdir -p "$config" "$HOME/.cache/leftoff"
  chmod 700 "$config" "$HOME/.cache/leftoff"
  keep=n
  if [ -s "$config/calendar" ]; then
    printf 'A calendar is already connected. Keep it? [Y/n] '
    read -r keep || keep=y
    case "$keep" in [nN]*) keep=n ;; *) keep=y ;; esac
  fi
  if [ "$keep" = n ]; then
    echo "In Google Calendar on your computer: Settings, your calendar, Integrate calendar."
    echo "Copy the \"Secret address in iCal format\". It stays on this computer."
    printf 'Paste it here (it stays hidden), then press Enter: '
    trap 'stty echo 2>/dev/null; echo; exit 1' INT TERM
    stty -echo 2>/dev/null || true
    link=""
    read -r link || true
    stty echo 2>/dev/null || true
    trap - INT TERM
    echo
    case "$link" in
      *[!A-Za-z0-9%@._~:/+-]*) link="" ;;
      https://calendar.google.com/calendar/ical/*/private-*.ics) ;;
      *) link="" ;;
    esac
    if [ -z "$link" ]; then
      echo "That isn't a secret iCal address. It starts with https://calendar.google.com/calendar/ical/ and has \"private-\" in it. Nothing was changed." >&2
      exit 1
    fi
    (umask 077; printf 'url = "%s"\n' "$link" > "$config/calendar.new")
    mv "$config/calendar.new" "$config/calendar"
    rm -f "$HOME/.cache/leftoff/calendar.ics"
  fi
  "$HOME/.local/bin/leftoff" --meetings || { echo "The alarm wasn't turned on. Fix the problem above and run this again." >&2; exit 1; }
  cat > "$units/leftoff-meetings.service" <<U
[Unit]
Description=Sound an alarm before meetings

[Service]
Type=oneshot
UMask=0077
SyslogLevel=warning
LogLevelMax=warning
ExecStart=%h/.local/bin/leftoff --check-meetings --before $before
U
  cat > "$units/leftoff-meetings.timer" <<U
[Unit]
Description=Check for meetings every minute

[Timer]
OnCalendar=*-*-* *:*:00
AccuracySec=1s

[Install]
WantedBy=timers.target
U
  systemctl --user daemon-reload
  systemctl --user enable leftoff-meetings.timer
  systemctl --user restart leftoff-meetings.timer
  echo "The alarm goes off $before minutes before each meeting. Try it: leftoff --try-meeting"
  echo "Turn it off with: systemctl --user disable --now leftoff-meetings.timer"
  exit 0
fi

cat > "$units/leftoff.service" <<U
[Unit]
Description=Remind me about unfinished git work

[Service]
Type=oneshot
ExecStart=%h/.local/bin/leftoff $how
U
cat > "$units/leftoff.timer" <<U
[Unit]
Description=Daily leftoff reminder

[Timer]
OnCalendar=*-*-* $at:00

[Install]
WantedBy=timers.target
U
systemctl --user daemon-reload
systemctl --user enable leftoff.timer
systemctl --user restart leftoff.timer
echo "Reminder set for $at every day. Turn it off with: systemctl --user disable --now leftoff.timer"
