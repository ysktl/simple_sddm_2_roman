# Simple_SDDM_2_Roman

An SDDM login theme with a roman clock. Its colors follow the background image.

![Preview](theme/preview.jpg)

## Install

Install the dependencies (Arch Linux):

```bash
sudo pacman -S --needed sddm qt6-declarative qt6-5compat qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
```

Install the theme and make it the active SDDM theme:

```bash
sudo ./scripts/install.sh
```

Run the same command to update. It keeps your settings and backgrounds. Changes to
the SDDM configuration go to `/etc/sddm.conf.d/zz-simple_sddm_2_roman.conf`. If
`/etc/sddm.conf` selects another theme, the script changes it there and keeps a
backup in `/etc/sddm.conf.bak`.

To remove the theme, run `sudo ./scripts/install.sh --uninstall`.

## Change the background

```bash
sudo ./scripts/install.sh --background ~/Pictures/wall.jpg
sudo ./scripts/install.sh --background samurai-tux-4K-UHD-3840x2160.jpg
```

The first form copies your own image, GIF or video. The second selects one of the
sample images in [theme/Backgrounds](theme/Backgrounds).

## Change settings

[theme/theme.conf](theme/theme.conf) lists every setting with its default. Override
them when you install:

```bash
sudo ./scripts/install.sh --set FormPosition=right --set "HourFormat=hh:mm AP"
```

The overrides are stored in `theme.conf.user` next to the installed `theme.conf`,
where SDDM reads them. To go back to the defaults, add `--reset`.

## Colors

The theme samples the background as it appears on the screen and derives the text,
icon and panel colors from it. Text keeps a contrast ratio of at least
`AdaptiveContrast` (4.5 by default) over 95% of the form. If the background is too
uneven for that, a panel fades in behind the form.

To use the fixed colors from `theme.conf` instead, set `AdaptiveColors=false`.

## Upgrade from a manual installation

Earlier versions were copied by hand and used `Backgrounds/default`. The installer
keeps that file but selects the sample image. To keep your background, run:

```bash
sudo ./scripts/install.sh --set Background=Backgrounds/default
```

Edits that you made to the installed `theme.conf` are replaced. Pass them with
`--set`.

## Develop

| Path | Content |
| --- | --- |
| `theme/` | The files that are installed, and nothing else |
| `scripts/` | The installer |
| `tests/` | Checks that also run in CI, see [tests/README.md](tests/README.md) |

Preview the theme in a window with `sddm-greeter-qt6 --test-mode --theme theme`.

### Based

- This theme is based on [simple_sddm_2](https://github.com/LinuxBeginnings/simple-sddm-2) by [LinuxBeginnings](https://github.com/LinuxBeginnings)
