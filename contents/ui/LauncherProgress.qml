/*
    Fortschritt und Zähler auf dem Symbol (Unity-LauncherEntry über Plasmas SmartLauncher),
    z. B. der Kopierfortschritt von Neo Explorer oder Downloads im Browser.
    Eigene Datei, damit die Taskleiste auch dann lädt, wenn das private Plasma-Modul fehlt.
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.taskmanager as TaskManagerApplet

Item {
    id: root
    property url launcherUrl
    property bool vertical: false
    property bool showCount: true
    anchors.fill: parent

    TaskManagerApplet.SmartLauncherItem {
        id: smart
        launcherUrl: root.launcherUrl
    }

    readonly property bool busy: smart.progressVisible
    readonly property real frac: Math.max(0, Math.min(1, smart.progress / 100))

    // dünner Balken unten im Knopf (bei senkrechter Leiste: rechts)
    Rectangle {
        id: track
        visible: root.busy
        radius: 1.5
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.18)
        width: root.vertical ? 3 : parent.width - 10
        height: root.vertical ? parent.height - 10 : 3
        x: root.vertical ? parent.width - width - 5 : 5
        y: root.vertical ? 5 : parent.height - height - 5
        Rectangle {
            radius: parent.radius
            color: smart.urgent ? "#e8b339" : Kirigami.Theme.highlightColor
            width: root.vertical ? parent.width : Math.max(3, parent.width * root.frac)
            height: root.vertical ? Math.max(3, parent.height * root.frac) : parent.height
            y: root.vertical ? parent.height - height : 0
            Behavior on width { NumberAnimation { duration: 200 } }
            Behavior on height { NumberAnimation { duration: 200 } }
        }
    }

    // Zähler oben rechts (z. B. noch offene Dateien)
    Rectangle {
        visible: root.showCount && smart.countVisible && smart.count > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 2
        height: Math.round(parent.height * 0.36)
        width: Math.max(height, countLabel.implicitWidth + 6)
        radius: height / 2
        color: Kirigami.Theme.highlightColor
        Text {
            id: countLabel
            anchors.centerIn: parent
            text: smart.count > 99 ? "99+" : smart.count
            color: Kirigami.Theme.highlightedTextColor
            font.pixelSize: Math.round(parent.height * 0.68)
            font.bold: true
        }
    }
}
