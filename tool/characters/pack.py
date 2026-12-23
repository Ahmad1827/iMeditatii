"""Packs the grids made by render.py into one small atlas per unit.

    python3 tool/characters/pack.py GRIDS assets/images/cast

Every frame is cut to what is drawn in it; cast.json keeps where it is in the atlas and
where its corner stands from the feet (the point of the ground under the figure).
"""
import json, os, sys, glob
from PIL import Image

SRC, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
WIDTH, PAD = 1024, 3
listing = os.path.join(OUT, 'cast.json')
cast = json.load(open(listing)) if os.path.exists(listing) else {}     # the units not rendered again stay
for path in sorted(glob.glob(os.path.join(SRC, '*.json'))):
    unit = os.path.basename(path)[:-5]
    info = json.load(open(path))
    grid = Image.open(path[:-5] + '.png').convert('RGBA')
    w, h = info['cell']
    frames = []
    for r, n in enumerate(info['rows']):
        for c in range(n):
            cell = grid.crop((c * w, r * h, c * w + w, r * h + h))
            box = cell.getchannel('A').point(lambda a: 255 if a > 6 else 0).getbbox()
            frames.append((r, c, cell.crop(box), box))
    # shelves, the tallest first
    spots, x, y, shelf = {}, PAD, PAD, 0
    for r, c, im, box in sorted(frames, key=lambda f: -f[2].height):
        if x + im.width + PAD > WIDTH:
            x, y, shelf = PAD, y + shelf + PAD, 0
        spots[r, c] = (x, y)
        x += im.width + PAD
        shelf = max(shelf, im.height)
    atlas = Image.new('RGBA', (WIDTH, y + shelf + PAD))
    rows = [[None] * n for n in info['rows']]
    for r, c, im, box in frames:
        sx, sy = spots[r, c]
        atlas.paste(im, (sx, sy))
        rows[r][c] = [sx, sy, im.width, im.height, round(box[0] - info['anchor'][0], 1), round(box[1] - info['anchor'][1], 1)]
    atlas.save(os.path.join(OUT, unit + '.webp'), quality=82, alpha_quality=88, method=6)
    cast[unit] = dict(px=info['px'], stride=info.get('stride', 0), rows=rows)
    print(unit, atlas.size, os.path.getsize(os.path.join(OUT, unit + '.webp')) // 1024, 'KB', 'stride', info.get('stride'))
cast = {u: cast[u] for u in sorted(cast)}
json.dump(cast, open(listing, 'w'), separators=(',', ':'))
print('cast.json', os.path.getsize(os.path.join(OUT, 'cast.json')) // 1024, 'KB')
