# Quickshell - Pixel UI

![Pixelbar + GUI](.assets/quickshell.png)

This status bar is designed for communication with just thin lines. This makes
sure that you get the full screen real-estate all of the time for keeping you
distraction free. The non-intrusive infomation is always there on top when you
need it and detailed information is available on desktop if that's your
intention. `#Hidden_UI: Screen borders as GUI shell interface`

## Modules

### Pixel UI

Edward Tufte’s data-ink ratio principle on steroids.

> Philosophy: Designed to show necessary information encoded in few pixels at all times.
> Function: Repurposes the window gap space instead for full screen real-estate.
> Form: Visually acts as a cyberpunk style slanted segmented accents around window edges.

`./PixelUI/MeterBattery.qml` - 10 Segmented Lines denoting every 10%

`./PixelUI/MeterTime.qml` - 2 Segmented Meters denoting hours and minutes

`./PixelUI/WorkspaceSpecial.qml` + `./PixelUI/WorkspacePersistent.qml` + `./PixelUI/WorkspaceOther.qml`

Primary Priority: 3 persistent workspaces are always shown for quick
navigation. 1 = Dev Work, 2 = Personal Work, 3 = Entertainment. These three
workspaces are the most used and remapped for switching between them
efficiently and ergonomically by assigning them to three fingers in `Hyprland`.

Secondary Priority: Special Workspace indicator conditionally shown on the left
of persistent workspaces. Other workspaces conditionally shown on the right
side.

`./PixelUI/MeterIdle.qml`

This meter indicates the idle status of `swayidle` or `hypridle`.
Displays in the middle replacing Workspace module temporarily.
When you are idle and not using the system, the context of interaction changes.
Instead of Workspace module for quick navigation, the time remaining in Idle
daemon becomes high priority information; effectively replacing it.

### WLogout

`./WLogout/WLogout.qml`

Full replacement for wlogout. Matugen reactive SVG icons. Cyberpunk style UI
aesthetics. The button grid is made up of diagonal chamfered panels which seem
to solve Hermann Grid Illusion problem as well. Create nested keybindings for
modal execution.
