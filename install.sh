#!/bin/sh
# vm-desktop-sync – Installation für den aktuellen Benutzer (kein root nötig).
#
# Erweiterung für die „Virtuelle Maschinenverwaltung“ (virt-manager).
# Läuft auf jeder Distribution: POSIX-sh, Hintergrunddienst über systemd
# (Benutzerdienst) oder – ohne systemd – über XDG-Autostart.
# shellcheck disable=SC1111  # deutsche Anführungszeichen „…“ sind gewollt
set -eu

SRC=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
BIN="$HOME/.local/bin"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
APPS="$DATA/applications"
ICONS="$DATA/icons/hicolor/scalable/apps"
UNIT_DIR="$CONF/systemd/user"
AUTOSTART="$CONF/autostart"
CONN="${VM_DESKTOP_SYNC_CONNECT:-qemu:///system}"

say()  { printf '%s\n' "$*"; }
warn() { printf '\n  ⚠  %s\n' "$*"; }
fail() { printf '\n  ✗  %s\n\n' "$*" >&2; exit 1; }

say "== vm-desktop-sync installieren =="

if [ "$(id -u)" = 0 ]; then
  fail "Bitte als normaler Benutzer ausführen – nicht mit sudo oder als root."
fi
[ -f "$SRC/vm-desktop-sync" ] || fail "Datei vm-desktop-sync nicht gefunden. install.sh aus dem Projektordner starten."

# --- Distribution erkennen (nur für passende Paket-Hinweise) ---------------
ID=""; ID_LIKE=""
# shellcheck disable=SC1091
[ -r /etc/os-release ] && . /etc/os-release
DISTRO=" ${ID:-} ${ID_LIKE:-} "
case "$DISTRO" in
  *" arch "*|*" manjaro "*)
    PKG_VMM="sudo pacman -S --needed virt-manager libvirt qemu-desktop dnsmasq"
    PKG_QT="sudo pacman -S --needed python-pyqt6 qt6-svg" ;;
  *" debian "*|*" ubuntu "*)
    PKG_VMM="sudo apt install virt-manager libvirt-daemon-system"
    PKG_QT="sudo apt install python3-pyqt6" ;;
  *" fedora "*|*" rhel "*|*" centos "*)
    PKG_VMM="sudo dnf install virt-manager libvirt qemu-kvm"
    PKG_QT="sudo dnf install python3-pyqt6" ;;
  *" suse "*|*" opensuse "*)
    PKG_VMM="sudo zypper install virt-manager libvirt qemu-kvm"
    PKG_QT="sudo zypper install python3-PyQt6" ;;
  *)
    PKG_VMM="Paket „virt-manager“ (mit libvirt und QEMU/KVM) über die Paketverwaltung installieren"
    PKG_QT="Paket „PyQt6“ für Python 3 über die Paketverwaltung installieren" ;;
esac

# --- Voraussetzungen ---------------------------------------------------------
command -v python3 >/dev/null 2>&1 || fail "python3 fehlt."
python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' \
  || fail "Python 3.9 oder neuer wird benötigt (gefunden: $(python3 -V 2>&1))."

command -v virsh >/dev/null 2>&1 || fail "virsh (libvirt) fehlt – vm-desktop-sync ist eine Erweiterung für die Virtuelle Maschinenverwaltung.
     Installieren mit:  $PKG_VMM"

if ! command -v virt-manager >/dev/null 2>&1; then
  if command -v flatpak >/dev/null 2>&1 && flatpak info org.virt_manager.virt-manager >/dev/null 2>&1; then
    say "  Virtuelle Maschinenverwaltung als Flatpak gefunden."
  else
    warn "Die „Virtuelle Maschinenverwaltung“ (virt-manager) ist nicht installiert.
     Ohne sie lassen sich die VMs über die Icons nicht öffnen.
     Installieren mit:  $PKG_VMM"
  fi
fi

if ! virsh -c "$CONN" list --all --name >/dev/null 2>&1; then
  warn "Kein Zugriff auf libvirt ($CONN). Meist hilft:
       sudo systemctl enable --now libvirtd     (oder virtqemud.socket)
       sudo usermod -aG libvirt $(id -un)       danach ab- und wieder anmelden
     Die Erweiterung wird trotzdem installiert und legt los, sobald der Zugriff klappt."
fi

if ! python3 -c 'import PyQt6.QtWidgets' 2>/dev/null && ! python3 -c 'import PySide6.QtWidgets' 2>/dev/null; then
  warn "Für das Einstellungsfenster fehlt PyQt6. Installieren mit:
       $PKG_QT
     Der Hintergrunddienst (Icons kommen und gehen automatisch) läuft auch ohne."
fi

# --- Ältere Fassungen aufräumen ----------------------------------------------
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user stop vm-desktop-sync.service >/dev/null 2>&1 || true
fi
if command -v pkill >/dev/null 2>&1; then
  pkill -u "$(id -u)" -f "vm-desktop-sync watch" >/dev/null 2>&1 || true
fi
rm -f "$BIN/vm-desktop-watch" "$BIN/vm-start"

# --- Dateien installieren ------------------------------------------------------
mkdir -p "$BIN" "$APPS" "$ICONS"
cp "$SRC/vm-desktop-sync" "$BIN/vm-desktop-sync";            chmod 755 "$BIN/vm-desktop-sync"
cp "$SRC/uninstall.sh"    "$BIN/vm-desktop-sync-uninstall";  chmod 755 "$BIN/vm-desktop-sync-uninstall"
cp "$SRC/assets/vm-desktop-sync.svg" "$ICONS/vm-desktop-sync.svg"; chmod 644 "$ICONS/vm-desktop-sync.svg"

cat > "$APPS/vm-desktop-sync.desktop" <<END_APP
[Desktop Entry]
Type=Application
Name=VM-Schreibtisch-Icons
GenericName=Erweiterung für die Virtuelle Maschinenverwaltung
Comment=Festlegen, welche virtuellen Maschinen als Icon auf dem Schreibtisch liegen
Exec="$BIN/vm-desktop-sync" gui
Icon=vm-desktop-sync
Terminal=false
Categories=System;Emulator;Settings;
Keywords=VM;virt-manager;libvirt;QEMU;KVM;Desktop;Schreibtisch;Icon;
END_APP

# --- Hintergrunddienst: systemd, sonst XDG-Autostart ---------------------------
SERVICE=""
if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
  mkdir -p "$UNIT_DIR"
  cat > "$UNIT_DIR/vm-desktop-sync.service" <<'END_UNIT'
[Unit]
Description=vm-desktop-sync – VM-Icons auf dem Schreibtisch aktuell halten
Documentation=https://github.com/Stephan-Lefty/vm-desktop-sync

[Service]
ExecStart=%h/.local/bin/vm-desktop-sync watch
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
END_UNIT
  rm -f "$AUTOSTART/vm-desktop-sync-watch.desktop"
  systemctl --user daemon-reload
  systemctl --user enable vm-desktop-sync.service >/dev/null 2>&1
  systemctl --user restart vm-desktop-sync.service
  SERVICE="systemd-Benutzerdienst"
else
  mkdir -p "$AUTOSTART"
  cat > "$AUTOSTART/vm-desktop-sync-watch.desktop" <<END_AUTO
[Desktop Entry]
Type=Application
Name=vm-desktop-sync (Hintergrunddienst)
Comment=Hält die VM-Icons auf dem Schreibtisch aktuell
Exec="$BIN/vm-desktop-sync" watch
Icon=vm-desktop-sync
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
END_AUTO
  rm -f "$UNIT_DIR/vm-desktop-sync.service"
  nohup "$BIN/vm-desktop-sync" watch >/dev/null 2>&1 &
  SERVICE="XDG-Autostart (startet bei jeder Anmeldung)"
fi

# --- Icons sofort abgleichen, Caches auffrischen -------------------------------
"$BIN/vm-desktop-sync" sync >/dev/null 2>&1 || true
command -v gtk-update-icon-cache  >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$DATA/icons/hicolor" >/dev/null 2>&1 || true
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q "$APPS" >/dev/null 2>&1 || true
for k in kbuildsycoca6 kbuildsycoca5; do
  if command -v "$k" >/dev/null 2>&1; then "$k" >/dev/null 2>&1 || true; break; fi
done

say ""
say "  ✓  Installiert."
say "     Hintergrunddienst:  $SERVICE"
say "     Einstellungen:      im Anwendungsmenü „VM-Schreibtisch-Icons“ oder  vm-desktop-sync"
say "     Entfernen:          vm-desktop-sync-uninstall   (oder  sh uninstall.sh)"
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) say ""; say "     Hinweis: $BIN steht nicht im PATH – Befehle dann mit vollem Pfad aufrufen." ;;
esac
say ""
