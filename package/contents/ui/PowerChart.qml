import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "PowerHistory.js" as PowerHistory

ColumnLayout {
    id: chart

    required property var points
    required property double endTime
    readonly property real scaleMax: Math.max(50, Math.ceil(points.reduce(function(maximum, point) {
        return Math.max(maximum, point.watts)
    }, 0) / 50) * 50)

    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true

        ColumnLayout {
            Layout.fillHeight: true

            PlasmaComponents.Label {
                text: i18n("%1 W", chart.scaleMax)
            }

            Item { Layout.fillHeight: true }

            PlasmaComponents.Label {
                text: i18n("0 W")
            }
        }

        Canvas {
            id: plot
            Layout.fillWidth: true
            Layout.fillHeight: true
            readonly property color lineColor: Kirigami.Theme.highlightColor
            readonly property color gridColor: Kirigami.Theme.disabledTextColor

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onLineColorChanged: requestPaint()
            onGridColorChanged: requestPaint()

            Connections {
                target: chart
                function onPointsChanged() { plot.requestPaint() }
                function onEndTimeChanged() { plot.requestPaint() }
            }

            onPaint: {
                const context = getContext("2d")
                context.reset()
                context.strokeStyle = gridColor
                context.globalAlpha = 0.45
                context.beginPath()
                context.moveTo(0, 2)
                context.lineTo(width, 2)
                context.moveTo(0, height - 2)
                context.lineTo(width, height - 2)
                context.stroke()

                context.globalAlpha = 1
                context.strokeStyle = lineColor
                context.fillStyle = lineColor
                context.lineWidth = 2
                context.beginPath()

                let previousBucket = -1
                for (const point of chart.points) {
                    const x = Math.max(2, Math.min(width - 2,
                        width * (1 - (chart.endTime - point.bucket) / PowerHistory.duration)))
                    const y = height - 2 - (height - 4) * point.watts / chart.scaleMax
                    if (point.bucket - previousBucket === PowerHistory.interval) {
                        context.lineTo(x, y)
                    } else {
                        context.fillRect(x - 1, y - 1, 2, 2)
                        context.moveTo(x, y)
                    }
                    previousBucket = point.bucket
                }
                context.stroke()
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true

        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: i18n("24 hours ago")
        }

        PlasmaComponents.Label {
            text: i18n("Now")
        }
    }
}
