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

    function openFor(item) {
        visualParent = item;
        visible = true;
        mainItem.forceActiveFocus();
    }

    mainItem: FocusScope {
        implicitWidth: Math.max(Kirigami.Units.gridUnit * 12, column.implicitWidth)
        implicitHeight: column.implicitHeight
        Keys.onEscapePressed: menu.visible = false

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
