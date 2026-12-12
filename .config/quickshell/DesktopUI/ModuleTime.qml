import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../components"

Item {
    id: root
    implicitHeight: parent.height
    implicitWidth: clockRow.width + 50

    // Shown until the first `date` output arrives
    property string localeDate: Qt.formatDate(clock.date, "ddd d MMM yyyy")

    SlantedBox {
        slantType: "right"
        anchors.left: parent.left
        height: parent.height
        width: clockRow.width + (skewOffset * 2) + 20
        skewOffset: (parent.height / 2)

        color: Colors.surface_container_highest
        borderColor: Colors.outline_variant

        SystemClock {
            id: clock
            precision: SystemClock.Minutes

            // Refresh the locale date every minute
            onDateChanged: {
                dateProc.running = false
                dateProc.running = true
            }
        }

        // Format the date with glibc, i.e. the real system locale (en_XX).
        // Qt has its own built-in CLDR locale data that knows nothing
        // about custom glibc locales and silently falls back.
        Process {
            id: dateProc
            command: ["date", "+%a, %b %d"]
            running: true

            stdout: StdioCollector {
                onStreamFinished: root.localeDate = text.trim()
            }
        }

        Row {
            id: clockRow
            anchors.centerIn: parent
            spacing: 12

            Text {
                text: Qt.formatTime(clock.date, "hh:mm")
                color: Colors.on_surface
                font.pixelSize: 18
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: root.localeDate
                color: Colors.on_surface_variant
                font.pixelSize: 14
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
