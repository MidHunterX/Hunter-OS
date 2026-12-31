import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import "../config"

Variants {
    id: root
    property bool isOpen: false
    property color backgroundColor: Qt.rgba(Colors.background.r, Colors.background.g, Colors.background.b, 0.92)
    property color buttonColor: Colors.surface_container
    property color buttonHoverColor: Colors.primary
    property color textColor: Colors.on_background
    property color textHoverColor: Colors.background
    property color iconColor: Colors.primary
    property color iconHoverColor: Colors.background
    property color borderHoverColor: Colors.primary
    default property list<LogoutButton> buttons

    model: Quickshell.screens
    PanelWindow {
        id: w

        property var modelData
        screen: modelData

        visible: root.isOpen
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        color: "transparent"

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
            color: root.backgroundColor;
            anchors.fill: parent

            MouseArea {
                anchors.fill: parent
                onClicked: root.isOpen = false

                GridLayout {
                    anchors.centerIn: parent

                    width: parent.width * 0.75
                    height: parent.height * 0.75

                    columns: 3
                    columnSpacing: 0
                    rowSpacing: 0

                    Repeater {
                        model: root.buttons
                        delegate: Rectangle {
                            required property LogoutButton modelData;

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            radius: 15

                            color: ma.containsMouse ? root.buttonHoverColor : root.buttonColor
                            border.color: ma.containsMouse ? root.borderHoverColor : "transparent"
                            border.width: 3

                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on border.color { ColorAnimation { duration: 120 } }

                            MouseArea {
                                id: ma
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.activate(modelData)
                            }

                            Image {
                                id: icon
                                source: Qt.resolvedUrl(`icons/${modelData.icon}.svg`)
                                width: parent.width * 0.25
                                height: parent.width * 0.25
                                sourceSize.width: width
                                sourceSize.height: height
                                fillMode: Image.PreserveAspectFit
                                visible: false
                            }

                            ColorOverlay {
                                anchors.fill: icon
                                source: icon
                                color: ma.containsMouse ? root.iconHoverColor : root.iconColor

                                Behavior on color { ColorAnimation { duration: 120 } }
                            }

                            Text {
                                anchors {
                                    top: icon.bottom
                                    topMargin: 20
                                    horizontalCenter: parent.horizontalCenter
                                }

                                text: modelData.text
                                font.pointSize: 20
                                color: ma.containsMouse ? root.textHoverColor : root.textColor

                                Behavior on color { ColorAnimation { duration: 120 } }
                            }
                        }
                    }
                }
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
