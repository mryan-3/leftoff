#!/bin/sh
# Installs leftoff into ~/.local/bin. With `--remind HH:MM` it also sets a daily alarm;
# add `--gentle` for a pop-up instead of the full-screen alarm.
set -eu
cd "$(dirname "$0")"
at=""
how=--scream
case "${1-}" in
  "") ;;
  --remind)
    at=${2-}
    case "$at" in
      [01][0-9]:[0-5][0-9]|2[0-3]:[0-5][0-9]) ;;
      *) echo "usage: ./install.sh [--remind HH:MM [--gentle]]" >&2; exit 2 ;;
    esac
    case "${3-}" in
      "") ;;
      --gentle) how=--notify ;;
      *) echo "usage: ./install.sh [--remind HH:MM [--gentle]]" >&2; exit 2 ;;
    esac ;;
  *) echo "usage: ./install.sh [--remind HH:MM [--gentle]]" >&2; exit 2 ;;
esac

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
[ -n "$at" ] || exit 0

command -v notify-send >/dev/null || echo "Reminders need notify-send (package: libnotify-bin on Ubuntu/Debian, libnotify elsewhere)."
units="$HOME/.config/systemd/user"
mkdir -p "$units"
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
