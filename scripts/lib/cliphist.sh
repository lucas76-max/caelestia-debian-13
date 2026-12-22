#!/usr/bin/env bash
# The clipboard-history runner and its systemd unit. Kept in its own library so the
# installer and the update path write the same files from one place.

write_cliphist_service() {
    mkdir -p "$HOME/.local/bin" "$HOME/.config/systemd/user"

    cat > "$HOME/.local/bin/caelestia-cliphist" << 'RUNNER'
#!/bin/bash
set -uo pipefail

# Skip every image and Krita's private formats. wl-clip-persist reads every offered
# MIME type before re-offering the selection; a screenshot advertises many image
# formats at once, which blocks the source application and can spin the helper
# (upstream issue #27). The two wl-paste watchers still store images in cliphist.
skip_mime_types='image/|application/x-krita-'

for helper in wl-paste cliphist; do
    command -v "$helper" >/dev/null 2>&1 || { echo "missing: $helper" >&2; exit 1; }
done

wl-paste --type text --watch cliphist store &
text_pid=$!
wl-paste --type image --watch cliphist store &
image_pid=$!

persist_pid=""
if command -v wl-clip-persist >/dev/null 2>&1; then
    wl-clip-persist --clipboard regular \
        --all-mime-type-regex "(?i)^(?!(?:${skip_mime_types})).+" &
    persist_pid=$!
else
    echo "warning: missing: wl-clip-persist (continuing without clipboard persistence)" >&2
fi

trap 'kill "$text_pid" "$image_pid" ${persist_pid:+"$persist_pid"} 2>/dev/null || true; exit 0' INT TERM

exited_pid=""
while true; do
    wait -n -p exited_pid "$text_pid" "$image_pid" ${persist_pid:+"$persist_pid"}
    status=$?
    if [[ -n "$persist_pid" && "$exited_pid" == "$persist_pid" ]]; then
        if (( status != 0 )); then
            echo "warning: wl-clip-persist exited with status $status; continuing without clipboard persistence" >&2
        fi
        persist_pid=""
        continue
    fi
    break
done

kill "$text_pid" "$image_pid" ${persist_pid:+"$persist_pid"} 2>/dev/null || true
exit "$status"
RUNNER
    chmod +x "$HOME/.local/bin/caelestia-cliphist"

    cat > "$HOME/.config/systemd/user/cliphist.service" << 'UNIT'
[Unit]
Description=Clipboard history service
After=graphical-session.target

[Service]
Type=simple
ExecStart=%h/.local/bin/caelestia-cliphist
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
UNIT
}
