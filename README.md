<p align="center">
  <img src="assets/vm-desktop-sync.svg" width="128" height="128" alt="vm-desktop-sync">
</p>

<h1 align="center">vm-desktop-sync</h1>

<p align="center">
  <b>Schreibtisch-Icons für deine virtuellen Maschinen –<br>
  eine Erweiterung für die „Virtuelle Maschinenverwaltung“ (virt-manager)</b>
</p>

---

> ### ⚠ Benötigt: Virtuelle Maschinenverwaltung (virt-manager)
>
> vm-desktop-sync ist **kein eigenständiges VM-Programm**, sondern eine Erweiterung für
> **virt-manager** – auf Deutsch **„Virtuelle Maschinenverwaltung“** –
> mit **libvirt** und **QEMU/KVM** darunter.
>
> 👉 virt-manager: [Webseite](https://virt-manager.org) · [Quellcode auf GitHub](https://github.com/virt-manager/virt-manager)
>
> - ✅ VMs, die du mit der Virtuellen Maschinenverwaltung angelegt hast (libvirt/QEMU/KVM)
> - ✅ virt-manager als Systempaket oder als Flatpak (`org.virt_manager.virt-manager`)
> - ❌ **Nicht** für VirtualBox, VMware, Hyper-V oder Parallels
>
> vm-desktop-sync ist ein unabhängiges Projekt und gehört nicht zum virt-manager-Projekt.

## So sieht es aus

<p align="center">
  <img src="assets/Icons-on-desktop.png" alt="VM-Icons auf dem Schreibtisch – jede VM mit dem Logo ihrer Distribution" width="800">
</p>

## Was es macht

- **Ein Icon pro VM auf dem Schreibtisch.** Doppelklick startet die VM (falls sie aus ist) und öffnet ihr Fenster in der Virtuellen Maschinenverwaltung.
- **Automatisch:** Legst du eine VM an, erscheint ihr Icon. Löschst du sie, verschwindet es wieder. Benennst du sie um, zieht das Icon mit.
- **Einstellungsfenster:** Per Haken festlegen, welche VMs auf dem Schreibtisch liegen, und für jede ein eigenes Icon wählen.
- **Logo-Suche:** Erkennt die Distribution einer VM (am VM-Namen oder an der Betriebssystem-Angabe, die virt-manager beim Anlegen speichert) und schlägt passende Logos vor – aus dem lokalen Icon-Theme, von [Simple Icons](https://simpleicons.org) (CC0), von der Webseite der Distribution und von Wikimedia Commons.
- **Eigenes Standard-Icon** im Stil „weißes Symbol auf blauem Verlauf“ für alle VMs ohne eigenes Logo.

## Voraussetzungen

| Was | Wofür | Pflicht? |
|---|---|---|
| **[virt-manager](https://github.com/virt-manager/virt-manager)** mit **libvirt** und **QEMU/KVM** | die VMs selbst; `virsh` muss vorhanden sein | **ja** |
| **Python 3.9** oder neuer | das Programm | **ja** |
| **PyQt6** (oder PySide6) | das Einstellungsfenster | empfohlen |
| Qt SVG | Vorschau von SVG-Logos in der Logo-Suche | optional |

So installierst du die Voraussetzungen:

| Distribution | Virtuelle Maschinenverwaltung | Einstellungsfenster |
|---|---|---|
| Arch Linux, Manjaro, EndeavourOS | `sudo pacman -S --needed virt-manager libvirt qemu-desktop dnsmasq` | `sudo pacman -S --needed python-pyqt6 qt6-svg` |
| Debian, Ubuntu, Linux Mint, GuideOS | `sudo apt install virt-manager libvirt-daemon-system` | `sudo apt install python3-pyqt6` |
| Fedora, RHEL, AlmaLinux, Rocky | `sudo dnf install virt-manager libvirt qemu-kvm` | `sudo dnf install python3-pyqt6` |
| openSUSE | `sudo zypper install virt-manager libvirt qemu-kvm` | `sudo zypper install python3-PyQt6` |
| andere | Paket `virt-manager` über die Paketverwaltung | Paket PyQt6 für Python 3 |

Damit dein Benutzer ohne Passwortabfrage auf die VMs zugreifen darf, muss er meist in der Gruppe `libvirt` sein:

```bash
sudo usermod -aG libvirt "$USER"     # danach ab- und wieder anmelden
```

## Installation

```bash
git clone https://github.com/Stephan-Lefty/vm-desktop-sync.git
cd vm-desktop-sync
sh install.sh
```

Ohne git: auf GitHub **Code → Download ZIP**, entpacken und im Ordner `sh install.sh` ausführen.

- Installiert wird **nur im eigenen Benutzerkonto** – kein `sudo`, keine Systemdateien.
- Das Installationsskript prüft alle Voraussetzungen und nennt bei Bedarf den passenden Paketbefehl für deine Distribution.
- Der Hintergrunddienst läuft als **systemd-Benutzerdienst**. Auf Systemen ohne systemd (z. B. Void, Alpine, Gentoo mit OpenRC, Devuan) startet er stattdessen über **XDG-Autostart** bei jeder Anmeldung.
- Ein Update ist einfach eine erneute Installation: `git pull && sh install.sh`.

Was wohin kommt:

| Was | Wo |
|---|---|
| Programm | `~/.local/bin/vm-desktop-sync` |
| Deinstallation | `~/.local/bin/vm-desktop-sync-uninstall` |
| Eintrag im Anwendungsmenü | `~/.local/share/applications/vm-desktop-sync.desktop` |
| Programm-Icon | `~/.local/share/icons/hicolor/scalable/apps/vm-desktop-sync.svg` |
| Hintergrunddienst (systemd) | `~/.config/systemd/user/vm-desktop-sync.service` |
| Hintergrunddienst (ohne systemd) | `~/.config/autostart/vm-desktop-sync-watch.desktop` |
| Einstellungen | `~/.config/vm-desktop-sync/config.json` |
| Heruntergeladene Logos | `~/.local/share/vm-desktop-sync/icons/` |

## Deinstallation

```bash
vm-desktop-sync-uninstall
```

oder im Projektordner `sh uninstall.sh`. Entfernt werden alle oben genannten Dateien und die Schreibtisch-Icons, die vm-desktop-sync angelegt hat. **Deine VMs und die Virtuelle Maschinenverwaltung bleiben unverändert.**

Mit `--behalten` bleiben Einstellungen und Logos erhalten, etwa für eine spätere Neuinstallation.

## Bedienung

Im Anwendungsmenü **VM-Schreibtisch-Icons** öffnen (oder `vm-desktop-sync` im Terminal).

- **Haken** neben einer VM: Ihr Icon liegt auf dem Schreibtisch.
- **Klick auf das Symbol** links neben der VM:
  - **Logo der Distribution suchen …** – Vorschläge aus dem Netz; Suchbegriff und Webseite lassen sich ändern, ein Doppelklick übernimmt das Logo.
  - **Symbol aus dem Icon-Theme …** oder **Bilddatei …** – Icon selbst wählen.
  - **Standard-Icon verwenden** – zurück zum Standard.
- **Standard-Icon:** gilt für alle VMs ohne eigenes Icon.
- **Neue VMs automatisch auf den Schreibtisch legen:** ob neu angelegte VMs sofort ein Icon bekommen.

Änderungen gelten sofort.

## Befehle

```
vm-desktop-sync              Einstellungsfenster öffnen
vm-desktop-sync sync         Icons einmal abgleichen
vm-desktop-sync watch        dauerhaft auf neue/gelöschte VMs reagieren (läuft als Dienst)
vm-desktop-sync start VM     VM starten und ihr Fenster öffnen
vm-desktop-sync suggest VM   Distribution erkennen und Logo-Vorschläge im Terminal zeigen
vm-desktop-sync --version    Version anzeigen
```

Standardmäßig wird die System-Verbindung `qemu:///system` verwendet – das, was die Virtuelle Maschinenverwaltung unter „QEMU/KVM“ anzeigt. Für VMs in der Benutzer-Session:

```bash
VM_DESKTOP_SYNC_CONNECT=qemu:///session vm-desktop-sync
```

## Desktop-Umgebungen

Die Icons sind normale `.desktop`-Dateien im Schreibtisch-Ordner (nach XDG, also z. B. `~/Schreibtisch` oder `~/Desktop`). Sie erscheinen überall, wo Dateien auf dem Schreibtisch angezeigt werden: **KDE Plasma, Xfce, Cinnamon, MATE, LXQt, Budgie** und **GNOME mit einer Desktop-Icons-Erweiterung** (z. B. „Desktop Icons NG“).

- **KDE Plasma:** Beim ersten Doppelklick fragt Plasma eventuell, ob du der Datei vertraust – einmal bestätigen.
- **GNOME:** Ohne Desktop-Icons-Erweiterung zeigt GNOME gar keine Schreibtisch-Icons an.

## Datenschutz

Ins Netz geht vm-desktop-sync **nur**, wenn du „Logo der Distribution suchen …“ wählst oder `suggest` aufrufst. Dann werden `cdn.simpleicons.org`, die angegebene Webseite der Distribution und `commons.wikimedia.org` abgefragt – mit dem Suchbegriff, sonst nichts.

## Wie es funktioniert

Der Hintergrunddienst lauscht mit `virsh event` auf libvirt. Meldet libvirt, dass eine VM angelegt (`Defined`) oder gelöscht (`Undefined`) wurde, werden die Icons abgeglichen. Bricht die Verbindung ab, etwa weil libvirtd neu startet, baut der Dienst sie nach kurzer Pause neu auf.

Die Icons heißen `vm-<Name>.desktop` und tragen die Markierung `X-VM-Desktop-Sync=true`. **Nur solche Dateien werden verändert oder gelöscht** – alles andere auf dem Schreibtisch bleibt unangetastet. Ist libvirt nicht erreichbar, wird nichts gelöscht.

## Fehlersuche

```bash
systemctl --user status vm-desktop-sync          # läuft der Dienst?
journalctl --user -u vm-desktop-sync -n 50       # Meldungen des Dienstes
virsh -c qemu:///system list --all               # sieht dein Benutzer die VMs?
vm-desktop-sync suggest "Name der VM"            # Logo-Suche im Terminal testen
```

Zeigt `virsh` einen Fehler, fehlt meist die Gruppe `libvirt` (siehe oben) oder der libvirt-Dienst läuft nicht: `sudo systemctl enable --now libvirtd` (bzw. `virtqemud.socket`).

## Entwickelt und getestet

Entwickelt und im Alltag getestet unter **Manjaro mit KDE Plasma**. Installation und Deinstallation sind zusätzlich mit und ohne systemd sowie mit `dash` und `bash` geprüft. Rückmeldungen von anderen Distributionen sind willkommen – gern als [Issue](https://github.com/Stephan-Lefty/vm-desktop-sync/issues).

## Lizenz

[GPL-3.0-or-later](LICENSE) – © Stephan Rösner

Logos, die über die Logo-Suche geladen werden, gehören ihren jeweiligen Inhabern und werden nur lokal auf deinem Rechner gespeichert.
