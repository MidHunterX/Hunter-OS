import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import "../config"

Variants {
    id: root
    property bool isOpen: false

    // Alpha handled by Iris agent via awww via hyprland
    property color backgroundColor: Qt.rgba(Colors.background.r, Colors.background.g, Colors.background.b, 0.00)
    property color buttonColor: Qt.rgba(Colors.surface_container.r, Colors.surface_container.g, Colors.surface_container.b, 0.60)
    property color buttonHoverColor: Colors.primary
    property color textColor: Colors.on_background
    property color textHoverColor: Colors.background
    property color iconColor: Colors.primary
    property color iconHoverColor: Colors.background
    property color borderHoverColor: Colors.primary
    property color accentColor: Colors.secondary
    default property list<LogoutButton> buttons

    model: Quickshell.screens
    PanelWindow {
        id: w

        property var modelData
        screen: modelData

        visible: root.isOpen
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "quickshell-wlogout"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        color: "transparent"

        // Uncomment for power-on flickering
        // onVisibleChanged: if (visible) boot.restart()

        contentItem {
            focus: root.isOpen
            Keys.onPressed: event => {
                if (!root.isOpen) return;

                if (event.key == Qt.Key_Escape) {
                    root.isOpen = false;
                } else {
                    for (let i = 0; i < root.buttons.length; i++) {
                        let button = root.buttons[i];
                        if (event.key == button.keybind) {
                            root.activate(button);
                            break;
                        }
                    }
                }
                event.accepted = true;
            }
        }

        anchors {
            top: true
            left: true
            bottom: true
            right: true
        }

        Rectangle {
            color: root.backgroundColor
            anchors.fill: parent
            clip: true

            SystemClock {
                id: clock
                precision: SystemClock.Seconds
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.isOpen = false
            }

            ColumnLayout {
                id: hud
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.78, 1300)
                height: parent.height * 0.72
                spacing: 24

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "END SESSION?"
                        color: root.textColor
                        style: Text.Raised
                        styleColor: root.accentColor
                        font { pixelSize: 38; bold: true; letterSpacing: 6 }
                    }

                    Text {
                        text: Qt.formatDateTime(clock.date, "hh:mm:ss")
                        color: root.iconColor
                        font { pixelSize: 28; letterSpacing: 3 }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 2
                    color: root.iconColor

                    Rectangle {
                        width: parent.width * 0.18
                        height: 6
                        color: root.accentColor
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 3
                    columnSpacing: 20
                    rowSpacing: 20
                    uniformCellWidths: true
                    uniformCellHeights: true

                    Repeater {
                        model: root.buttons
                        delegate: Item {
                            id: tile
                            required property LogoutButton modelData

                            readonly property bool hot: ma.containsMouse
                            readonly property real cut: 28
                            property real glitch: 0

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            onHotChanged: if (hot) jolt.restart()

                            SequentialAnimation {
                                id: jolt
                                NumberAnimation { target: tile; property: "glitch"; to: 9; duration: 40 }
                                NumberAnimation { target: tile; property: "glitch"; to: -6; duration: 50 }
                                NumberAnimation { target: tile; property: "glitch"; to: 3; duration: 40 }
                                NumberAnimation { target: tile; property: "glitch"; to: 0; duration: 60 }
                            }

                            // Panel with two chamfered corners
                            Shape {
                                anchors.fill: parent
                                preferredRendererType: Shape.CurveRenderer

                                ShapePath {
                                    fillColor: tile.hot ? root.buttonHoverColor : root.buttonColor
                                    strokeColor: tile.hot ? root.borderHoverColor : root.iconColor
                                    strokeWidth: 2

                                    Behavior on fillColor { ColorAnimation { duration: 120 } }

                                    PathPolyline {
                                        path: [
                                            Qt.point(tile.cut, 1),
                                            Qt.point(tile.width - 1, 1),
                                            Qt.point(tile.width - 1, tile.height - tile.cut),
                                            Qt.point(tile.width - tile.cut, tile.height - 1),
                                            Qt.point(1, tile.height - 1),
                                            Qt.point(1, tile.cut),
                                            Qt.point(tile.cut, 1)
                                        ]
                                    }
                                }
                            }

                            // Side tab
                            Rectangle {
                                x: -4
                                anchors.verticalCenter: parent.verticalCenter
                                width: 8
                                height: tile.hot ? parent.height * 0.5 : parent.height * 0.18
                                color: root.accentColor

                                Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            }

                            // Key hint, only for printable keys
                            Text {
                                anchors { top: parent.top; right: parent.right; margins: 14 }
                                readonly property int key: tile.modelData.keybind
                                visible: key > 32 && key < 127
                                text: visible ? `[${String.fromCharCode(key)}]` : ""
                                color: tile.hot ? root.textHoverColor : root.accentColor
                                font { pixelSize: 18; bold: true }
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 18

                                Item {
                                    id: iconBox
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(tile.width, tile.height) * 0.34
                                    height: width

                                    Image {
                                        id: icon
                                        anchors.fill: parent
                                        source: Qt.resolvedUrl(`icons/${tile.modelData.theme}/${tile.modelData.icon}.svg`)
                                        sourceSize.width: width
                                        sourceSize.height: height
                                        fillMode: Image.PreserveAspectFit
                                        visible: false
                                    }

                                    // Offset copy for the glitch effect
                                    ColorOverlay {
                                        width: parent.width
                                        height: parent.height
                                        x: tile.glitch
                                        source: icon
                                        color: root.accentColor
                                        opacity: tile.glitch == 0 ? 0 : 0.85
                                    }

                                    ColorOverlay {
                                        anchors.fill: parent
                                        source: icon
                                        color: tile.hot ? root.iconHoverColor : root.iconColor
                                    }
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: tile.modelData.text
                                    color: tile.hot ? root.textHoverColor : root.textColor
                                    font {
                                        pixelSize: 22
                                        bold: true
                                        capitalization: Font.AllUppercase
                                        letterSpacing: 4
                                    }
                                    transform: Translate { x: -tile.glitch }
                                }
                            }

                            MouseArea {
                                id: ma
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.activate(tile.modelData)
                            }
                        }
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Click a panel or press its key. Esc to cancel."
                    color: root.textColor
                    opacity: 0.6
                    font { pixelSize: 14; letterSpacing: 2 }
                }
            }

            // CRT scanlines
            Canvas {
                anchors.fill: parent
                opacity: 0.25
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.reset();
                    c.fillStyle = "#000000";
                    for (let y = 0; y < height; y += 4)
                        c.fillRect(0, y, width, 1);
                }
            }

            // Slow sweep bar
            Rectangle {
                width: parent.width
                height: 90
                opacity: 0.08
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: root.iconColor }
                }

                NumberAnimation on y {
                    running: w.visible
                    loops: Animation.Infinite
                    from: -90
                    to: w.height
                    duration: 5000
                }
            }

            // Power-on flicker
            SequentialAnimation {
                id: boot
                NumberAnimation { target: hud; property: "opacity"; from: 0; to: 1; duration: 70 }
                NumberAnimation { target: hud; property: "opacity"; to: 0.3; duration: 50 }
                NumberAnimation { target: hud; property: "opacity"; to: 1; duration: 130 }
            }
        }
    }

    function activate(button) {
        if (!root.isOpen)
            return;
        button.exec();
        root.isOpen = false;
    }
}
