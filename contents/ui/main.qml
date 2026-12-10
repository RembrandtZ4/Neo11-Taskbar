/*
    Neo11 Taskleiste – Taskleiste im Stil von Windows 11 für KDE Plasma 6
    SPDX-FileCopyrightText: 2026 RembrandtZ4
    SPDX-License-Identifier: GPL-2.0-or-later

    Benutzt das Fenster-Modell von Plasma (org.kde.taskmanager) – dieselbe Grundlage wie
    die Plasma-Fensterleiste, aber mit eigener Oberfläche und frei einstellbarer Symbolgröße.
*/

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property var cfg: Plasmoid.configuration
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property int thickness: vertical ? width : height

    // Knopf- und Symbolgröße: frei einstellbar, aber nie größer als die Leiste
    readonly property int buttonSize: Math.max(16, Math.min(cfg.buttonSize, thickness > 0 ? thickness : cfg.buttonSize))
    readonly property int iconSize: Math.max(12, Math.min(cfg.iconSize, buttonSize - 4))
    readonly property int spacing: cfg.spacing

    // Gerade gezogener Knopf (zum Umsortieren)
    property int dragFrom: -1

    // Gemeinsame Fenstervorschau für alle Knöpfe (wird beim Drüberfahren befüllt)
    readonly property alias thumbPanel: thumbPanel

    ThumbnailPanel {
        id: thumbPanel
        visible: false
        tasksModel: allTasks
    }

    // Die Leiste füllt den freien Platz (wie die KDE-Fensterleiste),
    // damit Infobereich und Uhr rechts außen bleiben.
    Layout.fillWidth: !vertical
    Layout.fillHeight: vertical
    Layout.minimumWidth: vertical ? -1 : buttonSize
    Layout.preferredWidth: vertical ? -1 : grid.implicitWidth
    Layout.minimumHeight: vertical ? buttonSize : -1
    Layout.preferredHeight: vertical ? grid.implicitHeight : -1

    // Fortschritt/Zähler je Programm (Schlüssel: Name der .desktop-Datei ohne Endung),
    // empfangen direkt über D-Bus (Unity-LauncherEntry)
    property var launcherStates: ({})

    function desktopKey(url) {
        let s = String(url || "");
        s = s.replace(/^application:\/\//, "").replace(/^applications:/, "");
        s = s.split("?")[0];
        s = s.substring(s.lastIndexOf("/") + 1);
        return s.replace(/\.desktop$/, "").toLowerCase();
    }

    function unityEntry(service, appUri, props) {
        const states = Object.assign({}, launcherStates);
        if (props === null || props === undefined) {
            for (const k in states) {
                if (states[k].service === service) {
                    delete states[k];
                }
            }
        } else {
            const key = desktopKey(appUri);
            const old = states[key] || {service: service, progress: 0, progressVisible: false,
                                        count: 0, countVisible: false, urgent: false, state: "normal"};
            const st = Object.assign({}, old, {service: service});
            if (props["progress"] !== undefined) st.progress = Number(props["progress"]);
            if (props["progress-visible"] !== undefined) st.progressVisible = !!props["progress-visible"];
            if (props["count"] !== undefined) st.count = Number(props["count"]);
            if (props["count-visible"] !== undefined) st.countVisible = !!props["count-visible"];
            if (props["urgent"] !== undefined) st.urgent = !!props["urgent"];
            // eigener Zusatz von Neo Explorer: "normal" / "paused" / "error"
            if (props["x-neo-state"] !== undefined) st.state = String(props["x-neo-state"]);
            else if (props["urgent"] !== undefined) st.state = st.urgent ? "paused" : "normal";
            states[key] = st;
        }
        launcherStates = states;
    }

    readonly property var progressSourceList: {
        const out = [];
        for (const line of String(cfg.progressSources || "").split("\n")) {
            const parts = line.trim().split(/\s+/);
            if (parts.length >= 2 && parts[0] && parts[1].startsWith("/")) {
                out.push({service: parts[0], path: parts[1]});
            }
        }
        return out;
    }

    // eigene Datei über Loader: fehlt das D-Bus-Modul, lädt die Taskleiste trotzdem
    Loader {
        id: unityLoader
        active: cfg.showProgress && root.progressSourceList.length > 0
        source: "UnityWatcher.qml"
        onLoaded: item.sources = Qt.binding(() => root.progressSourceList)
        Connections {
            target: unityLoader.item
            ignoreUnknownSignals: true
            function onEntry(service, appUri, props) {
                root.unityEntry(service, appUri, props);
            }
        }
        onStatusChanged: if (status === Loader.Error) console.warn("Neo11 Taskleiste: D-Bus-Modul für den Fortschritt fehlt")
    }

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: allTasks

        screenGeometry: Plasmoid.containment.screenGeometry
        activity: activityInfo.currentActivity

        filterByCurrentVirtualDesktop: cfg.onlyCurrentDesktop
        filterByScreen: cfg.onlyCurrentScreen
        filterByActivity: cfg.onlyCurrentActivity

        // Wie bei Windows 11: angeheftete Programme und laufende Fenster teilen sich einen Platz
        hideActivatedLaunchers: true
        separateLaunchers: false
        launchInPlace: true
        sortMode: TaskManager.TasksModel.SortManual
        groupMode: cfg.groupWindows ? TaskManager.TasksModel.GroupApplications : TaskManager.TasksModel.GroupDisabled
        groupInline: false

        onLauncherListChanged: {
            if (cfg.launchers.join("\n") !== launcherList.join("\n")) {
                Plasmoid.configuration.launchers = launcherList;
            }
        }

        Component.onCompleted: launcherList = cfg.launchers
    }

    // Angeheftete Programme von außen geändert (z. B. per Skript) → übernehmen
    Connections {
        target: Plasmoid.configuration
        function onValueChanged(key, value) {
            if (key === "launchers" && allTasks.launcherList.join("\n") !== cfg.launchers.join("\n")) {
                allTasks.launcherList = cfg.launchers;
            }
        }
    }

    function indexAt(x, y) {
        const p = grid.mapFromItem(root, x, y);
        const child = grid.childAt(p.x, p.y);
        return child && child.taskIndex !== undefined ? child.taskIndex : -1;
    }

    // Programme aus dem Startmenü oder Dateimanager hierher ziehen = anheften
    DropArea {
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: drop => {
            if (!drop.hasUrls) {
                return;
            }
            for (const url of drop.urls) {
                allTasks.requestAddLauncher(url);
            }
            drop.acceptProposedAction();
        }
    }

    Grid {
        id: grid
        // Ausrichtung: 0 = links/oben, 1 = mittig (wie Windows 11)
        x: root.vertical ? Math.round((root.width - width) / 2)
                         : (cfg.alignment === 1 ? Math.round((root.width - width) / 2) : 0)
        y: root.vertical ? (cfg.alignment === 1 ? Math.round((root.height - height) / 2) : 0)
                         : Math.round((root.height - height) / 2)
        flow: root.vertical ? Grid.TopToBottom : Grid.LeftToRight
        rows: root.vertical ? -1 : 1
        columns: root.vertical ? 1 : -1
        spacing: root.spacing

        move: Transition {
            NumberAnimation {
                properties: "x,y"
                duration: Kirigami.Units.shortDuration
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            id: repeater
            model: allTasks

            delegate: TaskButton {
                tasksModel: allTasks
                rootItem: root
            }
        }
    }
}
