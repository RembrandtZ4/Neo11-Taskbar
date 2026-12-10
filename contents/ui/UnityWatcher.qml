/*
    Empfängt Fortschritt/Zähler (Unity-LauncherEntry) direkt über D-Bus – ohne das private
    Plasma-Modul der KDE-Fensterleiste, das seit Plasma 6.6 nur noch in deren eigenem Plugin steckt.
    Je Quelle ein SignalWatcher (D-Bus-Name + Objektpfad des sendenden Programms).
    Eigene Datei (über Loader), damit die Taskleiste auch ohne das D-Bus-Modul lädt.
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: watcher
    // Liste von {service, path}
    property var sources: []
    // (Quelle, App-URI, Eigenschaften); props = null, wenn das Programm den Bus verlassen hat
    signal entry(string service, string appUri, var props)

    Repeater {
        model: watcher.sources
        delegate: Item {
            required property var modelData

            DBus.SignalWatcher {
                busType: DBus.BusType.Session
                service: modelData.service
                path: modelData.path
                iface: "com.canonical.Unity.LauncherEntry"
                function dbusUpdate(appUri, props) {
                    watcher.entry(modelData.service, String(appUri), props);
                }
            }

            // Programm beendet (oder abgestürzt) → Anzeige wegnehmen
            DBus.DBusServiceWatcher {
                busType: DBus.BusType.Session
                watchedService: modelData.service
                onRegisteredChanged: {
                    if (!registered) {
                        watcher.entry(modelData.service, "", null);
                    }
                }
            }
        }
    }
}
