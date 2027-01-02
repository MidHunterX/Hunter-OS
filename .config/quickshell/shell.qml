import Quickshell
import Quickshell.Io
import QtQuick
import Quickshell.Wayland
import "PixelUI"
import "DesktopUI"
import "WLogout"

Scope {

    // █▀█ █ ▀▄▀ █▀▀ █░░ █▄▄ ▄▀█ █▀█
    // █▀▀ █ █░█ ██▄ █▄▄ █▄█ █▀█ █▀▄
    // =============================

    PanelWindow {
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        implicitHeight: 13

        anchors { top: true; left: true; right: true }
        margins { left: 30; right: 30 }
        color: "transparent"

        MeterTime { anchors.left: parent.left }

        // PROXIMITY: Workspaces
        WorkspaceSpecial { anchors.right: workspaces.left }
        WorkspacePersistent {
            id: workspaces
            anchors.horizontalCenter: parent.horizontalCenter
        }
        WorkspaceOther { anchors.left: workspaces.right }

        MeterBattery {
            id: batteryMeter
            anchors.right: parent.right
        }
    }

    // █ █▀▄ █░░ █▀▀   █▀▄▀█ █▀▀ ▀█▀ █▀▀ █▀█
    // █ █▄▀ █▄▄ ██▄   █░▀░█ ██▄ ░█░ ██▄ █▀▄
    // =====================================

    PanelWindow {
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        mask: Region {}   // click-through
        implicitHeight: 15

        anchors { top: true; left: true; right: true }
        color: "transparent"

        MeterIdle {
            // inactivityTriggerSeconds: 3
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // █▀ █░█ █▄▄ █▀▄▀█ ▄▀█ █▀█   █░█ █░█ █▀▄
    // ▄█ █▄█ █▄█ █░▀░█ █▀█ █▀▀   █▀█ █▄█ █▄▀
    // ======================================

    PanelWindow {
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        mask: Region {}   // fully click-through
        implicitHeight: child.implicitHeight

        anchors { top: true; left: true; right: true }
        color: "transparent"

        HyprSubmap {
            id: child
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
        }
    }

    // █▀▄ █▀▀ █▀ █▄▀ ▀█▀ █▀█ █▀█   █░█ █░█ █▀▄
    // █▄▀ ██▄ ▄█ █░█ ░█░ █▄█ █▀▀   █▀█ █▄█ █▄▀
    // ========================================

    PanelWindow {
        // on the desktop wallpaper
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background

        anchors { top: true; left: true; right: true }
        margins { top: 13; left: 13; right: 13 }

        implicitHeight: 35
        color: "transparent"

        // PROXIMITY: ModuleTime x ModuleWifi
        // Wifi strength changes with Time
        ModuleTime {
            id: desktopTime
        }
        ModuleWifi {
            id: desktopWifi
            anchors.left: desktopTime.right
            anchors.leftMargin: 10
            anchors.verticalCenter: desktopTime.verticalCenter
            segments: 8
        }

        // PROXIMITY: ModuleBrightness x ModuleBattery
        // Brightness impacts Battery life
        ModuleBrightness {
            id: desktopBrightness
            anchors.right: desktopBattery.left
            anchors.rightMargin: 10
            anchors.verticalCenter: desktopBattery.verticalCenter
            segments: 8
            max_brightness_threshold: 50
        }
        ModuleBattery {
            id: desktopBattery
            anchors.right: parent.right
        }
    }

    PowerMenu {}

    WLogout {
        id: wlogout
        // Available themes: default, cybr
        property string iconTheme: "default"

        LogoutButton {
            command: "loginctl terminate-user $USER"
            keybind: Qt.Key_L
            text: "Logout"
            icon: "logout"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "systemctl suspend"
            keybind: Qt.Key_U
            text: "Suspend"
            icon: "suspend"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "systemctl poweroff"
            keybind: Qt.Key_S
            text: "Shutdown"
            icon: "shutdown"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "sleep 60 && systemctl poweroff"
            keybind: Qt.Key_G
            text: "Good Night"
            icon: "sleep"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "systemctl reboot"
            keybind: Qt.Key_R
            text: "Reboot"
            icon: "reboot"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "qs ipc call wlogout_windows open && qs ipc call wlogout close"
            keybind: Qt.Key_W
            text: "Windows"
            icon: "windows"
            theme: wlogout.iconTheme
        }
    }

    IpcHandler {
        target: "wlogout"
        function open(): void { wlogout.isOpen = true }
        function close(): void { wlogout.isOpen = false }
        function toggle(): void { wlogout.isOpen = !wlogout.isOpen }
    }

    WLogout {
        id: wlogout_windows

        LogoutButton {
            command: "kitty bash ~/Mid_Hunter/scripts/sys_windows.sh"
            keybind: Qt.Key_W
            text: "Windows"
            icon: "windows"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "kitty bash intention gaming"
            keybind: Qt.Key_G
            text: "Gaming"
            icon: "windows/gaming"
            theme: wlogout.iconTheme
        }

        LogoutButton {
            command: "kitty bash intention photoshop"
            keybind: Qt.Key_P
            text: "Photoshop"
            icon: "windows/photoshop"
            theme: wlogout.iconTheme
        }
    }

    IpcHandler {
        target: "wlogout_windows"
        function open(): void { wlogout_windows.isOpen = true }
        function close(): void { wlogout_windows.isOpen = false }
        function toggle(): void { wlogout_windows.isOpen = !wlogout_windows.isOpen }
    }

    // Using DesktopUI/ModuleWifi instead of PixelUI/MeterWifi
    // Not enough importance to show it all times with PixelUI
    /*
    PanelWindow {
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    mask: Region {} // click-through
    // Positioned at bottom left
    anchors { bottom: true; left: true }
    implicitWidth: wifiMeter.implicitWidth
    implicitHeight: wifiMeter.implicitHeight
    color: "transparent"
    MeterWifi {
    id: wifiMeter
}
}
    */
}
