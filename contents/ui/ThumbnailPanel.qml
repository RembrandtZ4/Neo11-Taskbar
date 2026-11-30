/*
    Fenstervorschau beim Drüberfahren – Titel oben, Live-Bild darunter, wie bei Windows 11
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

Item {
    id: panel

    property var tasksModel
    property var task: null
    property int row: -1
    property bool isGroup: false
    property var winIds: []
    property var titles: []
    property var appIcon
    readonly property int thumbWidth: Kirigami.Units.gridUnit * 12
    readonly property int thumbHeight: Math.round(thumbWidth * 0.5625)

    implicitWidth: content.implicitWidth + Kirigami.Units.smallSpacing * 2
    implicitHeight: content.implicitHeight + Kirigami.Units.smallSpacing * 2

    function showTask(t) {
        task = t;
        row = t.index;
        isGroup = t.isGroup;
        appIcon = t.model.decoration;
        const ids = t.model.WinIdList || [];
        const list = [];
        if (isGroup) {
            const count = tasksModel.rowCount(tasksModel.makeModelIndex(row));
            for (let i = 0; i < count; ++i) {
                list.push(tasksModel.data(tasksModel.makeModelIndex(row, i), 0) || "");
            }
        } else {
            list.push(t.model.display || "");
        }
        titles = list;
        winIds = ids;
    }

    function childIndex(i) {
        return isGroup ? tasksModel.makeModelIndex(row, i) : tasksModel.makeModelIndex(row);
    }

    Row {
        id: content
        x: Kirigami.Units.smallSpacing
        y: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing

        Repeater {
            model: panel.winIds.length

            delegate: Item {
                id: thumb
                required property int index
                width: panel.thumbWidth + Kirigami.Units.smallSpacing * 2
                height: column.implicitHeight + Kirigami.Units.smallSpacing * 2

                // Hover für die ganze Vorschau (auch über dem ✕). Mit thumbMouse.containsMouse ging der
                // Hover beim ✕ verloren → ✕ verschwand → Hover wieder da … und alles flackerte.
                HoverHandler {
                    id: thumbHover
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 6
                    readonly property color base: Kirigami.Theme.textColor
                    color: thumbHover.hovered ? Qt.rgba(base.r, base.g, base.b, 0.08) : "transparent"
                }

                Column {
                    id: column
                    x: Kirigami.Units.smallSpacing
                    y: Kirigami.Units.smallSpacing
                    spacing: Kirigami.Units.smallSpacing

                    Row {
                        spacing: Kirigami.Units.smallSpacing
                        width: panel.thumbWidth

                        Kirigami.Icon {
                            width: Kirigami.Units.iconSizes.small
                            height: width
                            source: panel.appIcon
                        }
                        PC3.Label {
                            width: panel.thumbWidth - Kirigami.Units.iconSizes.small * 2 - Kirigami.Units.smallSpacing * 2
                            text: panel.titles[thumb.index] || ""
                            elide: Text.ElideRight
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }

                    Item {
                        width: panel.thumbWidth
                        height: panel.thumbHeight
                        clip: true

                        Loader {
                            id: live
                            anchors.fill: parent
                            active: panel.visible && panel.winIds.length > 0
                            source: "PipeWireThumb.qml"
                        }
                        Binding {
                            target: live.item
                            property: "winId"
                            value: panel.winIds[thumb.index]
                            when: live.status === Loader.Ready
                        }
                        // Ersatz, solange (oder falls) kein Live-Bild kommt
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.large
                            height: width
                            source: panel.appIcon
                            visible: !(live.item && live.item.hasThumbnail)
                        }
                    }
                }

                // Schließen-Knopf oben rechts (wie Windows 11)
                Rectangle {
                    visible: thumbHover.hovered
                    width: Kirigami.Units.iconSizes.small + 6
                    height: width
                    radius: 4
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 2
                    color: closeMouse.containsMouse ? "#c42b1c" : "transparent"
                    z: 2

                    PC3.Label {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: panel.tasksModel.requestClose(panel.childIndex(thumb.index))
                    }
                }

                MouseArea {
                    id: thumbMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: event => {
                        if (event.button === Qt.MiddleButton) {
                            panel.tasksModel.requestClose(panel.childIndex(thumb.index));
                        } else {
                            panel.tasksModel.requestActivate(panel.childIndex(thumb.index));
                            if (panel.task) {
                                panel.task.hideImmediately();
                            }
                        }
                    }
                }
            }
        }
    }
}
