#!/usr/bin/env python3
"""Render snowflakes for many names and check that each one prints as a single piece.

  python3 tools/check_names.py                 # built-in list of test names
  python3 tools/check_names.py Anna Ben "Mrs. Claus"
  python3 tools/check_names.py --random 50     # 50 random seeds (seed_override)

Each result line: name, seed, number of separate bodies (must be 1), size of the bounding box.
"""
import os
import random
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(os.path.dirname(HERE), "snowflake.scad")
OPENSCAD = os.environ.get("OPENSCAD", "openscad")
sys.path.insert(0, HERE)
from stl_check import read_vertices  # noqa: E402


def count_bodies(vs):
    vs = [tuple(round(x, 4) for x in v) for v in vs]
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
    return len({find(v) for v in vs})

NAMES = ["Snowflake", "Anna", "Ben", "Clara", "David", "Emma", "Felix", "Greta", "Hugo", "Ida",
         "Jonas", "Klara", "Lena", "Max", "Noah", "Olivia", "Paul", "Quinn", "Rosa", "Sam",
         "Tom", "Ula", "Vera", "Will", "Xaver", "Yara", "Zoe", "Oma", "Opa", "Merry Christmas",
         "2026", "a", "A", "aa", "José", "Ægir"]


def run(args):
    label, defs = args
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "f.stl")
        r = subprocess.run([OPENSCAD, "--backend=manifold", "--export-format", "asciistl", "-o", out]
                           + [x for d in defs for x in ("-D", d)] + [SCAD], capture_output=True, text=True)
        m = re.search(r"seed (\d+)", r.stderr)
        if r.returncode or not os.path.exists(out):
            return label, m and m.group(1), None, None, r.stderr[-300:]
        pts = read_vertices(out)
        bbox = [max(p[i] for p in pts) - min(p[i] for p in pts) for i in range(3)]
        return label, m and m.group(1), count_bodies(pts), bbox, ""


def main():
    a = sys.argv[1:]
    if a[:1] == ["--random"]:
        n = int(a[1]) if len(a) > 1 else 30
        jobs = [(f"seed {s}", [f"seed_override={s}"]) for s in random.sample(range(1, 999999), n)]
    else:
        jobs = [(n, [f'name="{n}"']) for n in (a or NAMES)]
    bad = 0
    with ThreadPoolExecutor(max_workers=os.cpu_count()) as ex:
        for label, seed, bodies, bbox, err in ex.map(run, jobs):
            ok = bodies == 1
            bad += not ok
            size = "x".join(f"{v:.1f}" for v in bbox) if bbox else "-"
            print(f"{'ok ' if ok else 'BAD'} {label!r:20} seed {seed}  bodies {bodies}  size {size} {err}")
    print(f"{len(jobs) - bad}/{len(jobs)} single-piece")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
