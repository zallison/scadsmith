#!/usr/bin/env python3
"""Manifold + sanity check for STL (binary or ASCII). No third-party deps."""
import struct, sys
from collections import defaultdict

def parse(path):
    with open(path, "rb") as f:
        data = f.read()
    tris = []
    if data[:5] == b"solid" and b"facet" in data[:2048]:
        verts = []
        for line in data.decode("ascii", "ignore").splitlines():
            line = line.strip()
            if line.startswith("vertex"):
                verts.append(tuple(round(float(x), 4) for x in line.split()[1:4]))
            elif line.startswith("endfacet"):
                if len(verts) == 3:
                    tris.append(tuple(verts))
                verts = []
    else:
        n = struct.unpack("<I", data[80:84])[0]
        for i in range(n):
            off = 84 + i * 50
            tris.append(tuple(
                tuple(round(v, 4) for v in struct.unpack("<3f", data[off+12+j*12:off+24+j*12]))
                for j in range(3)))
    return tris

def check(path):
    tris = parse(path)
    edges = defaultdict(int)
    verts = set()
    signed_vol = 0.0
    mn = [1e9]*3; mx = [-1e9]*3
    degenerate = 0
    for a, b, c in tris:
        for v in (a, b, c):
            verts.add(v)
            for k in range(3):
                mn[k] = min(mn[k], v[k]); mx[k] = max(mx[k], v[k])
        signed_vol += (a[0]*(b[1]*c[2]-c[1]*b[2]) - b[0]*(a[1]*c[2]-c[1]*a[2])
                       + c[0]*(a[1]*b[2]-b[1]*a[2])) / 6.0
        if a == b or b == c or a == c:
            degenerate += 1
        for u, v in ((a, b), (b, c), (c, a)):
            edges[tuple(sorted((u, v)))] += 1
    bad = [e for e, cnt in edges.items() if cnt != 2]
    print(f"{path}")
    print(f"  triangles      : {len(tris)}")
    print(f"  vertices       : {len(verts)}")
    print(f"  edges          : {len(edges)} (non-manifold edges: {len(bad)})")
    print(f"  degenerate tris: {degenerate}")
    print(f"  volume         : {signed_vol/1000:.1f} cm^3")
    print(f"  bbox size      : {mx[0]-mn[0]:.1f} x {mx[1]-mn[1]:.1f} x {mx[2]-mn[2]:.1f} mm")
    print(f"  bbox min/max   : {[round(v,1) for v in mn]} / {[round(v,1) for v in mx]}")
    ok = not bad and degenerate == 0 and signed_vol > 0
    print("  RESULT         :", "MANIFOLD OK" if ok else "PROBLEM")
    return ok

if __name__ == "__main__":
    sys.exit(0 if all(check(p) for p in sys.argv[1:]) else 1)