# LUT Picker for Canon IXUS 70 — firmware 1.01A

Canon DIGITAL IXUS 70 / PowerShot SD1000 DIGITAL ELPH / IXY DIGITAL 10
Picker version 3.6 · package for Canon firmware **GM1.01A** only

The LUT Picker gives the camera film looks (Fuji Classic Negative, Classic
Chrome, Kodak Gold 200 and more) that are baked straight into the JPEG when you
take the photo. There's no editing afterwards and no extra wait between shots.

It is a CHDK Lua script that swaps one native colour table in the camera's RAM,
so Canon's own JPEG processing applies the look. Nothing is flashed or written
to the camera's firmware. Switching the camera off clears the change.

If your camera has firmware 1.00C, 1.01B or 1.02A, use that firmware's package instead.

## Status on 1.01A

The earlier picker (v2) was confirmed working by its original owner on a
GM1.01A camera. Version 3 was run in an emulator against Canon's original
1.01A code: all 14 looks reached the colour pipeline, restoring and cancelling
worked. Version 3.6 uses the same checks and the same write path, with a
changed autostart flow, and has not yet been tried on a real 1.01A camera.
Please report how it goes.

Before changing anything, the picker checks the camera model, the CHDK build,
the Canon firmware version, 18 pieces of Canon firmware code and the original
colour table. If anything doesn't match, it stops with an error and changes
nothing.

## What's in this package

```
SD_CARD/CHDK/SCRIPTS/LUTPICK.LUA   the picker
SD_CARD/CHDK/LUTS/                 14 looks (.BIN)
SD_CARD/CHDK/DATA/IX70ORIG.BIN     Canon's original colour table (don't delete)
FIRMWARE_CHECK/vers.req            empty file for checking the firmware version
```

The release zip also contains `LOOK_CREDITS`, the optional desktop conversion
`tools` and the `LICENSE`.

## 1. Check your firmware

1. Copy `FIRMWARE_CHECK/vers.req` to the top level of the SD card (not inside a
   folder).
2. Start the camera in playback. Hold **FUNC./SET** and press **DISP.**
3. The screen should show **Firmware Ver GM1.01A**.

If it shows a different version, stop and download the package for that
version. If the screen does not appear, see https://chdk.fandom.com/wiki/SD1000
rather than guessing.

## 2. Install CHDK for 1.01A

This package contains the picker and looks, not CHDK itself. If CHDK for
1.01A already runs on your camera, skip to step 3.

1. Go to the official CHDK autobuild page: https://mighty-hoernsche.de/
2. Find **ixus70_sd1000** (Digital IXUS70), firmware **1.01A**, and download the
   **Complete** zip. At the time of writing that is
   `ixus70_sd1000-101a-1.6.1-6355-full.zip`:
   https://mighty-hoernsche.de/bins/ixus70_sd1000-101a-1.6.1-6355-full.zip
   (A newer build number is fine; keep the `ixus70_sd1000-101a` part.)
3. Back up the card. With its lock slider **unlocked**, copy everything inside
   the CHDK zip to the top level of the card. The card must then contain
   `DISKBOOT.BIN`, `PS.FIR` and a `CHDK` folder at its top level.
4. Put the card in the camera. With the camera off, turn it on directly in
   playback. Press **MENU**, choose **Firm Update...**, then **OK**. The CHDK
   logo appears. This starts CHDK in RAM; it does not install Canon firmware.

Use the 101a build. A build for another firmware version won't run, and the
picker refuses to work with it.

Card setup guide: https://chdk.fandom.com/wiki/Prepare_your_SD_card
Mac instructions: https://chdk.fandom.com/wiki/FAQ/Mac
CHDK manual: https://chdk.fandom.com/wiki/CHDK_1.5_User_Manual

## 3. Install the picker

Open `SD_CARD` and copy the `CHDK` folder onto the top level of the card,
merging it with the `CHDK` folder that's already there. Your existing CHDK
files and photos stay as they are. Afterwards the card should have:

```
CHDK/SCRIPTS/LUTPICK.LUA
CHDK/DATA/IX70ORIG.BIN
CHDK/LUTS/   (14 .BIN looks)
```

## 4. Pick a look

1. Start CHDK (Firm Update in playback, or autoboot).
2. Switch to normal still-photo mode. Turn Canon **My Colors OFF**: the picker
   replaces that colour slot. Avoid movie mode, Color Accent, Color Swap and
   special scene modes.
3. Briefly press **PRINT/SHARE** (the printer button). `<ALT>` appears.
4. Press **FUNC./SET** > **Load Script from File...** > **LUTPICK.LUA**.
5. Press **MENU** to close the menus, then fully press the shutter once. This
   opens the picker; it doesn't take a photo.
6. Use **UP/DOWN** to choose and **FUNC./SET** to apply. **MENU** cancels.
   The list scrolls: there are 15 choices including Original Canon.
7. It shows the confirmation and leaves `<ALT>` after 2 seconds. Shoot normally.

To change looks, enter `<ALT>` and press the shutter again.

## 5. Optional: start everything automatically

There are two separate settings.

**A. Boot CHDK automatically.** Copying files alone does not make a card
bootable.

- 2 GB card or smaller: format it FAT16, copy CHDK, start CHDK manually, then
  in the CHDK menu use **Miscellaneous stuff > SD Card > Make Card Bootable**.
  Power off, slide the card's switch to **LOCK** and turn on again. CHDK
  starts without Firm Update and still saves photos normally.
- Larger cards: this 2007 camera can't boot CHDK from a single FAT32
  partition. The usual layout is a small FAT16 first partition for booting and
  a large FAT32 second partition for photos and the CHDK folder. That means
  repartitioning the card, so back it up first and follow
  https://chdk.fandom.com/wiki/Prepare_your_SD_card for your computer.
  Until then, start CHDK manually with Firm Update.

**B. Reapply your last look at every start.**

1. Pick a look once as in step 4.
2. In `<ALT>`, press **FUNC./SET** and set **Autostart** to **On** with
   LUTPICK.LUA still loaded.

From then on the picker silently reapplies your last look each time CHDK starts:

- If the camera starts in shooting mode, the look loads in about a second.
- If it starts in playback, the picker waits in the background. It doesn't
  extend the lens or switch modes. The look loads as soon as you switch to
  shooting.
- Pressing the shutter half or fully while it loads doesn't cancel it. The
  colour table is never changed while a photo is being taken.

A manual run (step 4) still opens the chooser.

## Looks included

Fujifilm (converted from Fujifilm's official F-Log2 LUTs):
Acros, Astia, Classic Chrome, Classic Negative, Eterna, Eterna Bleach Bypass,
Pro Neg Std, Provia, Reala Ace, Velvia

Custom: Classic Negative 400, Classic Negative Soft, Portra 400 Pastel,
Kodak Gold 200

Plus **Original Canon** to go back to the normal colours.

These are approximations made for this camera. They aren't identical to a
Fujifilm camera or real film. There's no grain effect.

### Adding or removing looks

Looks live in `CHDK/LUTS`. Delete a `.BIN` to remove it from the menu. To add
one, copy a compatible 2916-byte native table there, with at most eight
letters/numbers before `.BIN` (for example `MYLOOK.BIN`). A renamed `.cube` file
won't work; use the desktop tools in `tools` to convert one. If your remembered
look is removed, autostart falls back to Original Canon.

## If something goes wrong

- **Wrong Canon firmware / Wrong firmware build**: the CHDK build doesn't match
  the camera. Check step 1 and use the 101a CHDK build.
- **Wrong camera**: this only works on the IXUS 70 / SD1000 / IXY DIGITAL 10.
- **Firmware code mismatch** or **Unrecognised RAM table**: the picker found
  something it didn't expect and stopped without changing anything. Restart
  the camera. If it keeps happening, open an issue with a photo of the screen.
- **Colour table not ready / Switch to still shooting mode**: switch to
  still-photo mode and try again.
- **LUT file missing/invalid** or **Original table missing/invalid**: copy the
  `CHDK` folder from this package again.
- **Want the normal colours back?** Choose Original Canon, or restart the
  camera with Script Autostart off.
- **Camera freezes**: take the battery out for a few seconds.
- Photos you've already taken keep the look they were shot with.

## Credits and licences

- CHDK: https://chdk.fandom.com (GPL). Not included; download it from the
  official autobuild.
- Picker script and tools by Refty: GPL-2.0, see `LICENSE`.
- Looks: see `LOOK_CREDITS`. Portra 400 Pastel and Kodak Gold 200 are adapted
  from CC BY-SA 4.0 sources. Fujifilm source:
  https://www.fujifilm-x.com/global/support/download/lut/
- This package is an independent experimental addition; it is not an official
  Fujifilm product. Not affiliated with Canon, Fujifilm or Kodak.
