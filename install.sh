#!/usr/bin/env bash
# Neo11 Taskleiste installieren oder aktualisieren.
#   ./install.sh               installieren/aktualisieren
#   ./install.sh --ersetzen    zusätzlich die bisherige Plasma-Fensterleiste ersetzen
#                              (angeheftete Programme werden übernommen, gleiche Position)
#   ./install.sh --win11       zusätzlich die Leiste auf 48 px stellen (wie Windows 11)
#   ./install.sh --zuruecksetzen   wieder die normale Plasma-Fensterleiste verwenden
set -e
cd "$(dirname "$(readlink -f "$0")")"
ID="de.rembrandtz4.neo11taskbar"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
  echo "kpackagetool6 wurde nicht gefunden. Die Neo11 Taskleiste braucht KDE Plasma 6."
  exit 1
fi
if [ "$(id -u)" -eq 0 ]; then
  echo "Bitte nicht als root bzw. mit sudo starten."
  exit 1
fi

install -Dm644 contents/icons/neo11taskbar.svg "$HOME/.local/share/icons/hicolor/scalable/apps/neo11taskbar.svg"
command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1 || true

if [ -d "$HOME/.local/share/plasma/plasmoids/$ID" ]; then
  kpackagetool6 -t Plasma/Applet -u . >/dev/null && echo "Neo11 Taskleiste aktualisiert."
else
  kpackagetool6 -t Plasma/Applet -i . >/dev/null && echo "Neo11 Taskleiste installiert."
fi

plasma_script() {
  busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" >/dev/null
}

for arg in "$@"; do
  case "$arg" in
    --ersetzen)
      plasma_script '
        panels().forEach(function (p) {
          var ws = p.widgets();
          for (var i = 0; i < ws.length; ++i) {
            var w = ws[i];
            if (w.type != "org.kde.plasma.icontasks" && w.type != "org.kde.plasma.taskmanager") continue;
            w.currentConfigGroup = ["General"];
            var launchers = w.readConfig("launchers", "");
            var pos = w.index;
            var n = p.addWidget("de.rembrandtz4.neo11taskbar");
            n.currentConfigGroup = ["General"];
            n.writeConfig("launchers", launchers);
            w.remove();
            n.index = pos;
          }
        });' && echo "Bisherige Fensterleiste ersetzt – angeheftete Programme wurden übernommen."
      ;;
    --zuruecksetzen)
      plasma_script '
        panels().forEach(function (p) {
          var ws = p.widgets();
          for (var i = 0; i < ws.length; ++i) {
            var w = ws[i];
            if (w.type != "de.rembrandtz4.neo11taskbar") continue;
            w.currentConfigGroup = ["General"];
            var launchers = w.readConfig("launchers", "");
            var pos = w.index;
            var n = p.addWidget("org.kde.plasma.icontasks");
            n.currentConfigGroup = ["General"];
            n.writeConfig("launchers", launchers);
            w.remove();
            n.index = pos;
          }
        });' && echo "Wieder die normale Plasma-Fensterleiste."
      ;;
    --win11)
      plasma_script '
        panels().forEach(function (p) {
          if (p.location == "bottom" || p.location == "top") { p.height = 48; }
        });' && echo "Leiste auf 48 px gestellt (wie Windows 11)."
      ;;
  esac
done

# Plasma neu laden, damit die neue Version sicher verwendet wird
alt="$(pgrep -x plasmashell | head -1 || true)"
if [ -n "$alt" ]; then
  systemctl --user reset-failed plasma-plasmashell.service 2>/dev/null || true
  setsid -f plasmashell --replace >/dev/null 2>&1
  for _ in $(seq 1 10); do
    sleep 1
    neu="$(pgrep -x plasmashell | head -1 || true)"
    if [ -n "$neu" ] && [ "$neu" != "$alt" ]; then
      echo "Plasma wurde neu gestartet."
      break
    fi
  done
  pgrep -x plasmashell >/dev/null || echo "Plasma läuft nicht – bitte Alt+F2 drücken, „plasmashell“ eingeben und Enter."
fi

if [ $# -eq 0 ]; then
  echo
  echo "So kommt sie in die Leiste:"
  echo "  ./install.sh --ersetzen   (ersetzt die bisherige Fensterleiste, übernimmt angeheftete Programme)"
  echo "  oder: Rechtsklick auf die Fensterleiste ▸ „Alternativen anzeigen …“ ▸ „Neo11 Taskleiste“"
fi
