# RBTray All

> **This project is a fork of [benbuck/rbtray](https://github.com/benbuck/rbtray).**
> All original code and documentation are the work of the upstream authors and
> remain under the same licence (GPL-3.0). This fork only adds the features
> listed under [Changes in this fork](#changes-in-this-fork) below.
>
> Upstream: <https://github.com/benbuck/rbtray>

## Changes in this fork

- **Minimize by middle-clicking the title bar.** A plain middle click on a
  window's title bar (or its minimize/maximize button) sends the window to the
  tray, with no modifier key required. This is handled in `RBHook.cpp` alongside
  the existing right-click / Shift-right-click paths.
- **Dual-instance mode for elevated windows.** Windows refuses cross-integrity
  window messages (UIPI), so a single process can only ever cover windows that
  run at the same privilege level as itself. `RBTray.exe` now accepts
  `--instance=normal` and `--instance=hi`, giving two independent receiver
  windows (`RBTrayHook` and `RBTrayHookHi`). The hook DLL detects the integrity
  level of the process it is running inside, which is the same as the window
  being clicked, and posts the request to the matching instance.
- **No duplicate tray icons.** Before adding its own icon, RBTray checks whether
  the target process already owns a notification-area icon that restores the
  window (e.g. Electron applications) and skips adding a second one.
- **Portable launcher scripts.** `x64/` ships `start-rbtray.cmd`,
  `stop-rbtray.cmd`, `install-autostart.cmd` plus a `scripts/` folder and a
  Chinese usage note (`说明.txt`). They start/stop both instances and register
  the logon tasks using paths relative to their own location.
- **Rebuilt binaries.** `x64/RBTray.exe` and `x64/RBHook.dll` are built with
  MinGW-w64 (the DLL has no C runtime dependency, it only imports
  KERNEL32/USER32/ADVAPI32). `x86/` is unchanged.

## Status

> [!NOTE]
> RBTray is currently in maintenance mode, meaning no new features will be added,
> but bugs may be fixed if reported.

## Overview

RBTray is a small Windows program that runs in the background and allows windows
to be minimized to the system tray by:

- Right-clicking its minimize button
- Middle-clicking its title bar
- Shift-right-clicking its title bar
- Using the Control-Alt-Down hotkey

Not all of these methods will work for every window, so please use whichever
method works best for your needs. Also note that some types of windows can not
be properly minimized at all, most notably Windows Store application windows
such as WhatsApp.

RBTray is free, open source, and is distributed under the terms of the [GNU
General Public Licence](http://www.gnu.org/copyleft/gpl.html).

## Download

- [64 bit binaries](x64)
- [32 bit binaries](x86)
- [Original RBTray](https://sourceforge.net/projects/rbtray/files/)

## Installing

Download either the 32-bit or 64-bit binaries (depending on your OS) to a folder,
for example "`C:\Program Files\RBTray`". Double click RBTray.exe to start it. If
you want it to automatically start after you reboot, create a shortcut to
RBTray.exe in your Start menu's Startup group.

On Windows 10 that is located at
`"C:\Users\YOUR_USERNAME_HERE\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup"`

An alternative way to access it is to press "`WIN` + `R`" then type
`shell:Startup`.

## Using

To minimize a program to the system tray, you can use any of these methods:

- Right-click with the mouse on the program's minimize button.
- Click the middle mouse button on the program's title bar.
- Hold down a Shift key while right-clicking on the program's title bar.
- Pressing Control-Alt-Down on the keyboard (all at the same time).

This should create an icon for the window in the system tray. To restore the
program's window, single-click the program's icon in the tray. Alternatively,
you can right-click on the tray icon which will bring up a popup menu, then
select **Restore Window**.

In some cases, the first two methods cause problems with other software because
of they way they integrate into Windows using a hook to intercept mouse events.
In these cases, you can use the `--no-hook` option, which means that only the
last method of using the Control-Alt-Down hotkey will work. Also in this case
the RBHook.dll isn't needed since it only exists to support the mouse event
hook.

### Running two instances (normal + elevated)

Windows blocks window messages from a lower to a higher integrity level, so a
single instance can only handle one side of the fence: a normal instance cannot
minimize elevated programs, and an elevated instance cannot minimize normal
programs (the hook runs inside the clicked program and has to post back to
RBTray). To cover both, run two instances side by side:

- `RBTray.exe` (window class `RBTrayHook`) - handles normal programs.
- `RBTray.exe --instance=hi` (window class `RBTrayHookHi`) - handles elevated
  programs.

The hook DLL runs inside the program being clicked, so it knows that program's
integrity level, and posts the request to the matching instance (falling back to
the other one if the first is not running). The `Control-Alt-Down` hotkey is
registered by the normal instance only.

Programs that already keep their own notification area icon (Electron/Qt based
ones such as TapTap, WeChat or Chrome) are hidden without adding a second icon,
because clicking their own icon restores the window anyway.

## Exiting

Right-click on any tray icon created by RBTray and click **Exit RBTray** in the
popup menu, or run RBTray.exe with the `--exit` parameter.

## Authors

Nikolay Redko: <http://rbtray.sourceforge.net/>, <https://github.com/nredko>

J.D. Purcell: <http://www.moitah.net/>, <https://github.com/jdpurcell>

Benbuck Nason: <https://github.com/benbuck>

## Contributors

Dimitri Pappas <https://github.com/fragtion>

Ondrej Petrzilka <https://github.com/OndrejPetrzilka>

Andrzej Włoszczyński <https://github.com/Andrzej-W>

Hugo Locurcio <https://github.com/Calinou>

## Other

For original forum, bug tracker, etc. see [RBTray SourceForge project page]
(<http://sourceforge.net/projects/rbtray/>).

Copyright &copy; 1998-2011 Nikolay Redko, J.D. Purcell

Copyright &copy; 2015 Benbuck Nason
