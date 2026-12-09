#!/bin/sh
set -eu

width=1440
height=900

case ${1-} in
    --desktop)
        openbox --sm-disable &
        x11vnc -display "$DISPLAY" -localhost -rfbport 5900 -forever -shared -rfbauth "$2" &
        websockify --web=/usr/share/novnc 6080 127.0.0.1:5900 &
        socat TCP4-LISTEN:9222,bind=0.0.0.0,reuseaddr,fork TCP4:127.0.0.1:9223 &
        set --
        if [ -n "${CHROME_USER_AGENT:-}" ]; then
            set -- "--user-agent=$CHROME_USER_AGENT"
        fi
        exec /usr/bin/google-chrome-stable --no-first-run --no-default-browser-check \
            --hide-crash-restore-bubble \
            --disable-sync --disable-extensions --disable-background-mode \
            --window-size="$width,$height" --user-data-dir=/home/chrome/profile \
            --remote-debugging-address=127.0.0.1 --remote-debugging-port=9223 "$@" -- "${START_URL:-about:blank}"
        ;;
esac

: "${VNC_PASSWORD:?Set VNC_PASSWORD at container startup}"
# Reject values the VNC password format would truncate or treat as multiple lines.
LC_ALL=C
export LC_ALL
case $VNC_PASSWORD in
    *[![:print:]]*|?????????*) echo 'VNC_PASSWORD must be 1-8 printable ASCII bytes' >&2; exit 1 ;;
esac
# The desktop file chooser needs UTF-8 for non-ASCII filenames.
export LC_ALL=C.UTF-8
umask 077
password=$VNC_PASSWORD
unset VNC_PASSWORD
credential=$(mktemp)
trap 'rm -f "$credential"' EXIT
printf '%s\n' "$password" | tigervncpasswd -f > "$credential"
unset password
xvfb-run -a -s "-screen 0 ${width}x${height}x24 -nolisten tcp" "$0" --desktop "$credential"
