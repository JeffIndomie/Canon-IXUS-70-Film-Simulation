# IXUS 70 CHDK LUT Picker

Film looks baked into the JPEG at capture, for the **Canon DIGITAL IXUS 70 /
PowerShot SD1000 DIGITAL ELPH / IXY DIGITAL 10** running
[CHDK](https://chdk.fandom.com).

A CHDK Lua script swaps one native colour table in the camera's RAM, so Canon's
own JPEG processing applies the look: Fuji Classic Negative, Classic Chrome,
Velvia, Kodak Gold 200, Portra 400 Pastel and more. No editing afterwards, no
extra wait between shots, nothing flashed to the camera. Switching off clears it.

## Download

Pick the package that matches your camera's Canon firmware. Each one is
complete: the picker, 14 looks, Canon's original colour table, credits,
install guide and optional desktop tools. CHDK itself comes from the official
autobuild; each guide links the right build.

| Canon firmware | Package | Release zip | Tested |
|---|---|---|---|
| GM1.00C | [firmware-1.00C](firmware-1.00C/) | `IXUS70-LUT-Picker-v3.6-fw1.00C.zip` | On a real camera |
| GM1.01A | [firmware-1.01A](firmware-1.01A/) | `IXUS70-LUT-Picker-v3.6-fw1.01A.zip` | v2 on a real camera; v3 in an emulator |
| GM1.01B | [firmware-1.01B](firmware-1.01B/) | `IXUS70-LUT-Picker-v3.6-fw1.01B.zip` | Emulator only |
| GM1.02A | [firmware-1.02A](firmware-1.02A/) | `IXUS70-LUT-Picker-v3.6-fw1.02A.zip` | Emulator only |

The zips are on the [Releases](../../releases) page. You can also download
this repository and use the folder for your firmware.

The script is the same in every package and checks the firmware itself: if the
camera, CHDK build or Canon firmware doesn't match, it stops without changing
anything.

### Which firmware do I have?

Put an empty file named `vers.req` on the top level of the SD card (each
package has one in `FIRMWARE_CHECK`). Start the camera in playback, hold
**FUNC./SET** and press **DISP.** The screen shows **Firmware Ver GM1.0xx**.

## Install in short

1. Check your firmware (above).
2. Install the official CHDK build for that firmware.
3. Copy the package's `SD_CARD/CHDK` folder onto the card, merging folders.
4. In CHDK: `<ALT>` > FUNC./SET > Load Script from File > `LUTPICK.LUA`, then
   press the shutter to open the picker.
5. Optional: set Script Autostart to On to reapply your last look at every
   start, even when the camera starts in playback.

Full steps, autoboot and troubleshooting are in each package's README.

## Looks

| Menu name | File | Source |
|---|---|---|
| Acros, Astia, Classic Chrome, Classic Negative, Eterna, Eterna Bleach Bypass, Pro Neg Std, Provia, Reala Ace, Velvia | `ACROS.BIN` … `VELVIA.BIN` | Converted from Fujifilm's official F-Log2 LUTs |
| Classic Negative 400, Classic Negative Soft | `CN400.BIN`, `CN_SOFT.BIN` | Custom Fuji-derived renderings |
| Kodak Gold 200 | `GOLD200.BIN` | Adapted from spektrafilm, CC BY-SA 4.0 |
| Portra 400 Pastel | `PORTRA4P.BIN` | Adapted from the RawTherapee Film Simulation Collection, CC BY-SA 4.0 |
| Original Canon | `IX70ORIG.BIN` | The camera's own table |

These are approximations made for this camera. They aren't identical to a
Fujifilm camera or real film. There's no grain effect.

To make your own looks from a `.cube` file, see [tools](tools/).

## Repository layout

```
firmware-1.00C/ … firmware-1.02A/   one complete package per firmware
  README.md                         install guide for that firmware
  SD_CARD/CHDK/...                  copy onto the SD card
  FIRMWARE_CHECK/vers.req
LOOK_CREDITS/                       sources, attributions and licences of the looks
tools/                              optional desktop converters (Python 3)
build_release.py                    makes the per-firmware release zips
```

## Licences

- **Picker script and tools** (`LUTPICK.LUA`, `tools/*.py`, `build_release.py`):
  GPL-2.0, see [LICENSE](LICENSE).
- **Look files**: not covered by the GPL. Kodak Gold 200 and Portra 400 Pastel
  are CC BY-SA 4.0. The Fujifilm-based looks are converted from Fujifilm's
  official LUT download. Details in [LOOK_CREDITS](LOOK_CREDITS/).
- **CHDK** is a separate GPL project and is not included.

This package is an independent experimental addition; it is not an official
Fujifilm product. Not affiliated with Canon, Fujifilm or Kodak.

## Reporting

If you try it on 1.01A, 1.01B or 1.02A, please open an issue saying whether it
worked, with your firmware version and CHDK build. If the picker shows an
error, include a photo of the screen.
