# Changelog

## 3.6 (December 2026)

- One script for firmware 1.00C, 1.01A, 1.01B and 1.02A. It picks the right
  set of firmware code checks for the CHDK build it runs on.
- Script Autostart works on 1.00C (earlier ports refused it).
- Autostart reapplies the last look quickly, without scanning the looks folder.
- Starting in playback no longer extends the lens or forces shooting mode; the
  picker waits in the background and applies the look when you switch to
  shooting.
- Half or full shutter presses no longer cancel loading. The colour table is
  never changed while a photo is being taken.
- Every write is read back; on a mismatch the previous table is restored.

## 3.1 (November 2026)

- 1.02A port, emulator-validated for 1.01A, 1.01B and 1.02A.
- Added Classic Negative 400, Classic Negative Soft, Portra 400 Pastel and
  Kodak Gold 200.

## 2 (October 2026)

- First shared release for 1.01A/1.01B with ten Fujifilm-based looks.
- Removed the unavailable `math.floor`; short look filenames.
