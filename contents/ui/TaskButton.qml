/*
    Ein Knopf der Neo11 Taskleiste – Hover-Feld, Symbol und Anzeigestrich wie bei Windows 11
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmaCore.ToolTipArea {
    id: task

    required property var model
    required property int index
    property var tasksModel
    property var rootItem

    readonly property int taskIndex: index
    readonly property var cfg: Plasmoid.configuration
    readonly property bool running: model.IsWindow === true || model.IsStartup === true
    readonly property bool isActive: model.IsActive === true
    readonly property bool isGroup: model.IsGroupParent === true
    readonly property bool attention: model.IsDemandingAttention === true
    readonly property bool hovered: mouse.containsMouse
    property bool dragging: false
    property point pressPos

    width: rootItem.buttonSize
    height: rootItem.buttonSize
    z: dragging ? 10 : 0
    opacity: model.IsStartup === true ? 0.75 : 1

    // Vorschau beim Drüberfahren: geöffnete Fenster mit Vorschaubild, angeheftete Programme mit Namen
    location: Plasmoid.location
    active: cfg.showToolTips && !contextMenu.visible && rootItem.dragFrom < 0
    interactive: model.IsWindow === true && cfg.showThumbnails
    mainText: model.AppName || model.display || ""
    subText: model.IsWindow === true && !cfg.showThumbnails ? (model.display || "") : ""
    mainItem: model.IsWindow === true && cfg.showThumbnails ? rootItem.thumbPanel : null

    onContainsMouseChanged: {
        if (containsMouse && model.IsWindow === true && cfg.showThumbnails) {
            rootItem.thumbPanel.showTask(task);
        }
    }

    function modelIndex() {
        return tasksModel.makeModelIndex(index);
    }

    function publishGeometry() {
        if (model.IsWindow !== true) {
            return;
        }
        const p = task.mapToGlobal(0, 0);
        tasksModel.requestPublishDelegateGeometry(modelIndex(), Qt.rect(p.x, p.y, width, height), task);
    }

    onXChanged: Qt.callLater(publishGeometry)
    onYChanged: Qt.callLater(publishGeometry)
    onWidthChanged: Qt.callLater(publishGeometry)
    onHeightChanged: Qt.callLater(publishGeometry)
    Component.onCompleted: Qt.callLater(publishGeometry)

    // Angeheftete Programme: Der Button existiert schon vor dem Start (ohne Fenster) und wird beim Start zum
    // Fenster-Button, ohne sich zu bewegen. Dann ebenfalls die Position melden – sonst weiß KWin nicht, wohin
    // es beim Minimieren animieren soll, und lässt die Animation weg. Ebenso bei neuen Fenstern in einer Gruppe.
    readonly property bool isWindow: model.IsWindow === true
    readonly property var winIds: model.WinIdList
    onIsWindowChanged: Qt.callLater(publishGeometry)
    onWinIdsChanged: Qt.callLater(publishGeometry)

    function activate(modifiers) {
        if (modifiers & Qt.ShiftModifier) {
            tasksModel.requestNewInstance(modelIndex());
            return;
        }
        if (isGroup) {
            // Gruppe: zum nächsten Fenster der Gruppe wechseln (wie Windows 11)
            const count = tasksModel.rowCount(modelIndex());
            let activeChild = -1;
            let lastChild = 0;
            let lastTime = null;
            for (let i = 0; i < count; ++i) {
                const ci = tasksModel.makeModelIndex(index, i);
                if (tasksModel.data(ci, TaskManager.AbstractTasksModel.IsActive)) {
                    activeChild = i;
                }
                const t = tasksModel.data(ci, TaskManager.AbstractTasksModel.LastActivated);
                if (t && (!lastTime || t > lastTime)) {
                    lastTime = t;
                    lastChild = i;
                }
            }
            const target = activeChild >= 0 ? (activeChild + 1) % count : lastChild;
            tasksModel.requestActivate(tasksModel.makeModelIndex(index, target));
            return;
        }
        if (model.IsWindow === true && isActive && cfg.minimizeActive) {
            tasksModel.requestToggleMinimized(modelIndex());
            return;
        }
        tasksModel.requestActivate(modelIndex());
    }

    function middleClick() {
        switch (cfg.middleClickAction) {
        case 0:
            tasksModel.requestNewInstance(modelIndex());
            break;
        case 1:
            if (model.IsWindow === true) {
                tasksModel.requestClose(modelIndex());
            }
            break;
        }
    }

    // Mehrere Fenster in der Gruppe: angedeutete Kacheln dahinter (wie gestapelte Fenster)
    readonly property int windowCount: isGroup ? Math.max(2, model.ChildCount || 2) : (running ? 1 : 0)
    Repeater {
        model: cfg.groupStack ? Math.max(0, Math.min(2, task.windowCount - 1)) : 0
        Rectangle {
            required property int index
            readonly property int off: (index + 1) * 3
            z: -1 - index
            width: task.width - 4 - off
            height: task.height - 4 - off
            x: rootItem.vertical ? 2 : 2 + off
            y: rootItem.vertical ? 2 + off : 2
            radius: cfg.hoverRadius
            readonly property color base: Kirigami.Theme.textColor
            color: Qt.rgba(base.r, base.g, base.b, 0.035)
            border.width: 1
            border.color: Qt.rgba(base.r, base.g, base.b, index === 0 ? 0.22 : 0.13)
        }
    }

    // Hover- und Aktiv-Feld (abgerundet wie bei Windows 11)
    Rectangle {
        id: background
        anchors.fill: parent
        radius: cfg.hoverRadius
        readonly property color base: Kirigami.Theme.textColor
        readonly property real strength: cfg.hoverStrength / 100
        color: {
            if (mouse.pressed) {
                return Qt.rgba(base.r, base.g, base.b, strength * 0.6);
            }
            if (task.hovered || task.dragging) {
                return Qt.rgba(base.r, base.g, base.b, strength * (task.isActive ? 1.4 : 1.0));
            }
            if (task.isActive) {
                return Qt.rgba(base.r, base.g, base.b, strength * 0.8);
            }
            if (task.attention) {
                return Qt.rgba(1, 0.55, 0, 0.25);
            }
            return "transparent";
        }
        border.width: task.isActive || task.hovered ? 1 : 0
        border.color: Qt.rgba(base.r, base.g, base.b, strength * 0.6)
        Behavior on color {
            ColorAnimation {
                duration: Kirigami.Units.shortDuration
            }
        }
    }

    Kirigami.Icon {
        id: icon
        anchors.centerIn: parent
        // Wie bei Windows 11: beim Klicken kurz kleiner
        width: mouse.pressed ? Math.round(rootItem.iconSize * 0.85) : rootItem.iconSize
        height: width
        // Nicht auf Standardgrößen (16/22/32/48) runden – jede Pixelgröße erlauben
        roundToIconSize: false
        source: model.decoration
        active: task.hovered
        Behavior on width {
            NumberAnimation {
                duration: 80
            }
        }
    }

    // Fortschritt/Zähler auf dem Symbol (z. B. Kopieren in Neo Explorer) – geladen über Loader,
    // fehlt das Plasma-Modul, bleibt die Taskleiste trotzdem heil
    Loader {
        anchors.fill: parent
        active: cfg.showProgress && !!model.LauncherUrlWithoutIcon
        source: "LauncherProgress.qml"
        onLoaded: {
            item.launcherUrl = Qt.binding(() => model.LauncherUrlWithoutIcon);
            item.vertical = Qt.binding(() => rootItem.vertical);
            item.showCount = Qt.binding(() => cfg.showProgressCount);
            item.states = Qt.binding(() => rootItem.launcherStates);
            item.style = Qt.binding(() => cfg.progressStyle);
            item.thickness = Qt.binding(() => cfg.progressThickness);
            item.margin = Qt.binding(() => cfg.progressMargin);
            item.useAccent = Qt.binding(() => cfg.progressAccent);
            item.runColor = Qt.binding(() => cfg.progressColor);
            item.pausedColor = Qt.binding(() => cfg.progressPausedColor);
            item.errorColor = Qt.binding(() => cfg.progressErrorColor);
            item.blink = Qt.binding(() => cfg.progressBlink);
            item.key = Qt.binding(() => rootItem.desktopKey(model.LauncherUrlWithoutIcon));
        }
    }

    // Anzahl Fenster als kleine Zahl (optional)
    Rectangle {
        visible: cfg.groupCount && task.windowCount > 1
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 3
        height: Math.round(parent.height * 0.32)
        width: Math.max(height, groupCountLabel.implicitWidth + 5)
        radius: height / 2
        color: Qt.rgba(0.15, 0.15, 0.15, 0.9)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.25)
        Text {
            id: groupCountLabel
            anchors.centerIn: parent
            text: task.windowCount
            color: "#e8e8e8"
            font.pixelSize: Math.round(parent.height * 0.66)
            font.bold: true
        }
    }

    // Anzeigestrich: kurz und gedimmt = läuft, lang und hell = aktives Fenster
    Rectangle {
        id: indicator
        visible: task.running && cfg.indicatorStyle !== 2
        readonly property bool horizontalBar: !rootItem.vertical
        readonly property int longSide: cfg.indicatorStyle === 1 ? 4 : (task.isActive ? 16 : 6)
        readonly property int shortSide: cfg.indicatorStyle === 1 ? 4 : 3
        width: horizontalBar ? longSide : shortSide
        height: horizontalBar ? shortSide : longSide
        radius: Math.min(width, height) / 2
        color: {
            if (task.attention) {
                return "#ff9a3c";
            }
            if (task.isActive && cfg.indicatorAccent) {
                return Kirigami.Theme.highlightColor;
            }
            const c = Kirigami.Theme.textColor;
            return Qt.rgba(c.r, c.g, c.b, task.isActive ? 0.95 : 0.5);
        }
        x: {
            switch (Plasmoid.location) {
            case PlasmaCore.Types.LeftEdge:
                return 1;
            case PlasmaCore.Types.RightEdge:
                return parent.width - width - 1;
            default:
                return Math.round((parent.width - width) / 2);
            }
        }
        y: {
            switch (Plasmoid.location) {
            case PlasmaCore.Types.TopEdge:
                return 1;
            case PlasmaCore.Types.LeftEdge:
            case PlasmaCore.Types.RightEdge:
                return Math.round((parent.height - height) / 2);
            default:
                return parent.height - height - 1;
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Kirigami.Units.longDuration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: Kirigami.Units.longDuration
                easing.type: Easing.OutCubic
            }
        }
        // Programm startet gerade: Strich pulsiert
        property real pulse: 1
        opacity: model.IsStartup === true ? pulse : 1
        SequentialAnimation on pulse {
            running: model.IsStartup === true
            loops: Animation.Infinite
            NumberAnimation { to: 0.3; duration: 500 }
            NumberAnimation { to: 1; duration: 500 }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

        onPressed: event => {
            task.pressPos = Qt.point(event.x, event.y);
            if (event.button === Qt.RightButton) {
                task.hideImmediately();
                // Zweiter Rechtsklick auf dasselbe Symbol schließt das Menü wieder. Der Klick lässt das Menü
                // schon durch den Fokuswechsel zugehen – darum zählt auch „gerade eben geschlossen“.
                if (contextMenu.visible || Date.now() - contextMenu.closedAt < 400) {
                    contextMenu.visible = false;
                    contextMenu.closedAt = 0;
                } else {
                    task.openContextMenu();
                }
            }
        }

        onPositionChanged: event => {
            if (!pressed || !(pressedButtons & Qt.LeftButton)) {
                return;
            }
            if (!task.dragging) {
                const dist = Math.abs(event.x - task.pressPos.x) + Math.abs(event.y - task.pressPos.y);
                if (dist < Qt.styleHints.startDragDistance) {
                    return;
                }
                task.dragging = true;
                rootItem.dragFrom = task.index;
                task.hideImmediately();
            }
            const p = mapToItem(rootItem, event.x, event.y);
            const target = rootItem.indexAt(p.x, p.y);
            if (target >= 0 && target !== task.index) {
                tasksModel.move(task.index, target);
            }
        }

        onReleased: event => {
            if (task.dragging) {
                task.dragging = false;
                rootItem.dragFrom = -1;
                tasksModel.syncLaunchers();
                return;
            }
            if (!containsMouse) {
                return;
            }
            if (event.button === Qt.LeftButton) {
                task.activate(event.modifiers);
            } else if (event.button === Qt.MiddleButton) {
                task.middleClick();
            }
        }

        onWheel: wheel => wheel.accepted = false
    }

    NeoMenu {
        id: contextMenu
    }

    // Einträge werden beim Öffnen zusammengestellt – wie bei Windows 11 steht „Schließen“ ganz unten
    function openContextMenu() {
        const launcherUrl = (task.model.LauncherUrlWithoutIcon || "").toString();
        const pinned = launcherUrl !== "" && tasksModel.launcherPosition(task.model.LauncherUrlWithoutIcon) >= 0;
        const isWindow = task.model.IsWindow === true;
        let e = [{ header: task.model.AppName || task.model.display || "" }];
        e.push({
            text: isWindow ? "Neues Fenster" : "Öffnen",
            icon: isWindow ? "window-new" : "media-playback-start",
            action: () => isWindow ? task.tasksModel.requestNewInstance(task.modelIndex())
                                   : task.tasksModel.requestActivate(task.modelIndex())
        });
        e.push({ separator: true });
        if (launcherUrl !== "" && task.model.IsStartup !== true) {
            e.push({
                text: pinned ? "Von Taskleiste lösen" : "An Taskleiste anheften",
                icon: pinned ? "window-unpin" : "window-pin",
                action: () => pinned ? task.tasksModel.requestRemoveLauncher(task.model.LauncherUrlWithoutIcon)
                                     : task.tasksModel.requestAddLauncher(task.model.LauncherUrl)
            });
        }
        e.push({ text: "Taskleiste einrichten …", icon: "configure",
                 action: () => Plasmoid.internalAction("configure").trigger() });
        if (isWindow && task.model.IsClosable !== false) {
            e.push({ separator: true });
            e.push({ text: task.isGroup ? "Alle Fenster schließen" : "Fenster schließen", icon: "window-close",
                     action: () => task.tasksModel.requestClose(task.modelIndex()) });
        }
        contextMenu.entries = e;
        contextMenu.openFor(task);
    }
}
