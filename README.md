# Simple_SDDM_2_Roman

- Defference
  - Added roman-clock component.

## (!Before) Set your Background Image

- Please refer to [USAGE.md](./Backgrounds/USAGE.md).

## Install


```
paru -s nvidia-open
```

```
paru -s layer-shell-qt5
```


```bash
paru -S sddm qt6 qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg
```

```bash
sudo vim /etc/sddm.conf
```

```conf
[Theme]
Current=simple_sddm_2_roman

[General]
InputMethod=qtvirtualkeyboard
```

```bash
cd ./simple_sddm_2_roman
rm -rf ./.git
```

```bash
sudo cp -R ./simple_sddm_2_roman /usr/share/sddm/themes/
```

### Based

- This theme is based on [simple_sddm_2](https://github.com/LinuxBeginnings/simple-sddm-2) by [LinuxBeginnings](https://github.com/LinuxBeginnings)
