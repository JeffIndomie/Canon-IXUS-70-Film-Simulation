#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
# Part of the IXUS 70 CHDK LUT Picker by Refty. See LICENSE.
"""Create an UNCALIBRATED candidate from Fujifilm's official F-Log2 LUT.

Assumes the Canon hardware cube accepts sRGB-like encoded Rec.709 RGB.
This assumption has NOT been established for the IXUS70. This is a research
candidate, not a calibrated Fujifilm camera match. The bundled loader defaults
to an unchanged Canon table until the candidate is explicitly selected.
"""
import argparse,hashlib,json,math,struct
from pathlib import Path
from compile_lut import load_cube,interpolate,unpack_native

def linearize(x):return x/12.92 if x<=0.04045 else ((x+0.055)/1.055)**2.4

def flog2(x):
    return 8.799461*x+0.092864 if x<0.000889 else 0.245281*math.log10(5.555556*x+0.064829)+0.384316

def build(source,neutral):
    n,rows,lo,hi=load_cube(source)
    baseline=unpack_native(neutral);words=[]
    # Linear Rec.709/sRGB D65 -> BT.2020 (= Fujifilm F-Gamut).
    matrix=((0.6274038959,0.3292830384,0.0433130657),
            (0.0690972894,0.9195403951,0.0113623156),
            (0.0163914389,0.0880133079,0.8955952532))
    for b in range(9):
        for g in range(9):
            for r in range(9):
                # Assumption: encoded white is a 90% scene reflector.
                linear=tuple(0.9*linearize(v/8) for v in (r,g,b))
                wide=tuple(sum(a*x for a,x in zip(row,linear)) for row in matrix)
                log=tuple(flog2(v) for v in wide)
                coords=tuple((v-a)/(z-a) for v,a,z in zip(log,lo,hi))
                rgb=interpolate(rows,n,coords)
                # Output transfer function compatibility with native RGB also unverified.
                c0,c1,y=interpolate(baseline,9,rgb)
                c0=max(-512,min(511,round(c0)));c1=max(-512,min(511,round(c1)));y=max(0,min(1023,round(y)))
                words.append((c0&1023)|((c1&1023)<<10)|(y<<20))
    return struct.pack('<729I',*words)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('official_flog2_classic_negative_cube',type=Path)
    p.add_argument('--output',type=Path,default=Path(__file__).with_name('CLASSIC-NEG-EXPERIMENTAL.BIN'))
    a=p.parse_args();neutral=Path(__file__).with_name('IX70ORIG.BIN').read_bytes()
    data=build(a.official_flog2_classic_negative_cube,neutral);a.output.write_bytes(data)
    provenance={'official_source':'https://dl.fujifilm-x.com/support/lut/gfx-eterna-55-3d-lut-v110.zip','cube_file':a.official_flog2_classic_negative_cube.name,'cube_sha256':hashlib.sha256(a.official_flog2_classic_negative_cube.read_bytes()).hexdigest(),'output_sha256':hashlib.sha256(data).hexdigest(),'candidate_bytes':len(data),'assumptions':['Native hardware input behaves like sRGB-encoded Rec.709 D65 RGB','Encoded white corresponds to 90% scene reflection','Fuji LUT output can be used directly in the inferred Canon native RGB domain'],'confirmed_on_camera':False,'exact_classic_negative_match':False}
    a.output.with_suffix('.json').write_text(json.dumps(provenance,indent=2)+'\n')
    print('Created uncalibrated research candidate:',a.output)
if __name__=='__main__':main()
