/*
    Kontextmenü der Neo11 Taskleiste im Stil von Windows 11:
    eigenes Plasma-Popup mit runden Ecken (Hintergrund aus dem Plasma-Stil, wie das Startmenü),
    abgerundete Hover-Flächen, Überschrift und Trennlinien.

    entries: Liste von Objekten
      { text, icon, action }   – normaler Eintrag (action = Funktion)
      { header: "Name" }       – Überschrift
      { separator: true }      – Trennlinie
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

PlasmaCore.Dialog {
    id: menu

    property var entries: []

    type: PlasmaCore.Dialog.PopupMenu
    flags: Qt.WindowStaysOnTopHint
    hideOnWindowDeactivate: true
    location: Plasmoid.location

    // Abstand zur Taskleiste: das Menü schwebt wie in Windows 11 etwas darüber
    property int gap: Kirigami.Units.smallSpacing * 2

    // Erst öffnen, wenn die Einträge aufgebaut sind – sonst misst Plasma ein leeres Menü (nur ein Strich).
    // Plasma setzt das Menü wie gewohnt an die Leiste; danach rücken wir es um „gap“ davon weg.
    function openFor(item) {
        visualParent = item;
        Qt.callLater(function () {
            visible = true;
            mainItem.forceActiveFocus();
            nudgeTimer.restart();
        });
    }

    // Solange visualParent gesetzt ist, legt Plasma das Menü immer wieder an die Leiste.
    // Darum: Stelle übernehmen, visualParent lösen und dann frei um „gap“ verschieben.
    function nudge() {
        if (!visible) {
            return;
        }
        let nx = x, ny = y;
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge: ny += gap; break;
        case PlasmaCore.Types.LeftEdge: nx += gap; break;
        case PlasmaCore.Types.RightEdge: nx -= gap; break;
        default: ny -= gap;
        }
        visualParent = null;
        x = nx;
        y = ny;
    }

    mainItem: FocusScope {
        readonly property real menuWidth: Math.max(Kirigami.Units.gridUnit * 12, column.implicitWidth)
        readonly property real menuHeight: column.implicitHeight
        // PlasmaCore.Dialog richtet die Fenstergröße nach Breite/Höhe und den Layout-Werten des Inhalts
        width: menuWidth
        height: menuHeight
        implicitWidth: menuWidth
        implicitHeight: menuHeight
        Layout.minimumWidth: menuWidth
        Layout.preferredWidth: menuWidth
        Layout.maximumWidth: menuWidth
        Layout.minimumHeight: menuHeight
        Layout.preferredHeight: menuHeight
        Layout.maximumHeight: menuHeight
        Keys.onEscapePressed: menu.visible = false

        Timer {
            id: nudgeTimer
            interval: 40
            onTriggered: menu.nudge()
        }

        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 1

            Repeater {
                model: menu.entries

                delegate: Item {
                    id: entry
                    required property var modelData
                    readonly property bool isSep: modelData.separator === true
                    readonly property bool isHeader: modelData.header !== undefined

                    Layout.fillWidth: true
                    implicitWidth: isSep ? 0 : row.implicitWidth + Kirigami.Units.largeSpacing * 3
                    implicitHeight: isSep ? Kirigami.Units.smallSpacing * 2 + 1
                                  : isHeader ? Kirigami.Units.gridUnit * 1.6 : Kirigami.Units.gridUnit * 2

                    // Trennlinie
                    Rectangle {
                        visible: entry.isSep
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: Kirigami.Units.smallSpacing
                        height: 1
                        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)
                    }

                    // Hover-Fläche mit runden Ecken
                    Rectangle {
                        visible: !entry.isSep && !entry.isHeader
                        anchors.fill: parent
                        radius: 5
                        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b,
                                       mouse.pressed ? 0.05 : mouse.containsMouse ? 0.09 : 0)
                        Behavior on color {
                            ColorAnimation { duration: Kirigami.Units.shortDuration }
                        }
                    }

                    RowLayout {
                        id: row
                        visible: !entry.isSep
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: Kirigami.Units.largeSpacing
                        spacing: Kirigami.Units.largeSpacing

                        Kirigami.Icon {
                            visible: !entry.isHeader
                            source: entry.modelData.icon || ""
                            implicitWidth: Kirigami.Units.iconSizes.small
                            implicitHeight: Kirigami.Units.iconSizes.small
                        }
                        PC3.Label {
                            text: entry.isHeader ? entry.modelData.header : (entry.modelData.text || "")
                            font.weight: entry.isHeader ? Font.DemiBold : Font.Normal
                            opacity: entry.isHeader ? 0.6 : 1
                            font.pointSize: entry.isHeader ? Kirigami.Theme.defaultFont.pointSize * 0.9
                                                           : Kirigami.Theme.defaultFont.pointSize
                        }
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        enabled: !entry.isSep && !entry.isHeader
                        hoverEnabled: true
                        onClicked: {
                            menu.visible = false;
                            if (typeof entry.modelData.action === "function") {
                                entry.modelData.action();
                            }
                        }
                    }
                }
            }
        }
    }
}
