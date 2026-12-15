#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
# Part of the IXUS 70 CHDK LUT Picker by Refty. See LICENSE.
"""Experimental RGB .cube -> IXUS70 native 9^3 table compiler.

The table's RGB axes and Y/chroma interpretation are inferred offline.
The input transfer function at this hardware stage remains unverified.
Supply an RGB-to-RGB LUT prepared for that stage; Fujifilm log LUTs need
an appropriate input conversion first. This tool does not perform that conversion.
"""
import argparse,itertools,math,shlex,struct
from pathlib import Path

def load_cube(path):
    n=None;lo=(0.,)*3;hi=(1.,)*3;rows=[]
    for lineno,line in enumerate(Path(path).read_text(encoding='utf-8-sig').splitlines(),1):
        tokens=shlex.split(line,comments=True)
        if not tokens:continue
        key=tokens[0]
        if key=='TITLE':continue
        if key=='LUT_3D_SIZE':
            if n is not None or len(tokens)!=2:raise ValueError('Invalid LUT_3D_SIZE')
            n=int(tokens[1])
            if not 2<=n<=129:raise ValueError('Unsupported cube size')
        elif key in ('DOMAIN_MIN','DOMAIN_MAX'):
            if len(tokens)!=4:raise ValueError('Invalid domain')
            value=tuple(map(float,tokens[1:]))
            if key=='DOMAIN_MIN':lo=value
            else:hi=value
        else:
            if len(tokens)!=3:raise ValueError(f'Unsupported directive or row at line {lineno}')
            rows.append(tuple(map(float,tokens)))
    if n is None or len(rows)!=n**3:raise ValueError('Expected exactly N^3 colour entries')
    if not all(math.isfinite(v) for row in rows for v in row):raise ValueError('Nonfinite LUT value')
    if not all(math.isfinite(a) and math.isfinite(b) and b>a for a,b in zip(lo,hi)):raise ValueError('Invalid domain bounds')
    return n,rows,lo,hi

def interpolate(rows,n,rgb):
    coord=[max(0.,min(1.,v))*(n-1) for v in rgb]
    low=[min(int(v),n-2) for v in coord];fraction=[v-a for v,a in zip(coord,low)]
    result=[0.,0.,0.]
    for corner in itertools.product((0,1),repeat=3):
        ix=[low[k]+corner[k] for k in range(3)]
        weight=math.prod(fraction[k] if corner[k] else 1-fraction[k] for k in range(3))
        row=rows[ix[0]+n*ix[1]+n*n*ix[2]]
        for k in range(3):result[k]+=weight*row[k]
    return tuple(result)

def unpack_native(data):
    if len(data)!=2916:raise ValueError('Native table must be 2916 bytes')
    def signed10(v):return v-1024 if v&512 else v
    result=[]
    for (v,) in struct.iter_unpack('<I',data):
        if v>>30:raise ValueError('Unexpected high bits in native table')
        result.append((signed10(v&1023),signed10((v>>10)&1023),(v>>20)&1023))
    return result

def compile_cube(path,neutral):
    n,rows,lo,hi=load_cube(path);native=unpack_native(neutral);output=[]
    for blue in range(9):
        for green in range(9):
            for red in range(9):
                rgb=(red/8,green/8,blue/8)
                lookup=tuple((v-a)/(b-a) for v,a,b in zip(rgb,lo,hi))
                transformed=interpolate(rows,n,lookup)
                if any(v < -1e-6 or v > 1+1e-6 for v in transformed):
                    raise ValueError('LUT output exceeds [0,1]; prepare gamut/tone mapping first')
                packed=interpolate(native,9,transformed)
                c0=max(-512,min(511,round(packed[0])))
                c1=max(-512,min(511,round(packed[1])))
                y=max(0,min(1023,round(packed[2])))
                output.append((c0&1023)|((c1&1023)<<10)|(y<<20))
    return struct.pack('<729I',*output)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('cube',type=Path)
    p.add_argument('output',type=Path)
    p.add_argument('--neutral',type=Path,default=Path(__file__).with_name('IX70ORIG.BIN'))
    args=p.parse_args()
    data=compile_cube(args.cube,args.neutral.read_bytes())
    args.output.write_bytes(data)
    print(f'Wrote {len(data)} bytes: experimental native LUT; colour space not hardware verified')
if __name__=='__main__':main()
