# Munin for Linux

Always-on game clipping for Linux. It quietly keeps the last few minutes of your screen and sound, and saves them when you press a key. It's built to stay out of your game's way.

Looking for Windows? [Munin for Windows is here](https://github.com/sverre200/JondisClip).

## Download

**[Download Munin for Linux](https://github.com/sverre200/Munin-linux/releases/latest/download/Munin-linux-x86_64.AppImage)** (an AppImage, about 130 MB).

1. Put the file where it can stay, for example in a folder named `Applications` in your home folder.
2. Make it executable: in the file manager under Properties, Permissions, or in a terminal:

   ```
   chmod +x Munin-linux-x86_64.AppImage
   ```

3. Start it. Your desktop asks which screen Munin may record: choose it, and let the desktop remember the choice. Munin adds itself to your application menu and keeps recording in the background while its window is closed.
4. Press **Alt+F10** to save the last 5 minutes. On Hyprland you add the key to your own configuration first, see below.

It is one file. Nothing is installed, and it needs no administrator rights.

## What it needs

- **A 64-bit PC (x86_64) with a recent Linux**: Ubuntu 24.04 or newer, or another distribution with glibc 2.39 or newer. It doesn't start on Debian 12 or Ubuntu 22.04.
- **A Wayland session** with PipeWire and your desktop's screen-sharing portal, the one Discord and OBS use. X11 sessions aren't supported.
- **A graphics card that can encode H.264 video**: NVIDIA with its own driver, or AMD and Intel through VA-API. Fedora leaves H.264 out of its graphics drivers: for AMD, install `mesa-va-drivers-freeworld` from RPM Fusion first.
- `curl`, for updates, and FUSE (`fusermount`), which nearly every desktop has. Without FUSE, start it with `--appimage-extract-and-run`.

## What has been tried

This is the first public release, and few people have used it yet.

| | |
|---|---|
| Hyprland on Arch, NVIDIA RTX 3080 | used on a real PC |
| KDE Plasma 6 | only in a virtual machine |
| GNOME, Sway and other desktops | not tried |
| AMD and Intel graphics cards | not tried |

If you run it on something that isn't in the first row, [say how it went](https://github.com/sverre200/Munin-linux/issues/new), also when it just works.

Known limits: monitors set to 10-bit colour can't be recorded yet. GNOME shows no tray icon without an extension: start Munin again to open its window.

## Hyprland

Hyprland leaves a few things to your own configuration. Munin never changes it; Settings shows each line with the right path, ready to copy.

- **The portal:** install `xdg-desktop-portal-hyprland`.
- **Which screen:** when Hyprland asks, tick "Remember this choice" ("Allow a restore token" in older versions) *before* you click the screen. Otherwise it asks at every start.
- **The save key:** Settings, Recording, "Save hotkey". In `hyprland.conf`:

  ```
  bind = ALT, F10, exec, /path/to/Munin-linux-x86_64.AppImage --save
  ```

- **Starting when you log in:** Settings, General.
- **Notifications** need a program such as mako, dunst or swaync, and the tray icon needs a bar with a tray, such as Waybar's. Without a tray, start Munin again to open its window, and run it with `--quit` to end it.

## Updates

Munin tells you when a newer version exists. Click **Update** in the tray icon's menu or in Settings, Updates. It downloads the new version, checks that it is signed with Munin's own key, puts it in the old file's place and restarts. If the new version doesn't start, the old one is put back. Your clips and settings stay.

A test build from before 0.1.94 doesn't update itself: download this one once by hand.

## If a clip plays with sound but a black picture

Settings, Appearance, turn on "Draw the window with the processor", then close Munin's window and open it again. It only concerns the window, never the recording.

## Removing Munin

Settings, Updates, "Remove Munin". It asks what to take with it. Your recordings and settings are kept unless you choose otherwise. Deleting the file alone leaves its menu entry behind.

## Something not working?

[Open an issue](https://github.com/sverre200/Munin-linux/issues/new) with your distribution, desktop and graphics card, and attach the log file:

```
~/.local/state/munin/munin.log
```

The log can hold the names of folders, programs and games: read it through first if that matters to you.

## Privacy

No account, no telemetry, nothing is uploaded. The update check only asks GitHub for the latest version number, and can be turned off in Settings.

## The files on the release page

`Munin-linux-x86_64.AppImage` is the one to download. The file with the version in its name is the same one, for copies that update themselves; `SHA256SUMS-linux.txt` and its signature are what they check it against. The licences of everything in the AppImage are inside it, in `usr/share/doc/munin-clips`: unpack it with `--appimage-extract` to read them, or to use an FFmpeg library of your own.

There are no DEB or RPM packages yet.
