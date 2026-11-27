/*
    Live-Vorschau eines Fensters über PipeWire (wie in der Plasma-Fensterleiste).
    Eigene Datei, damit die Taskleiste auch ohne PipeWire-Modul funktioniert.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager

PipeWire.PipeWireSourceItem {
    id: source
    property var winId
    readonly property bool hasThumbnail: source.ready
    anchors.fill: parent
    nodeId: request.nodeId

    TaskManager.ScreencastingRequest {
        id: request
        uuid: source.winId
    }
}
