import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

Item {
    id: gauge

    required property real watts
    required property string displayText
    readonly property real maximum: Math.max(800, Math.ceil((isFinite(watts) ? watts : 0) / 200) * 200)
    readonly property real fraction: isFinite(watts) ? watts / maximum : 0

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Kirigami.Units.gridUnit * 7

    Canvas {
        id: dial
        anchors.fill: parent
        readonly property color accent: Kirigami.Theme.highlightColor
        readonly property color foreground: Kirigami.Theme.textColor
        readonly property color track: Kirigami.Theme.disabledTextColor

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onAccentChanged: requestPaint()
        onForegroundChanged: requestPaint()
        onTrackChanged: requestPaint()

        Connections {
            target: gauge
            function onWattsChanged() { dial.requestPaint() }
        }

        onPaint: {
            const context = getContext("2d")
            context.reset()
            const radius = Math.min(width / 2 - 12, height * 0.72)
            if (radius <= 0)
                return

            const x = width / 2
            const y = radius + 6
            const start = Math.PI * 0.85
            const sweep = Math.PI * 1.3
            const angle = start + sweep * gauge.fraction

            context.lineCap = "round"
            context.lineWidth = 5
            context.globalAlpha = 0.45
            context.strokeStyle = track
            context.beginPath()
            context.arc(x, y, radius, start, start + sweep)
            context.stroke()
            context.globalAlpha = 1

            if (gauge.fraction > 0) {
                context.strokeStyle = accent
                context.beginPath()
                context.arc(x, y, radius, start, angle)
                context.stroke()
            }

            context.strokeStyle = foreground
            context.globalAlpha = 0.55
            context.lineWidth = 1
            context.beginPath()
            for (let tick = 0; tick <= 8; ++tick) {
                const tickAngle = start + sweep * tick / 8
                const inner = radius - (tick % 2 === 0 ? 15 : 11)
                context.moveTo(x + Math.cos(tickAngle) * inner, y + Math.sin(tickAngle) * inner)
                context.lineTo(x + Math.cos(tickAngle) * (radius - 8),
                               y + Math.sin(tickAngle) * (radius - 8))
            }
            context.stroke()
            context.globalAlpha = 1

            if (!isFinite(gauge.watts))
                return

            context.strokeStyle = accent
            context.lineWidth = 3
            context.beginPath()
            context.moveTo(x, y)
            context.lineTo(x + Math.cos(angle) * (radius - 19), y + Math.sin(angle) * (radius - 19))
            context.stroke()
            context.fillStyle = accent
            context.beginPath()
            context.arc(x, y, 4, 0, Math.PI * 2)
            context.fill()
        }
    }

    Kirigami.Heading {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.min(dial.width / 2 - 12, dial.height * 0.72) + 12
        level: 2
        text: gauge.displayText
    }

    PlasmaComponents.Label {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        text: i18n("0 W")
    }

    PlasmaComponents.Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        text: i18n("%1 W", gauge.maximum)
    }
}
