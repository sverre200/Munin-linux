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
4. Press **F8** to save the last 5 minutes. On Hyprland you add the key to your own configuration first, see below.

It is one file. Nothing is installed, and it needs no administrator rights.

On Arch Linux and NixOS you can install it as a package instead: see [Arch Linux](#arch-linux) and [NixOS](#nixos).

## What it needs

- **A 64-bit PC (x86_64) with a recent Linux**: Ubuntu 24.04 or newer, or another distribution with glibc 2.39 or newer. It doesn't start on Debian 12 or Ubuntu 22.04.
- **A Wayland session** with PipeWire and your desktop's screen-sharing portal, the one Discord and OBS use. X11 sessions aren't supported.
- **A graphics card that can encode H.264 video**: NVIDIA with its own driver, or AMD and Intel through VA-API. Fedora leaves H.264 out of its graphics drivers: for AMD, install `mesa-va-drivers-freeworld` from RPM Fusion first.
- `curl`, for updates, and FUSE (`fusermount`), which nearly every desktop has. Without FUSE, start it with `--appimage-extract-and-run`.

## What has been tried

Munin for Linux is new, and few people have used it yet.

| | |
|---|---|
| Hyprland on Arch, NVIDIA RTX 3080 | used on a real PC |
| KDE Plasma 6 | only in a virtual machine |
| NixOS 26.11 with Sway | only in a virtual machine, without recording |
| The Arch Linux package | only on a test machine, without recording |
| GNOME and other desktops | not tried |
| AMD and Intel graphics cards | not tried |

If you run it on something that isn't in the first row, [say how it went](https://github.com/sverre200/Munin-linux/issues/new), also when it just works.

Known limits: monitors set to 10-bit colour are recorded as ordinary 8-bit clips, which hasn't been tried on a real 10-bit monitor yet. GNOME shows no tray icon without an extension: start Munin again to open its window.

## Hyprland

Hyprland leaves a few things to your own configuration. Munin never changes it; Settings shows each line with the right path, ready to copy.

- **The portal:** install `xdg-desktop-portal-hyprland`.
- **Which screen:** when Hyprland asks, tick "Remember this choice" ("Allow a restore token" in older versions) *before* you click the screen. Otherwise it asks at every start.
- **The save key:** Settings, Recording, "Save hotkey". In `hyprland.conf`:

  ```
  bind = , F8, exec, /path/to/Munin-linux-x86_64.AppImage --save
  ```

- **Starting when you log in:** Settings, General.
- **Notifications** need a program such as mako, dunst or swaync, and the tray icon needs a bar with a tray, such as Waybar's. Without a tray, start Munin again to open its window, and run it with `--quit` to end it.

## Arch Linux

The `arch` folder in this repository has a recipe for a package, made from the latest release's AppImage and pinned by its checksum. Munin isn't in the AUR yet.

To make the package and install it:

```
sudo pacman -S --needed base-devel git
git clone --depth 1 https://github.com/sverre200/Munin-linux.git
cd Munin-linux/arch
makepkg -si
```

Munin is then in your application menu, and its command is `munin`. On Hyprland, set up what is described above as well: Settings shows the lines with the right command.

This package doesn't update itself, and Settings, Updates says so. To get the latest release, run `git pull` in that folder and then `makepkg -si` again. To remove it, first use "Remove Munin" in Settings, Updates: it removes what Munin keeps outside its program and stops Munin starting when you log in. Then run `sudo pacman -Rns munin-clips`.

## NixOS

This repository is a flake with Munin in it, made from the latest release's AppImage and pinned by its checksum. Flakes have to be switched on: `nix.settings.experimental-features = [ "nix-command" "flakes" ];`.

To try it without installing anything:

```
nix run github:sverre200/Munin-linux
```

To install it, add it to your system's `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    munin.url = "github:sverre200/Munin-linux";
  };

  outputs = { nixpkgs, munin, ... }: {
    nixosConfigurations.my-pc = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        { environment.systemPackages = [ munin.packages.x86_64-linux.default ]; }
      ];
    };
  };
}
```

Then run `sudo nixos-rebuild switch --flake .#my-pc`, with your configuration's own name for `my-pc`. Munin is in your application menu, and its command is `munin`.

Your configuration also needs what Munin needs everywhere:

- **Your desktop's screen-sharing portal:** `programs.hyprland.enable = true;` brings Hyprland's and `programs.sway.enable = true;` the wlr one. KDE Plasma and GNOME bring their own.
- **PipeWire:** `services.pipewire.enable = true;`. Most desktop configurations have it already.
- **The graphics card's video encoder:** `hardware.graphics.enable = true;` and the card's driver. For NVIDIA that is `services.xserver.videoDrivers = [ "nvidia" ];`. For Intel, also `hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];`. AMD's comes with Mesa.

The flake uses its own copy of nixpkgs. If your system is on another NixOS version, add `munin.inputs.nixpkgs.follows = "nixpkgs";` to the inputs. Munin then runs on the same C library as your graphics drivers.

On NixOS, Munin doesn't update itself, and Settings, Updates says so. To get the latest release, run `nix flake update munin` and rebuild. To remove it, first use "Remove Munin" in Settings, Updates: it removes what Munin keeps outside its program and stops Munin starting when you log in. Then take Munin out of your configuration and rebuild.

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
