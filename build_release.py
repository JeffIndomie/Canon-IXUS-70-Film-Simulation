#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
# Part of the IXUS 70 CHDK LUT Picker by Refty. See LICENSE.
"""Build one self-contained release zip per firmware into dist/.

Usage:  python3 build_release.py
Each zip holds the firmware package plus LOOK_CREDITS, tools and LICENSE.
"""
import hashlib
import zipfile
from pathlib import Path

VERSION = "3.6"
ROOT = Path(__file__).resolve().parent
SHARED = ["LICENSE", "CHANGELOG.md", "LOOK_CREDITS", "tools"]


def add(zf, path, arc):
    if path.is_dir():
        for p in sorted(path.rglob("*")):
            if p.is_file() and "__pycache__" not in p.parts:
                zf.write(p, f"{arc}/{p.relative_to(path).as_posix()}")
    else:
        zf.write(path, arc)


def main():
    dist = ROOT / "dist"
    dist.mkdir(exist_ok=True)
    for pkg in sorted(ROOT.glob("firmware-*")):
        fw = pkg.name.split("-", 1)[1]
        top = f"IXUS70-LUT-Picker-v{VERSION}-fw{fw}"
        out = dist / f"{top}.zip"
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as zf:
            add(zf, pkg, top)
            for name in SHARED:
                add(zf, ROOT / name, f"{top}/{name}")
        digest = hashlib.sha256(out.read_bytes()).hexdigest()
        print(f"{out.name}  sha256 {digest}")


if __name__ == "__main__":
    main()
