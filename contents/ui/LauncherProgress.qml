/*
    Fortschritt und Zähler auf dem Symbol (Unity-LauncherEntry), z. B. der Kopierfortschritt
    von Neo Explorer oder Downloads im Browser.
    Zwei Wege, der erste mit Daten gewinnt:
      1. eigener D-Bus-Empfang (UnityWatcher.qml → rootItem.launcherStates), z. B. Neo Explorer
      2. Plasmas SmartLauncher, falls dessen QML-Typ geladen ist (seit Plasma 6.6 steckt er im
         Plugin der KDE-Fensterleiste und ist nur da, wenn die irgendwo läuft)
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root
    property url launcherUrl
    property bool vertical: false
    property bool showCount: true
    property var states: ({})
    property string key: ""
    property int style: 0
    property int thickness: 6
    property int margin: 4
    property bool useAccent: true
    property color runColor: "#3b82e6"
    property color pausedColor: "#e8b339"
    property color errorColor: "#e5383b"
    property bool blink: true
    readonly property string pstate: ownBusy && own.state ? own.state : (urgent ? "paused" : "normal")
    readonly property bool isError: busy && pstate === "error"
    property color barColor: isError ? errorColor
                           : (pstate === "paused" ? pausedColor : (useAccent ? Kirigami.Theme.highlightColor : runColor))
    Behavior on barColor { ColorAnimation { duration: 180 } }

    // Fehler: Knopf blinkt ein paar Mal rot, danach bleibt der rote Balken stehen
    onIsErrorChanged: {
        if (isError && blink) {
            blinkAnim.restart();
        } else if (!isError) {
            blinkAnim.stop();
            glow.opacity = 0;
        }
    }
    Rectangle {
        id: glow
        anchors.fill: parent
        radius: 4
        opacity: 0
        color: Qt.rgba(root.errorColor.r, root.errorColor.g, root.errorColor.b, 0.45)
        border.width: 1
        border.color: root.errorColor
        SequentialAnimation {
            id: blinkAnim
            loops: 5
            NumberAnimation { target: glow; property: "opacity"; to: 1; duration: 260; easing.type: Easing.OutQuad }
            NumberAnimation { target: glow; property: "opacity"; to: 0; duration: 360; easing.type: Easing.InQuad }
        }
    }
    anchors.fill: parent

    property QtObject smart: null

    Component.onCompleted: {
        // Plasmas eigener Typ – neuer Modulname zuerst, dann der alte (bis Plasma 6.5)
        for (const uri of ["plasma.applet.org.kde.plasma.taskmanager", "org.kde.plasma.private.taskmanager"]) {
            const c = Qt.createComponent(uri, "SmartLauncherItem", Component.PreferSynchronous, root);
            if (c && c.status === Component.Ready) {
                const o = c.createObject(root);
                if (o) {
                    o.launcherUrl = Qt.binding(() => root.launcherUrl);
                    smart = o;
                    break;
                }
            }
        }
    }

    readonly property var own: states ? states[key] : undefined
    readonly property bool ownBusy: !!own && own.progressVisible
    readonly property bool smartBusy: !!smart && smart.progressVisible

    readonly property bool busy: ownBusy || smartBusy
    readonly property real frac: Math.max(0, Math.min(1, ownBusy ? own.progress : (smartBusy ? smart.progress / 100 : 0)))
    readonly property bool urgent: ownBusy ? !!own.urgent : (!!smart && smart.urgent)
    readonly property bool countOn: (!!own && own.countVisible && own.count > 0) || (!!smart && smart.countVisible && smart.count > 0)
    readonly property int countNum: (!!own && own.countVisible) ? own.count : (smart ? smart.count : 0)

    // Balken unten im Knopf (bei senkrechter Leiste: rechts) – Dicke/Abstand einstellbar
    Rectangle {
        id: track
        visible: root.busy && root.style === 0
        readonly property int t: Math.max(2, root.thickness)
        readonly property int m: Math.max(0, root.margin)
        radius: t / 2
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.22)
        width: root.vertical ? t : parent.width - 2 * m
        height: root.vertical ? parent.height - 2 * m : t
        x: root.vertical ? parent.width - width - 2 : m
        y: root.vertical ? m : parent.height - height - 2
        Rectangle {
            radius: parent.radius
            color: root.barColor
            width: root.vertical ? parent.width : Math.max(parent.t, parent.width * root.frac)
            height: root.vertical ? Math.max(parent.t, parent.height * root.frac) : parent.height
            y: root.vertical ? parent.height - height : 0
            Behavior on width { NumberAnimation { duration: 200 } }
            Behavior on height { NumberAnimation { duration: 200 } }
        }
    }

    // Alternative: ganzer Knopf füllt sich (wie Windows 7)
    Rectangle {
        visible: root.busy && root.style === 1
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: root.vertical ? parent.width : parent.width * root.frac
        height: root.vertical ? parent.height * root.frac : parent.height
        radius: 4
        color: Qt.rgba(root.barColor.r, root.barColor.g, root.barColor.b, 0.38)
        border.width: 1
        border.color: Qt.rgba(root.barColor.r, root.barColor.g, root.barColor.b, 0.7)
        Behavior on width { NumberAnimation { duration: 200 } }
        Behavior on height { NumberAnimation { duration: 200 } }
    }

    // Zähler oben rechts (z. B. noch offene Dateien)
    Rectangle {
        visible: root.showCount && root.countOn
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
            text: root.countNum > 99 ? "99+" : root.countNum
            color: Kirigami.Theme.highlightedTextColor
            font.pixelSize: Math.round(parent.height * 0.68)
            font.bold: true
        }
    }
}
