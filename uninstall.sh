#!/bin/sh
# vm-desktop-sync – vollständig entfernen.
#
#   sh uninstall.sh              alles entfernen
#   sh uninstall.sh --behalten   Einstellungen und Logos behalten (für eine Neuinstallation)
#
# Entfernt werden nur Dateien, die vm-desktop-sync selbst angelegt hat.
# Die VMs und die Virtuelle Maschinenverwaltung bleiben unberührt.
set -u

BIN="$HOME/.local/bin"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
KEEP=0
[ "${1:-}" = "--behalten" ] && KEEP=1

echo "== vm-desktop-sync entfernen =="

# --- Hintergrunddienst beenden ----------------------------------------------
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user disable --now vm-desktop-sync.service >/dev/null 2>&1 || true
fi
rm -f "$CONF/systemd/user/vm-desktop-sync.service"
command -v systemctl >/dev/null 2>&1 && systemctl --user daemon-reload >/dev/null 2>&1 || true
rm -f "$CONF/autostart/vm-desktop-sync-watch.desktop"
if command -v pkill >/dev/null 2>&1; then
  pkill -u "$(id -u)" -f "vm-desktop-sync watch" >/dev/null 2>&1 || true
fi

# --- Schreibtisch-Icons (nur die mit der Markierung des Tools) ---------------
DESK=""
command -v xdg-user-dir >/dev/null 2>&1 && DESK=$(xdg-user-dir DESKTOP 2>/dev/null || true)
if [ -z "$DESK" ] || [ ! -d "$DESK" ]; then
  if [ -r "$CONF/user-dirs.dirs" ]; then
    DESK=$(sed -n 's/^[[:space:]]*XDG_DESKTOP_DIR[[:space:]]*=[[:space:]]*"\(.*\)"/\1/p' "$CONF/user-dirs.dirs" | head -n 1)
    DESK=$(printf '%s' "$DESK" | sed "s|\$HOME|$HOME|")
  fi
fi
[ -n "$DESK" ] && [ -d "$DESK" ] || DESK="$HOME/Desktop"

n=0
for f in "$DESK"/vm-*.desktop; do
  [ -f "$f" ] || continue
  if grep -qx 'X-VM-Desktop-Sync=true' "$f"; then
    rm -f "$f"; n=$((n + 1))
  fi
done

# --- Programm, Menüeintrag, Icon --------------------------------------------
rm -f "$BIN/vm-desktop-sync" "$BIN/vm-start" "$BIN/vm-desktop-watch"
rm -f "$DATA/applications/vm-desktop-sync.desktop"
rm -f "$DATA/icons/hicolor/scalable/apps/vm-desktop-sync.svg"
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$DATA/icons/hicolor" >/dev/null 2>&1 || true
for k in kbuildsycoca6 kbuildsycoca5; do
  if command -v "$k" >/dev/null 2>&1; then "$k" >/dev/null 2>&1 || true; break; fi
done

if [ "$KEEP" = 0 ]; then
  rm -rf "$CONF/vm-desktop-sync" "$DATA/vm-desktop-sync"
  extra="Einstellungen und heruntergeladene Logos gelöscht."
else
  extra="Einstellungen und Logos behalten."
fi

# zuletzt sich selbst (installierte Kopie)
rm -f "$BIN/vm-desktop-sync-uninstall"

echo ""
echo "  ✓  vm-desktop-sync wurde entfernt ($n Schreibtisch-Icon(s), $extra)"
echo "     Deine VMs und die Virtuelle Maschinenverwaltung bleiben unverändert."
echo ""
