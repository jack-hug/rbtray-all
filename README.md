# RBTray All

A small Windows program that runs in the background and minimizes windows to the
system tray.

> **This project is a fork of [benbuck/rbtray](https://github.com/benbuck/rbtray).**
> All original code and documentation are the work of the upstream authors and
> remain under the same licence (GPL-3.0). See [Credits](#credits).
>
> Upstream: <https://github.com/benbuck/rbtray>

## What this fork adds

- **Middle-click the title bar to minimize.** No modifier key needed. Works on
  the title bar and on the minimize/maximize buttons.
- **Both normal and elevated windows are covered.** Windows refuses window
  messages across integrity levels (UIPI), and the hook DLL runs *inside* the
  clicked program, so one process can only ever handle one side. This fork runs
  two cooperating instances — one normal, one elevated — and the hook posts each
  request to the matching one.
- **No duplicate tray icons.** If the target program already owns a tray icon
  that restores its window (Electron-style apps such as TapTap, Discord, Slack),
  RBTray only hides the window instead of adding a second identical icon.
- **Portable, ready-to-run package.** Start, stop and autostart are one
  double-click each, and every path is resolved relative to the package folder,
  so the whole directory can be moved or copied to another PC.

The original right-click and Shift-right-click gestures are untouched and still
work.

## Download

Grab the ZIP from the [Releases](../../releases/latest) page and extract it
anywhere, for example `C:\Program Files\RBTray`.

| File | Purpose |
| --- | --- |
| `RBTray.exe` | The program. One binary, two instance modes. |
| `RBHook.dll` | Mouse hook. Must stay next to `RBTray.exe`. |
| `start-rbtray.cmd` | **Start** both instances (normal + elevated). |
| `stop-rbtray.cmd` | **Stop** both instances, including the elevated one. |
| `install-autostart.cmd` | Register the two logon tasks so it starts with Windows. |
| `scripts\` | Implementation of the three commands above. Not needed by hand. |
| `Instructions.txt` | English quick-start — how to use it, nothing else. |
| `说明.txt` | The same quick-start in Chinese. |

Windows 10/11, 64-bit. 32-bit builds are **not** included — `x86/` in this
repository is still the upstream, unmodified binary and has none of the features
above.

## Usage

Minimize a window to the tray with any of these:

| Gesture | Notes |
| --- | --- |
| **Middle-click the title bar** | The main gesture in this fork. |
| Right-click the minimize/maximize button | Upstream behaviour. |
| Shift + right-click the title bar | Upstream behaviour. |
| `Ctrl` + `Alt` + `Down` | Hotkey, acts on the foreground window. |

Restore by clicking the window's tray icon, or right-click the icon and pick
**Restore Window**. Exit with **Exit RBTray** in that menu, or `RBTray.exe --exit`.

### Starting, stopping, autostart

Double-click the `.cmd` files — not the `.ps1` files, and not `RBTray.exe`.
Launching `RBTray.exe` directly only starts the **normal** instance, which
cannot touch elevated windows.

| I want to… | Double-click |
| --- | --- |
| Start both instances | `start-rbtray.cmd` |
| Stop both instances | `stop-rbtray.cmd` |
| Start automatically at logon | `install-autostart.cmd` |

`install-autostart.cmd` registers two scheduled tasks
(`RBTray Normal` / `RBTray Elevated`) pointing at the current folder, and asks
for elevation once via UAC. After that, logon startup needs no prompt and the
elevated instance runs without a UAC dialog. Moving the folder breaks the tasks
— run `install-autostart.cmd` again from the new location.

The normal instance owns the `Ctrl`+`Alt`+`Down` hotkey; the elevated instance
deliberately does not register it, so the two never fight over it.

## Known limitations

- **Electron/Qt frameless windows** (TapTap, Discord, Slack, spotify…) draw their
  own title bar as a *client* area, so the middle click arrives as
  `WM_MBUTTONDOWN` and the hook does not intercept it. Use `Ctrl`+`Alt`+`Down`
  for these.
- **A program is only reachable by an instance of the same privilege level.**
  A normal instance cannot minimize Task Manager; an elevated instance cannot
  minimize Chrome. Running both (as the scripts do) covers everything.
- **Programs that draw their own tray icon but do not restore the window on
  click** (Chrome's "background apps" icon, for example) still get a second icon
  from RBTray — without it there would be no way to bring the window back. The
  two icons look alike but both work.
- **Windows Store / UWP apps** generally cannot be minimized this way at all.
- `--no-hook` still exists: it disables the mouse hook and leaves only the
  hotkey, for cases where the hook disturbs other software.

## Building

The upstream Visual Studio solution (`RBTray.sln`) still builds the sources. The
binaries shipped in `x64/` were produced with MinGW-w64 instead:

```sh
# Hook DLL: no C runtime dependency, so nothing extra is injected into the
# processes it gets loaded into.
g++ -c -O2 -DNDEBUG -DUNICODE -D_UNICODE -I. -o RBHook.o RBHook.cpp
g++ -shared -nostdlib -O2 -o RBHook.dll RBHook.o nocrt.o RBHook.def \
    -lkernel32 -luser32 -ladvapi32 -Wl,--subsystem,windows \
    -Wl,-e,_DllMainCRTStartup

# Executable: imported through RBHook.lib, so the exports must keep the MSVC
# mangled names (?RegisterHook@@YAHPEAUHINSTANCE__@@@Z, ?UnRegisterHook@@YAXXZ).
g++ -O2 -DNDEBUG -DUNICODE -D_UNICODE -mwindows -o RBTray.exe \
    RBTray.cpp rbtray_res.o -LRBHook -lRBHook \
    -luser32 -lshell32 -lgdi32 -ladvapi32 -static -static-libgcc -static-libstdc++
```

`-DUNICODE -D_UNICODE` is required (`RBTray.h` defines the window class as a
wide string).

## 中文说明

包内 [`x64/说明.txt`](x64/说明.txt) 是一份精简的中文用法说明（英文版为
[`x64/Instructions.txt`](x64/Instructions.txt)）。

一句话版本：**双击 `start-rbtray.cmd` 启动、`stop-rbtray.cmd` 停止、
`install-autostart.cmd` 装开机自启；不要直接双击 `RBTray.exe`（只会启动普通
那份），也不要双击 `.ps1`（会被记事本打开）。**

中键点标题栏最小化（本 fork 新增），`Ctrl`+`Alt`+`Down` 作为备用。

## Credits

Original RBTray by:

- Nikolay Redko — <http://rbtray.sourceforge.net/>, <https://github.com/nredko>
- J.D. Purcell — <http://www.moitah.net/>, <https://github.com/jdpurcell>
- Benbuck Nason — <https://github.com/benbuck>

Contributors: Dimitri Pappas, Ondrej Petrzilka, Andrzej Włoszczyński,
Hugo Locurcio.

Original project page and history: <http://sourceforge.net/projects/rbtray/>.

Copyright &copy; 1998-2011 Nikolay Redko, J.D. Purcell<br>
Copyright &copy; 2015 Benbuck Nason

## Licence

GNU General Public Licence v3.0 — see [LICENSE.txt](LICENSE.txt).
