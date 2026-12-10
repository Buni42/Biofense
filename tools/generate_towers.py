"""Generates the Biofense tower models (and the main tower) as MagicaVoxel .vox files.
Front = -y (same as the tank), up = +z. Run: python generate_towers.py ../Assets/Voxels
WARNING: re-running overwrites every .vox listed at the bottom, including hand edits made in MagicaVoxel.
To regenerate only some models, name them: python generate_towers.py ../Assets/Voxels main_tower main_tower_eye"""
import struct, math, sys

PALETTE = {  # index: (r, g, b)
    1: (236, 172, 38),   # yellow
    2: (176, 120, 22),   # yellow shade
    3: (158, 160, 166),  # light grey
    4: (108, 110, 118),  # mid grey
    5: (70, 72, 80),     # dark grey
    6: (34, 35, 40),     # near black
    7: (12, 12, 14),     # hole black
    8: (90, 235, 130),   # green glow
    9: (205, 55, 40),    # missile red
    10: (235, 235, 232), # white
    11: (190, 196, 206), # steel
    12: (52, 160, 90),   # green dark
    13: (20, 20, 24),    # tower black
    14: (44, 44, 52),    # black highlight
    15: (150, 255, 190), # green glow bright
}

class Model:
    def __init__(self, sx, sy, sz):
        self.size = (sx, sy, sz); self.v = {}
    def set(self, x, y, z, c):
        sx, sy, sz = self.size
        if 0 <= x < sx and 0 <= y < sy and 0 <= z < sz:
            if c: self.v[(x, y, z)] = c
            else: self.v.pop((x, y, z), None)
    def box(self, x0, x1, y0, y1, z0, z1, c):
        for x in range(x0, x1 + 1):
            for y in range(y0, y1 + 1):
                for z in range(z0, z1 + 1):
                    self.set(x, y, z, c)
    def save(self, path):
        sx, sy, sz = self.size
        xyzi = struct.pack('<I', len(self.v)) + b''.join(struct.pack('<BBBB', x, y, z, c) for (x, y, z), c in sorted(self.v.items()))
        rgba = b''
        for i in range(1, 257):
            r, g, b = PALETTE.get(i, (0, 0, 0))
            rgba += struct.pack('<BBBB', r, g, b, 255 if i in PALETTE else 0)
        def chunk(cid, content, kids=b''):
            return cid + struct.pack('<II', len(content), len(kids)) + content + kids
        kids = chunk(b'SIZE', struct.pack('<III', sx, sy, sz)) + chunk(b'XYZI', xyzi) + chunk(b'RGBA', rgba)
        open(path, 'wb').write(b'VOX ' + struct.pack('<I', 150) + chunk(b'MAIN', b'', kids))

S, C = 33, 16  # default footprint and center

def base(m):
    S, C = m.size[0], m.size[0] // 2
    # star-shaped foot plate
    for x in range(S):
        for y in range(S):
            dx, dy = x - C, y - C
            if abs(dx) + abs(dy) <= 17 and max(abs(dx), abs(dy)) <= 15:
                m.set(x, y, 0, 6)
            if abs(dx) + abs(dy) <= 14:
                m.box(x, x, y, y, 1, 2, 5)
    # four armour lobes on +-x / +-y
    for ax, ay in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
        for r in range(5, 16):
            for p in range(-5, 6):
                if abs(p) > 5 - max(0, r - 12):   # taper the tips
                    continue
                h = 5 if r <= 9 else 4 if r <= 12 else 3
                x, y = C + ax * r + ay * p, C + ay * r + ax * p
                m.box(x, x, y, y, 1, h - 1, 4)
                edge = abs(p) == 5 - max(0, r - 12)
                top = 2 if edge else 1
                if r - 8 == abs(p) and r >= 8:  # chevron pointing outward
                    top = 6
                m.set(x, y, h, top)
                if edge:
                    m.set(x, y, h - 1, 2)
            # bolt on the tip
        tx, ty = C + ax * 15, C + ay * 15
        m.set(tx, ty, 3, 11)
    # central ring housing
    for x in range(S):
        for y in range(S):
            d = math.hypot(x - C, y - C)
            if d <= 7.5:
                m.box(x, x, y, y, 1, 5, 4 if d > 6.2 else 5)
                m.set(x, y, 6, 3 if d > 6.2 else (7 if d <= 5.2 else 6))

def pivot(m, r=3.2, z0=6, z1=9):
    S, C = m.size[0], m.size[0] // 2
    for x in range(S):
        for y in range(S):
            if math.hypot(x - C, y - C) <= r:
                m.box(x, x, y, y, z0, z1, 5)

def missile():
    m = Model(S, S, 19)
    base(m); pivot(m)
    # center block between the pods
    m.box(12, 20, 12, 22, 10, 14, 4)
    m.box(13, 19, 13, 21, 15, 15, 11)
    m.box(14, 18, 11, 11, 11, 13, 6)          # front sensor slot
    m.set(16, 10, 12, 8)                      # sensor light
    for x0 in (4, 21):                        # left / right pod, 8 wide
        x1 = x0 + 7
        m.box(x0, x1, 9, 22, 9, 17, 1)        # yellow casing
        m.box(x0, x1, 9, 22, 9, 9, 2)         # shaded underside
        m.box(x0, x1, 22, 22, 10, 16, 4)      # back plate
        for x in (x0, x1):                    # black stripe on the sides
            m.box(x, x, 12, 20, 13, 13, 6)
        m.box(x0 + 1, x1 - 1, 12, 20, 17, 17, 2)  # top panel line
        m.box(x0, x1, 9, 9, 10, 16, 5)        # front face
        m.box(x0, x1, 9, 9, 17, 17, 0)        # bevel the top front edge
        m.box(x0, x1, 10, 10, 17, 17, 2)
        m.box(x0, x0, 9, 9, 10, 16, 4); m.box(x1, x1, 9, 9, 10, 16, 4)  # grey side frame
        for tx in (x0 + 1, x0 + 5):           # 2 x 2 missile tubes, 2 x 2 voxels each
            for tz in (10, 14):
                m.box(tx, tx + 1, 9, 9, tz, tz + 1, 7)
                m.box(tx, tx + 1, 10, 10, tz, tz + 1, 9)   # red warheads inside
                m.set(tx, 10, tz + 1, 10)
    # arms joining pods and body
    m.box(12, 12, 14, 19, 12, 13, 5); m.box(20, 20, 14, 19, 12, 13, 5)
    return m

def rail():
    S, C = 41, 20
    m = Model(S, S, 21)
    base(m); pivot(m)
    o = C - 16                                # shift the 33-wide design to the new center
    m.box(13 + o, 19 + o, 13 + o, 22 + o, 10, 12, 4)          # gun mount
    m.box(12 + o, 20 + o, 9 + o, 25 + o, 13, 17, 1)           # yellow housing
    m.box(12 + o, 20 + o, 9 + o, 25 + o, 13, 13, 2)           # shaded bottom row
    m.box(12 + o, 20 + o, 9 + o, 9 + o, 17, 17, 0)            # chamfer front top edge
    m.box(15 + o, 17 + o, 10 + o, 24 + o, 18, 18, 11)         # steel top rail cover
    m.box(12 + o, 20 + o, 25 + o, 25 + o, 14, 16, 4)          # back plate
    for x in (12 + o, 20 + o):                                # side vents + green coil light
        for y in range(11 + o, 20 + o, 3):
            m.set(x, y, 15, 6)
        m.box(x, x, 21 + o, 23 + o, 15, 15, 8)
    front = 9 + o                                             # housing front (y)
    for y in range(0, front):
        lift = (front - y) // 5                               # barrel rises 1 voxel every 5
        for rx in (13 + o, 18 + o):
            m.box(rx, rx + 1, y, y, 14 + lift, 15 + lift, 6)
            m.set(rx, y, 15 + lift, 11 if y % 3 else 5)       # ribbed top
            m.set(rx + 1, y, 15 + lift, 11 if y % 3 else 5)
        m.box(15 + o, 17 + o, y, y, 14 + lift, 14 + lift, 12 if y % 2 else 8)   # energy between the rails
    for rx in (13 + o, 18 + o):                               # muzzle tips
        lift = front // 5
        m.box(rx, rx + 1, 0, 0, 14 + lift, 15 + lift, 11)
    m.box(14 + o, 18 + o, front, front, 14, 16, 5)            # housing front plate
    return m

def disc(m, cx, cy, r, z0, z1, c, inner=-1.0):
    for x in range(m.size[0]):
        for y in range(m.size[1]):
            d = math.hypot(x - cx, y - cy)
            if inner < d <= r:
                m.box(x, x, y, y, z0, z1, c)

def turret():
    m = Model(S, S, 18)
    base(m); pivot(m)
    m.box(12, 20, 12, 21, 10, 14, 1)          # yellow head
    m.box(12, 20, 12, 21, 10, 10, 2)
    m.box(13, 19, 13, 20, 15, 15, 3)          # grey top plate
    m.box(14, 18, 14, 15, 16, 16, 11)         # sight block
    m.set(16, 13, 16, 8)                      # green sight light
    m.box(12, 20, 21, 21, 11, 13, 4)          # back plate
    for x in (12, 20):                        # black side stripe
        m.box(x, x, 14, 19, 12, 12, 6)
    m.box(14, 18, 11, 11, 11, 13, 5)          # barrel collar
    for y in range(1, 11):                    # heavy barrel
        m.box(15, 17, y, y, 11, 13, 6)
        m.box(16, 16, y, y, 13, 13, 11 if y % 3 else 5)
    m.box(15, 17, 1, 1, 11, 13, 11)           # muzzle
    m.set(16, 1, 12, 7)
    return m

def shotgun():
    m = Model(S, S, 17)
    base(m); pivot(m)
    m.box(10, 22, 13, 21, 10, 13, 1)          # wide yellow head
    m.box(10, 22, 13, 21, 10, 10, 2)
    m.box(11, 21, 14, 20, 14, 14, 3)
    m.box(10, 22, 21, 21, 11, 12, 4)
    for x in (10, 22):
        m.box(x, x, 15, 19, 12, 12, 6)
    m.box(11, 21, 12, 12, 11, 13, 5)          # front plate
    # three short barrels fanning out
    for dx in (-1, 0, 1):
        for i in range(7):
            y = 11 - i
            x = 16 + dx * (3 + i // 2)
            m.box(x - 1, x, y, y, 11, 12, 6)
            m.box(x - 1, x, y, y, 12, 12, 11 if i % 2 else 5)
        x = 16 + dx * (3 + 6 // 2)
        m.box(x - 1, x, 5, 5, 11, 12, 11)     # muzzles
        m.set(x - 1, 5, 11, 7)
    return m

def tesla():
    m = Model(S, S, 30)
    base(m); pivot(m, r=3.2, z0=6, z1=7)
    disc(m, C, C, 2.2, 8, 22, 8)              # glowing core
    for z0 in range(8, 22, 4):                # coils: yellow ring, then dark winding
        disc(m, C, C, 5.3, z0, z0, 1, inner=2.2)
        disc(m, C, C, 5.3, z0 + 1, z0 + 1, 2, inner=2.2)
        disc(m, C, C, 4.3, z0 + 2, z0 + 2, 6, inner=2.2)
        disc(m, C, C, 5.3, z0 + 3, z0 + 3, 8, inner=2.2)   # glowing band
    disc(m, C, C, 4.6, 22, 23, 5)             # top cap
    disc(m, C, C, 2.0, 24, 25, 15)            # glowing orb
    for k in range(3):                        # three prongs with green tips
        a = k * math.tau / 3 + math.pi / 2
        px, py = round(C + 4 * math.cos(a)), round(C + 4 * math.sin(a))
        m.box(px, px, py, py, 24, 27, 11)
        m.set(px, py, 28, 8)
    return m

def maintower():
    """Main tower body. Footprint = diamond of radius 32 voxels: at scale 4 with
    ground_squash 0.5 that is a 256x128 iso diamond. The eye on top is a separate model."""
    S2, c = 65, 32
    m = Model(S2, S2, 88)
    def diamond(r, z0, z1, col):
        for x in range(S2):
            for y in range(S2):
                if abs(x - c) + abs(y - c) <= r:
                    m.box(x, x, y, y, z0, z1, col)
    def octagon(r, z0, z1, col):
        for x in range(S2):
            for y in range(S2):
                dx, dy = abs(x - c), abs(y - c)
                if max(dx, dy) <= r and dx + dy <= r * 1.42:
                    m.box(x, x, y, y, z0, z1, col)
    diamond(32, 0, 0, 6)                      # plinth
    diamond(31, 1, 1, 5)
    diamond(29, 2, 3, 6)
    for ax, ay in [(1, 0), (-1, 0), (0, 1), (0, -1)]:     # yellow hazard stripes on the 4 corners
        for k in range(22, 30):
            for p in range(-4, 5):
                x, y = c + ax * k + ay * p, c + ay * k + ax * p
                if abs(x - c) + abs(y - c) <= 29 and ((k + p) // 2) % 2 == 0:
                    m.box(x, x, y, y, 3, 3, 1)
    diamond(25, 4, 5, 14)
    top = 64
    for z in range(6, top):                   # black shaft, tapering
        r = round(17 - 6 * (z - 6) / (top - 6))
        octagon(r, z, z, 13)
        if z % 12 == 0:                       # dark grey bands
            octagon(r + 1, z, z, 5)
        if z % 12 in (3, 4, 5, 6, 7, 8):      # green window slits on 4 faces
            for ax, ay in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
                m.set(c + ax * r, c + ay * r, z, 8)
    for ax, ay in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:   # buttress fins on the diagonals
        for z in range(6, 34):
            r = round(17 - 6 * (z - 6) / (top - 6))
            k0 = int(r * 0.71)
            length = round(9 * (34 - z) / 28)
            for k in range(k0, k0 + length + 1):
                m.set(c + ax * k, c + ay * k, z, 1 if z == 33 - round(28 * (k - k0) / 9) else 14)
    octagon(14, top, top + 1, 5)              # collar
    octagon(14, top + 2, top + 3, 14)
    for a in range(0, 360, 30):               # ring of green lights
        x, y = round(c + 14 * math.cos(math.radians(a))), round(c + 14 * math.sin(math.radians(a)))
        m.set(x, y, top + 2, 15)
    octagon(6, top + 4, top + 4, 5)           # seat of the eye
    # three claws holding the eye: back (-y, away from the camera) and both sides.
    # The front (+y, towards the camera) stays open so the eye is visible.
    er, ez = 12, 68 + 12                      # eye radius and centre height (eye bottom = layer 68)
    for ax, ay in [(0, -1), (1, 0), (-1, 0)]:
        for z in range(top + 2, ez + 9):
            h = max(0.0, er * er - (ez - z) ** 2)
            d = round(max(math.sqrt(h) + 1.5, 7))
            col = 15 if z >= ez + 7 else (1 if z == ez else 14)
            for t in (-1, 0, 1):
                for e in (0, 1):
                    m.set(c + ax * (d + e) + ay * t, c + ay * (d + e) + ax * t, z, col)
    return m

def maintower_eye():
    """Spinning eye that sits on top of the main tower. Front (iris) = -y."""
    E, r = 25, 12
    c = E // 2
    m = Model(E, E, E)
    veins = [(-0.55, 0.35), (-0.4, -0.5), (0.5, 0.45), (0.6, -0.3), (-0.75, 0.05), (0.8, 0.1)]
    for x in range(E):
        for y in range(E):
            for z in range(E):
                dx, dy, dz = x - c, y - c, z - c
                d = math.sqrt(dx * dx + dy * dy + dz * dz)
                if d > r + 0.3:
                    continue
                front = -dy / max(d, 0.001)       # 1 = looking straight out of the front
                if dy > 3:                         # armoured back half
                    col = 1 if abs(dy - 4) < 0.6 else (14 if dz > 0 else 6)
                elif abs(dx) <= 1 and abs(dz) <= 7 and front > 0.78:
                    col = 7                        # slit pupil
                elif front > 0.86:
                    col = 15                       # bright inner iris
                elif front > 0.74:
                    col = 8                        # iris
                elif front > 0.68:
                    col = 12                       # iris rim
                else:
                    col = 10 if dz > -4 else 11    # sclera, darker underside
                    for vx, vz in veins:           # a few red veins running towards the iris
                        if abs(dx / r - vx * (1 - front)) < 0.07 and abs(dz / r - vz * (1 - front)) < 0.07 and dy < 0:
                            col = 9
                m.set(x, y, z, col)
    return m

if __name__ == '__main__':
    out = sys.argv[1]
    only = set(sys.argv[2:])                  # optional: names to (re)generate, e.g. main_tower main_tower_eye
    for name, fn in [('tower_missile', missile), ('tower_rail', rail), ('tower_turret', turret),
                     ('tower_shotgun', shotgun), ('tower_tesla', tesla), ('main_tower', maintower),
                     ('main_tower_eye', maintower_eye)]:
        if only and name not in only:
            continue
        mdl = fn(); mdl.save(f'{out}/{name}.vox')
        print(name, mdl.size, len(mdl.v), 'voxels')
