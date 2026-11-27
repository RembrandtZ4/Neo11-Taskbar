# Neo11 Taskbar

A taskbar widget for KDE Plasma 6 in the style of Windows 11 – part of the Neo11 look ([Neo11Menu](https://github.com/RembrandtZ4/Neo11Menu), [Neo11-Icons](https://github.com/RembrandtZ4/Neo11-Icons), [Neo Explorer](https://github.com/RembrandtZ4/Neo-Explorer), [Neo Settings](https://github.com/RembrandtZ4/Neo-KDE-Settings)).

Plasma ties the size of the task manager icons to the panel height. Neo11 Taskbar doesn't: **icon size, button size and spacing are set independently** – e.g. 24 px icons in 40 px buttons on a 48 px panel, exactly like Windows 11.

![Neo11 Taskbar – window preview on hover](docs/screenshots/desktop.png)

| | |
|---|---|
| ![Context menu](docs/screenshots/kontextmenue.png) | ![Settings in Neo Settings](docs/screenshots/neo-settings.png) |

![Left or centered](docs/screenshots/ausrichtung.png)

<sub>Demo images – Neo11 look with [Neo11-Icons](https://github.com/RembrandtZ4/Neo11-Icons) / Demo-Bilder im Neo11-Look</sub>

## Features

- Icon size, button (hover area) size and spacing as sliders
- Windows 11 look: rounded hover area, small pill under running apps, long bright pill under the active window (optionally in the accent color), pulsing while an app starts, orange when an app wants attention
- Live window previews on hover (PipeWire), click to switch, middle click or ✕ to close
- Pinned apps (drag apps from the start menu onto the taskbar), reorder by dragging
- Click the active window to minimize it, Shift+click or middle click for a new window
- Windows of the same app grouped (click cycles through them) – can be turned off
- Works on bottom, top, left and right panels
- Pure QML, uses Plasma's own task model (`org.kde.taskmanager`) – no compiling

## Install

```
git clone https://github.com/RembrandtZ4/Neo11-Taskbar.git
cd Neo11-Taskbar
./install.sh --ersetzen          # replaces the current task manager, keeps your pinned apps
./install.sh --ersetzen --win11  # … and sets the panel to 48 px like Windows 11
```

Update: `cd ~/Neo11-Taskbar && git pull && ./install.sh` · Back to Plasma's task manager: `./install.sh --zuruecksetzen`

Settings: right-click a taskbar icon ▸ *Taskleiste einrichten …*, or right-click an empty spot of the taskbar ▸ *Neo11 Taskleiste einrichten …*. Icons can be aligned left or centered (Windows 11). All settings are also available in [Neo Settings](https://github.com/RembrandtZ4/Neo-KDE-Settings) ▸ Personalization ▸ Taskbar.

---

# Neo11 Taskleiste (Deutsch)

Taskleisten-Widget für KDE Plasma 6 im Stil von Windows 11. Plasma koppelt die Symbolgröße an die Leistenhöhe – die Neo11 Taskleiste nicht: **Symbolgröße, Knopfgröße und Abstände sind einzeln einstellbar**, z. B. 24-px-Symbole in 40-px-Knöpfen auf einer 48-px-Leiste, genau wie bei Windows 11.

## Funktionen

- Symbolgröße, Knopfgröße (Hover-Feld) und Abstand als Schieberegler
- Windows-11-Optik: abgerundetes Hover-Feld, kurzer Strich unter laufenden Programmen, langer heller Strich unter dem aktiven Fenster (wahlweise in Akzentfarbe), pulsiert beim Starten, orange bei „Aufmerksamkeit“
- Live-Fenstervorschau beim Drüberfahren, Klick wechselt, Mittelklick oder ✕ schließt
- Angeheftete Programme (aus dem Startmenü auf die Leiste ziehen), Umsortieren per Ziehen
- Klick aufs aktive Fenster minimiert, Umschalt-/Mittelklick öffnet ein neues Fenster
- Fenster eines Programms zusammengefasst (Klick wechselt durch) – abschaltbar
- Funktioniert unten, oben, links und rechts

## Installieren

```
git clone https://github.com/RembrandtZ4/Neo11-Taskbar.git
cd Neo11-Taskbar
./install.sh --ersetzen          # ersetzt die bisherige Fensterleiste, behält angeheftete Programme
./install.sh --ersetzen --win11  # … und stellt die Leiste auf 48 px wie bei Windows 11
```

Aktualisieren: `cd ~/Neo11-Taskbar && git pull && ./install.sh` · Zurück zur Plasma-Fensterleiste: `./install.sh --zuruecksetzen`

Einstellungen: Rechtsklick auf ein Symbol ▸ *Taskleiste einrichten …* oder Rechtsklick auf eine freie Stelle der Leiste ▸ *Neo11 Taskleiste einrichten …*. Die Symbole lassen sich links oder mittig (Windows 11) ausrichten. Alle Einstellungen gibt es auch in [Neo Einstellungen](https://github.com/RembrandtZ4/Neo-KDE-Settings) ▸ Personalisierung ▸ Taskleiste.

## Lizenz

GPL-2.0-or-later © 2026 RembrandtZ4
