/*
 * SPDX-FileCopyrightText: 2025 Agundur <info@agundur.de>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 *
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "PowerHistory.js" as PowerHistory

PlasmoidItem {
    id: root

    property string host: Plasmoid.configuration.Host //"192.168.178.38"
    property int port: Plasmoid.configuration.Port //8050
    property string cfg_viewMode: Plasmoid.configuration.viewMode
    readonly property string sourceKey: host + ":" + port
    property real panel1: NaN
    property real panel2: NaN
    property real energyToday: NaN
    readonly property real total: panel1 + panel2
    readonly property string powerText: watts(total)
    property bool hasError: false
    property bool historyError: false
    property var points: []
    property double chartTime: Date.now()
    property var activeRequest: null

    function watts(value) {
        return isFinite(value) ? i18n("%1 W", Math.round(value)) : i18n("— W");
    }

    function measurement(value) {
        if (typeof value !== "number" && (typeof value !== "string" || !value.trim()))
            throw new Error("Missing measurement");
        const number = Number(value);
        if (!isFinite(number) || number < 0)
            throw new Error("Invalid measurement");
        return number;
    }

    function refreshHistory(now, sample) {
        chartTime = now;
        try {
            if (sample)
                PowerHistory.record(sourceKey, now, panel1, panel2, energyToday);
            points = PowerHistory.recent(sourceKey, now);
            historyError = false;
        } catch (error) {
            if (!historyError)
                console.warn("EZMonitor history:", error);
            historyError = true;
        }
    }

    onSourceKeyChanged: {
        activeRequest = null;
        panel1 = NaN;
        panel2 = NaN;
        energyToday = NaN;
        hasError = false;
        points = [];
        refreshHistory(Date.now(), false);
    }

    Component.onCompleted: refreshHistory(Date.now(), false)

    function request() {
        const xhr = new XMLHttpRequest();
        activeRequest = xhr;
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || activeRequest !== xhr)
                return;

            const now = Date.now();
            try {
                if (xhr.status !== 200)
                    throw new Error("HTTP " + xhr.status);
                const data = JSON.parse(xhr.responseText).data;
                const first = measurement(data.p1);
                const second = measurement(data.p2);
                const energy = measurement(data.e1) + measurement(data.e2);
                panel1 = first;
                panel2 = second;
                energyToday = energy;
                hasError = false;
            } catch (error) {
                panel1 = NaN;
                panel2 = NaN;
                energyToday = NaN;
                hasError = true;
            }
            refreshHistory(now, !hasError);
        };
        xhr.open("GET", "http://" + sourceKey + "/getOutputData", true);
        xhr.send();
    }

    toolTipMainText: Plasmoid.title
    preferredRepresentation: {
        if (Plasmoid.location === PlasmaCore.Types.Floating || Plasmoid.location === PlasmaCore.Types.Desktop)
            return cfg_viewMode === "Compact" ? compactRepresentation : fullRepresentation;

        return compactRepresentation;
    }
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        interval: 10000
        onTriggered: root.request()
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: layout.implicitHeight + Kirigami.Units.largeSpacing * 2

        ColumnLayout {
            id: layout
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.Label {
                text: i18n("Current total power")
            }

            PowerGauge {
                Layout.alignment: Qt.AlignHCenter
                watts: root.total
                displayText: root.powerText
            }

            RowLayout {
                Layout.fillWidth: true

                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: i18n("Panel 1: %1", root.watts(root.panel1))
                }

                PlasmaComponents.Label {
                    text: i18n("Panel 2: %1", root.watts(root.panel2))
                }
            }

            PlasmaComponents.Label {
                text: isFinite(root.energyToday)
                      ? i18n("Today: %1 kWh", root.energyToday.toLocaleString(Qt.locale(), "f", 2))
                      : i18n("Today: — kWh")
            }

            PlasmaComponents.Label {
                visible: root.hasError
                color: Kirigami.Theme.negativeTextColor
                text: i18n("Can't read the inverter at %1", root.sourceKey)
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            PlasmaComponents.Label {
                text: i18n("Last 24 hours · 5-minute averages")
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: root.historyError || !root.points.length
                wrapMode: Text.Wrap
                text: root.historyError ? i18n("Local history unavailable") : i18n("No measurements yet")
            }

            PowerChart {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: Kirigami.Units.gridUnit * 4
                visible: root.points.length > 0
                points: root.points
                endTime: root.chartTime
            }
        }
    }

    compactRepresentation: Item {
        id: compactView

        Layout.minimumWidth: iconItem.implicitWidth + powerLabel.implicitWidth
        Layout.minimumHeight: powerLabel.implicitHeight

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                root.expanded = !root.expanded;
            }
            cursorShape: Qt.PointingHandCursor
        }

        RowLayout {
            id: row

            anchors.fill: parent
            anchors.centerIn: parent // Zentriert das ganze Layout im Parent
            spacing: PlasmaCore.Units.smallSpacing

            Kirigami.Icon {
                id: iconItem

                source: Plasmoid.icon
                implicitWidth: Kirigami.Units.iconSizes.sizeForLabels
                implicitHeight: Kirigami.Units.iconSizes.sizeForLabels
            }

            PlasmaComponents.Label {
                id: powerLabel

                text: root.powerText
            }

        }

    }

}
