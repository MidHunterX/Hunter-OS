import QtQuick
import Quickshell.Io

QtObject {
    required property string command
    required property string text
    required property string icon
    property string theme: "default"
    property var keybind: null

    id: button

    readonly property Process process: Process {
        command: ["sh", "-c", button.command]
    }

    function exec() {
        process.startDetached();
    }
}
