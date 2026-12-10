"""Generates Biofense prop models (trees) as MagicaVoxel .vox files. Up = +z.
Run (from the tools folder): python generate_props.py ../Assets/Voxels   (overwrites the .vox files listed at the bottom)"""
import struct, math, sys, random

PALETTE = {
    1: (83, 42, 33),     # trunk
    2: (58, 28, 22),     # trunk shade
    3: (30, 92, 44),     # leaves dark
    4: (48, 132, 58),    # leaves mid
    5: (76, 172, 74),    # leaves light
    6: (120, 214, 100),  # leaves top
    7: (165, 240, 135),  # leaves highlight
}

class Model:
    def __init__(self, sx, sy, sz):
        self.size = (sx, sy, sz); self.v = {}
    def set(self, x, y, z, c):
        sx, sy, sz = self.size
        if 0 <= x < sx and 0 <= y < sy and 0 <= z < sz:
            self.v[(x, y, z)] = c
    def save(self, path):
        sx, sy, sz = self.size
        xyzi = struct.pack('<I', len(self.v)) + b''.join(struct.pack('<BBBB', x, y, z, c) for (x, y, z), c in sorted(self.v.items()))
        rgba = b''.join(struct.pack('<BBBB', *PALETTE.get(i, (0, 0, 0)), 255 if i in PALETTE else 0) for i in range(1, 257))
        def chunk(cid, content, kids=b''):
            return cid + struct.pack('<II', len(content), len(kids)) + content + kids
        kids = chunk(b'SIZE', struct.pack('<III', sx, sy, sz)) + chunk(b'XYZI', xyzi) + chunk(b'RGBA', rgba)
        open(path, 'wb').write(b'VOX ' + struct.pack('<I', 150) + chunk(b'MAIN', b'', kids))

def tree(seed=3):
    rnd = random.Random(seed)
    S, c = 17, 8
    m = Model(S, S, 34)
    # trunk 3 x 3 with a few root voxels
    for z in range(0, 14):
        for x in range(c - 1, c + 2):
            for y in range(c - 1, c + 2):
                edge = x != c or y != c
                m.set(x, y, z, 2 if (edge and rnd.random() < 0.35) else 1)
    for dx, dy in [(2, 0), (-2, 0), (0, 2), (0, -2)]:
        m.set(c + dx, c + dy, 0, 2)
    # blocky tiered crown: (z from, z to, half size)
    tiers = [(10, 15, 5), (15, 22, 7), (22, 27, 6), (27, 31, 4), (31, 34, 2)]
    for z0, z1, r in tiers:
        for z in range(z0, z1):
            t = (z - 10) / 24.0                     # 0 bottom .. 1 top of the crown
            for x in range(c - r, c + r + 1):
                for y in range(c - r, c + r + 1):
                    if abs(x - c) == r and abs(y - c) == r:
                        continue                    # cut the corners
                    shade = 3 if t < 0.2 else 4 if t < 0.5 else 5 if t < 0.8 else 6
                    if z == z1 - 1:
                        shade = min(7, shade + 1)   # lighter top of every tier
                    if rnd.random() < 0.18:
                        shade = max(3, min(7, shade + rnd.choice((-1, 1))))
                    m.set(x, y, z, shade)
    return m

if __name__ == '__main__':
    out = sys.argv[1]
    for name, fn in [('tree_green', tree)]:
        mdl = fn(); mdl.save(f'{out}/{name}.vox')
        print(name, mdl.size, len(mdl.v), 'voxels')
