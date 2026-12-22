#!/usr/bin/env python3
"""Checks on ASCII STL files exported by OpenSCAD.

  python3 tools/stl_check.py vol    a.stl [b.stl ...]   triangles, signed volume (mm^3), bounding box
  python3 tools/stl_check.py bodies a.stl [--list]      number of separate bodies (print-in-place pieces)

Bodies are counted by joining triangles that share a vertex (coordinates rounded to 1e-4 mm).
With --list, each body's vertex count and bounding box is printed, smallest first, which is how
loose slivers are found.
"""
import re
import sys


def read_vertices(path):
    text = open(path).read()
    return [tuple(float(x) for x in m) for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", text)]


def volume(path):
    vs = read_vertices(path)
    if not vs:
        print(f"{path}: empty (no triangles)")
        return
    vol = 0.0
    for i in range(0, len(vs), 3):
        a, b, c = vs[i:i + 3]
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    mn = [round(min(p[k] for p in vs), 2) for k in range(3)]
    mx = [round(max(p[k] for p in vs), 2) for k in range(3)]
    print(f"{path.split('/')[-1]:24s} tris={len(vs)//3:7d} vol={vol:11.1f} bbox={mn}..{mx}")


def bodies(path, listing=False):
    vs = [tuple(round(x, 4) for x in v) for v in read_vertices(path)]
    parent = {}

    def find(x):
        parent.setdefault(x, x)
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    for i in range(0, len(vs), 3):
        a, b, c = vs[i:i + 3]
        parent[find(b)] = find(a)
        parent[find(c)] = find(a)
    groups = {}
    for v in vs:
        groups.setdefault(find(v), []).append(v)
    print(f"{path.split('/')[-1]}: {len(groups)} bodies")
    if listing:
        for pts in sorted(groups.values(), key=len):
            xs, ys, zs = zip(*pts)
            print(f"  {len(pts):7d} verts  [{min(xs):.2f}, {min(ys):.2f}, {min(zs):.2f}]..[{max(xs):.2f}, {max(ys):.2f}, {max(zs):.2f}]")


if __name__ == "__main__":
    if len(sys.argv) < 3 or sys.argv[1] not in ("vol", "bodies"):
        print(__doc__)
        sys.exit(1)
    if sys.argv[1] == "vol":
        for f in sys.argv[2:]:
            volume(f)
    else:
        bodies(sys.argv[2], "--list" in sys.argv[3:])
