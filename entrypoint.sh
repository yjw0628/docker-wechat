#!/usr/bin/env bash
set -euo pipefail

APP_USER="${APP_USER:-wx}"
APP_HOME="${HOME:-/config}"

if [ "$(id -u)" = "0" ]; then
    if [ -n "${TZ:-}" ] && [ -e "/usr/share/zoneinfo/${TZ}" ]; then
        ln -snf "/usr/share/zoneinfo/${TZ}" /etc/localtime
        echo "${TZ}" > /etc/timezone
    fi

    if [ -n "${PGID:-}" ] && [ "$(id -g "${APP_USER}")" != "${PGID}" ]; then
        groupmod -o -g "${PGID}" "${APP_USER}"
    fi

    if [ -n "${PUID:-}" ] && [ "$(id -u "${APP_USER}")" != "${PUID}" ]; then
        usermod -o -u "${PUID}" "${APP_USER}"
    fi

    APP_HOME="$(getent passwd "${APP_USER}" | cut -d: -f6)"
    export HOME="${APP_HOME}"
    chown -R "${APP_USER}:${APP_USER}" "${APP_HOME}"
    exec gosu "${APP_USER}" /usr/local/bin/entrypoint.sh "$@"
fi

mkdir -p "${HOME}/.vnc" "${HOME}/.config/openbox" "${HOME}/.config/wechat-container"
touch "${HOME}/.Xauthority"
chmod 0600 "${HOME}/.Xauthority"

if [ ! -f "${HOME}/.kasmpasswd" ]; then
    printf '%s\n%s\n' "${VNC_PW:-passwd}" "${VNC_PW:-passwd}" | vncpasswd -u "${VNC_USER:-user}" -w
fi

cp /usr/local/share/wechat-container/kasmvnc.yaml "${HOME}/.vnc/kasmvnc.yaml"
cp /usr/local/share/wechat-container/openbox-autostart "${HOME}/.config/openbox/autostart"
cp /usr/local/share/wechat-container/openbox-menu.xml "${HOME}/.config/openbox/menu.xml"

cp /usr/local/bin/xstartup.sh "${HOME}/.vnc/xstartup"
chmod 0755 "${HOME}/.vnc/xstartup"
touch "${HOME}/.vnc/.de-was-selected"

chmod 0600 "${HOME}/.vnc/kasmvnc.yaml" "${HOME}/.kasmpasswd" 2>/dev/null || true

VNC_DISPLAY="${DISPLAY:-:1}"
DISPLAY_NUM="${VNC_DISPLAY#:}"

vncserver -kill "${VNC_DISPLAY}" >/dev/null 2>&1 || true
rm -f "/tmp/.X${DISPLAY_NUM}-lock" "/tmp/.X11-unix/X${DISPLAY_NUM}"

exec vncserver "${DISPLAY:-:1}" \
    -fg \
    -autokill \
    -geometry "1440x900" \
    -depth "24"
