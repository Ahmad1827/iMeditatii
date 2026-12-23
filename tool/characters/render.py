"""Renders the walking companies and the dragon of the landscape as sprite grids.

    blender -b --factory-startup -P tool/characters/render.py -- MODELS OUT [unit ...]

MODELS has the CC0 models (see tool/characters/README.md). All the frames of a unit are
frozen into meshes, laid side by side and rendered in ONE picture (OUT/<unit>.png), next
to OUT/<unit>.json (cells, anchor, how far a step goes). pack.py makes the final atlases.
"""
import bpy, sys, json, math, os
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index('--') + 1:]
MODELS, OUT, ONLY = args[0], args[1], args[2:]
SEAT = 0.34     # the saddle, behind the middle of the horse
STEPS = int(os.environ.get('STEPS', '16'))      # frames in a walking cycle (fewer for a quick look)
FALL = 8
DRAGON = {'Main': 'body', 'Wings': 'wing', 'Belly': 'belly', 'Claws': 'dark'}     # material of the model -> body, wing, belly, dark or a colour
NECK = (('Neck', -20), ('Head', -26))
ARM_R = ('upperarm.r', 'lowerarm.r', 'wrist.r', 'hand.r')
ARM_L = ('upperarm.l', 'lowerarm.l', 'wrist.l', 'hand.l')

UNITS = {
    'knight': dict(who='Knight', keep=['1H_Sword', 'Badge_Shield', 'Knight_Helmet', 'Knight_Cape']),
    'knight2': dict(who='Knight', keep=['2H_Sword', 'Knight_Helmet', 'Knight_Cape']),
    'viking': dict(who='Barbarian', keep=['1H_Axe', 'Barbarian_Round_Shield', 'Barbarian_Hat', 'Barbarian_Cape']),
    'viking2': dict(who='Barbarian', keep=['2H_Axe', 'Barbarian_Cape'], hue=0.45),
    'ranger': dict(who='Rogue_Hooded', keep=['Rogue_Cape'], hold='bow'),
    'ranger2': dict(who='Rogue_Hooded', keep=['Rogue_Cape'], hold='sword'),
    'wizard': dict(who='Mage', keep=['2H_Staff', 'Mage_Hat', 'Mage_Cape']),
    'wizard2': dict(who='Mage', keep=['1H_Wand', 'Spellbook_open', 'Mage_Hat', 'Mage_Cape'], hue=0.36),
    'knight_rider': dict(who='Knight', keep=['1H_Sword', 'Badge_Shield', 'Knight_Helmet', 'Knight_Cape'], horse='horse_white', cloth=(0.33, 0.045, 0.04)),
    'ranger_rider': dict(who='Rogue_Hooded', keep=['Rogue_Cape'], hold='bow', horse='horse_brown', cloth=(0.045, 0.19, 0.10)),
    'flag_knight': dict(flag=((0.36, 0.045, 0.04), (0.90, 0.84, 0.70))),
    'flag_viking': dict(flag=((0.09, 0.22, 0.42), (0.90, 0.84, 0.70))),
    'flag_ranger': dict(flag=((0.06, 0.32, 0.17), (0.85, 0.62, 0.20))),
    'flag_wizard': dict(flag=((0.24, 0.13, 0.46), (0.85, 0.62, 0.20))),
    'dragon_green': dict(dragon=dict(body=(0.05, 0.20, 0.14), wing=(0.26, 0.36, 0.13), belly=(0.62, 0.54, 0.30))),
    'dragon_red': dict(dragon=dict(body=(0.29, 0.045, 0.04), wing=(0.56, 0.22, 0.08), belly=(0.66, 0.52, 0.30))),
    'dragon_blue': dict(dragon=dict(body=(0.07, 0.11, 0.30), wing=(0.22, 0.25, 0.52), belly=(0.58, 0.58, 0.66))),
}

# What the rangers do with their arms: where the upper arm and the forearm point, for the
# arm with the weapon and for the other one, then where the weapon points. x is out from
# the body, -y ahead, z up. Elbows stay bent and no arm is ever raised straight ahead: from
# far away that is a salute, whatever is in the hand.
HOLD = {
    'bow': {
        'walk': ((0.35, -0.45, -0.82), (-0.10, -0.97, 0.20), (0.30, 0.10, -0.95), (-0.05, -0.55, -0.83), (0, -0.20, 0.98)),
        'point': ((0.15, -0.98, -0.10), (-0.10, -0.99, 0.02), (0.75, 0.62, 0.10), (-0.42, -0.88, 0.22), (0, -0.06, 1.0)),
        'cheer': ((0.55, -0.62, 0.05), (0.05, -0.30, 0.95), (0.70, 0.25, -0.65), (-0.75, -0.55, 0.30), (0, -0.22, 0.97)),
        'guard': ((0.25, -0.72, -0.62), (-0.10, -0.97, -0.10), (0.75, 0.50, -0.42), (-0.45, -0.85, 0.05), (0, -0.52, 0.85)),
    },
    'sword': {
        'walk': ((0.50, 0.00, -0.86), (0.05, -0.98, -0.02), (0.30, 0.10, -0.95), (-0.05, -0.55, -0.83), (0, -0.62, 0.78)),
        'point': ((0.45, -0.35, -0.82), (0.05, -0.98, 0.12), (0.55, 0.45, -0.70), (-0.20, -0.80, -0.30), (0, -0.97, 0.24)),
        'cheer': ((0.90, 0.05, 0.05), (0.18, -0.12, 0.97), (0.70, 0.25, -0.65), (-0.75, -0.55, 0.30), (0, -0.10, 1.0)),
        'guard': ((0.45, -0.55, -0.70), (-0.20, -0.95, 0.25), (0.45, -0.40, -0.80), (-0.55, -0.80, 0.25), (0, -0.28, 0.96)),
    },
}
# the hand of the weapon: the far one reaches out in front of the body, where a bow is
# seen whole and the near arm pulls the string; a sword is seen best in the near one
HAND = {'bow': ('r', 'l'), 'sword': ('l', 'r')}

EYE = Vector((0.86, -0.50, 0.16)).normalized()      # they go to the left and a little towards us
RIGHT = Vector((0, 0, 1)).cross(EYE).normalized()
UP = EYE.cross(RIGHT).normalized()


def pose(arm, action, frame):
    """The pose of an action at a frame, as the bones' own matrices."""
    arm.animation_data_create()
    for p in arm.pose.bones:        # what the action doesn't move must not stay from the last pose
        p.matrix_basis = Matrix()
    act = next(a for a in bpy.data.actions if a.name == action or a.name.startswith(action + '_' + arm.name))
    arm.animation_data.action = act
    if getattr(arm.animation_data, 'action_slot', 1) is None and len(act.slots):
        arm.animation_data.action_slot = act.slots[0]
    a, b = act.frame_range
    f = a + (b - a) * frame
    bpy.context.scene.frame_set(int(f), subframe=f - int(f))
    got = {p.name: p.matrix_basis.copy() for p in arm.pose.bones}
    arm.animation_data.action = None
    return got


def wear(arm, got):
    for p in arm.pose.bones:
        p.matrix_basis = got.get(p.name, Matrix())
    bpy.context.view_layer.update()


def load(name):
    before, acts = set(bpy.data.objects), set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + '.glb'))
    new = [o for o in bpy.data.objects if o not in before]
    for o in [o for o in new if o.name.startswith('Icosphere')]:
        new.remove(o)
        bpy.data.objects.remove(o)
    arm = next(o for o in new if o.type == 'ARMATURE')
    for t in list(arm.animation_data.nla_tracks) if arm.animation_data else []:
        arm.animation_data.nla_tracks.remove(t)
    return arm, [o for o in new if o.type == 'MESH']


def paint(meshes, hue=None, soft=0.9):
    """Matte, like the watercolour under them; optionally other colours for the clothes."""
    for m in {s.material for o in meshes for s in o.material_slots if s.material}:
        nt = m.node_tree
        b = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if not b:
            continue
        b.inputs['Roughness'].default_value = soft
        b.inputs['Metallic'].default_value = 0
        for l in list(b.inputs['Metallic'].links) + list(b.inputs['Roughness'].links):
            nt.links.remove(l)
        if hue is not None and b.inputs['Base Color'].links:
            src = b.inputs['Base Color'].links[0].from_socket
            h = nt.nodes.new('ShaderNodeHueSaturation')
            h.inputs['Hue'].default_value = (0.5 + hue) % 1.0
            nt.links.new(src, h.inputs['Color'])
            # only the blue and purple cloth: skin, leather and steel stay as they are
            sep = nt.nodes.new('ShaderNodeSeparateColor')
            sep.mode = 'HSV'
            nt.links.new(src, sep.inputs[0])
            over, under, sat, both, all3 = [nt.nodes.new('ShaderNodeMath') for _ in range(5)]
            for n, op, v in ((over, 'GREATER_THAN', 0.52), (under, 'LESS_THAN', 0.92), (sat, 'GREATER_THAN', 0.30)):
                n.operation, n.inputs[1].default_value = op, v
            both.operation = all3.operation = 'MULTIPLY'
            nt.links.new(sep.outputs[0], over.inputs[0])
            nt.links.new(sep.outputs[0], under.inputs[0])
            nt.links.new(sep.outputs[1], sat.inputs[0])
            nt.links.new(over.outputs[0], both.inputs[0])
            nt.links.new(under.outputs[0], both.inputs[1])
            nt.links.new(both.outputs[0], all3.inputs[0])
            nt.links.new(sat.outputs[0], all3.inputs[1])
            nt.links.new(all3.outputs[0], h.inputs['Fac'])
            nt.links.new(h.outputs['Color'], b.inputs['Base Color'])


def freeze(meshes, name):
    """Copies of the meshes as they are posed now, joined under one empty."""
    dg = bpy.context.evaluated_depsgraph_get()
    out = []
    for o in meshes:
        e = o.evaluated_get(dg)
        me = bpy.data.meshes.new_from_object(e, preserve_all_data_layers=True, depsgraph=dg)
        me.transform(e.matrix_world)
        n = bpy.data.objects.new(name, me)
        out.append(n)
    return out


def flat(v):
    return Vector((v.dot(RIGHT), v.dot(UP)))


def foot(mesh, before):
    """The same point of a sole, frame after frame (before is empty at the first one)."""
    e = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    if not before:
        zs = [((e.matrix_world @ v.co).z, v.index) for v in e.data.vertices if (e.matrix_world @ v.co).x > 0]
        foot.index = min(zs)[1]
    return e.matrix_world @ e.data.vertices[foot.index].co


def travel(points):
    """How far the ground goes under a foot in a whole cycle: its way while it stands."""
    low, high = min(p.z for p in points), max(p.z for p in points)
    steps = []
    for i, p in enumerate(points):
        q = points[(i + 1) % len(points)]
        if max(p.z, q.z) < low + (high - low) * 0.3 and q.y > p.y:
            steps.append(q.y - p.y)
    return sum(steps) / max(len(steps), 1) * len(points)


def colour(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value = (*rgb, 1)
    b.inputs['Roughness'].default_value = 0.9
    m.use_backface_culling = False
    return m


def flag(t, cloth, stripe):
    """A pole and a swallow-tailed cloth in the wind, at a moment of its wave."""
    import bmesh
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, segments=8, radius1=0.05, radius2=0.045, depth=3.7, cap_ends=True, matrix=Matrix.Translation((0, 0, 1.85)))
    bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=6, radius=0.10, matrix=Matrix.Translation((0, 0, 3.74)))
    N, M, L, H = 18, 10, 1.7, 0.95
    grid = []
    for i in range(N + 1):
        a = i / N
        col = []
        for j in range(M + 1):
            v = j / M
            cut = 0.42 * (1 - abs(2 * v - 1)) * max(0, a - 0.5) * 2      # the swallow tail
            y = a * L - cut * a
            wave = 0.17 * a ** 0.7 * math.sin(a * 6.5 - t * 2 * math.pi)
            col.append(bm.verts.new((wave, 0.05 + y, 3.6 - H * v - 0.10 * a * a + 0.05 * a * math.sin(a * 5 - t * 2 * math.pi + 1))))
        grid.append(col)
    for i in range(N):
        for j in range(M):
            f = bm.faces.new((grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]))
            f.material_index = 2 if j in (4, 5) else 1
            f.smooth = True
    me = bpy.data.meshes.new('flag')
    bm.to_mesh(me)
    for m in (colour('wood', (0.24, 0.13, 0.07)), colour('cloth', cloth), colour('stripe', stripe)):
        me.materials.append(m)
    return bpy.data.objects.new('flag', me)


def saddle_faces(horse):
    """The faces of the horse's back and sides that a cloth covers."""
    e = horse.evaluated_get(bpy.context.evaluated_depsgraph_get())
    at = [e.matrix_world @ p.center for p in e.data.polygons]
    ys = [(e.matrix_world @ v.co).y for v in e.data.vertices]
    mid = (min(ys) + max(ys)) / 2 + SEAT
    zs = max(p.z for p in at if abs(p.y - mid) < 0.4)
    return [i for i, p in enumerate(at) if abs(p.y - mid) < 0.62 and p.z > zs - 1.05]


def saddle(horse, faces, mat):
    e = horse.evaluated_get(bpy.context.evaluated_depsgraph_get())
    me, mw = e.data, e.matrix_world
    keep = {}
    pts, quads = [], []
    rot = mw.to_3x3().inverted().transposed()
    for i in faces:
        q = []
        for v in me.polygons[i].vertices:
            if v not in keep:
                keep[v] = len(pts)
                pts.append(mw @ me.vertices[v].co + (rot @ me.vertices[v].normal).normalized() * 0.05)
            q.append(keep[v])
        quads.append(q)
    m = bpy.data.meshes.new('saddle')
    m.from_pydata(pts, [], quads)
    m.materials.append(mat)
    m.shade_smooth()
    return bpy.data.objects.new('saddle', m)


def turn(arm, bone, degrees):
    b = arm.pose.bones[bone]
    to = Matrix.Translation(b.head)
    b.matrix = to @ Matrix.Rotation(math.radians(degrees), 4, 'X') @ to.inverted() @ b.matrix
    bpy.context.view_layer.update()


def along(arm, bone, to):
    """Turns a bone to point somewhere in the world, the shortest way."""
    b, world = arm.pose.bones[bone], arm.matrix_world.to_3x3().normalized()
    by = (world @ (b.tail - b.head)).normalized().rotation_difference(Vector(to).normalized())
    at = Matrix.Translation(b.head)
    b.matrix = at @ (world.inverted() @ by.to_matrix() @ world).to_4x4() @ at.inverted() @ b.matrix
    bpy.context.view_layer.update()


def hold(arm, how, kind, t):
    """The arms of a ranger at a moment of an action; gives where the weapon points."""
    up, low, up2, low2, weapon = [Vector(v) for v in HOLD[how][kind]]
    wave = math.sin(t * 2 * math.pi)
    if kind == 'walk':
        up.y += 0.10 * wave
        up2.y -= 0.42 * wave
        low2.y -= 0.30 * wave
        weapon.y += 0.05 * wave
    elif kind == 'cheer':       # up and down, as at a match
        up.z += 0.30 * wave
        weapon.y += 0.07 * wave
    for side, up, low in zip(HAND[how], (up, up2), (low, low2)):
        if side == 'r':
            up.x, low.x = -up.x, -low.x
        for b in ('upperarm.', 'lowerarm.', 'wrist.', 'hand.'):
            arm.pose.bones[b + side].matrix_basis = Matrix()
        bpy.context.view_layer.update()
        along(arm, 'upperarm.' + side, up)
        along(arm, 'lowerarm.' + side, low)
    return weapon.normalized()


def at_bone(arm, bone):
    return arm.matrix_world @ arm.pose.bones[bone].head


def tube(points, radii, mat, sides=8):
    """A rod through some points, as thick at each of them as it is told."""
    vs, fs = [], []
    for i, p in enumerate(points):
        way = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
        a = way.orthogonal().normalized() if i == 0 else (a - way * a.dot(way)).normalized()
        b = way.cross(a)
        for k in range(sides):
            g = 2 * math.pi * k / sides
            vs.append(p + (a * math.cos(g) + b * math.sin(g)) * radii[i])
    for i in range(len(points) - 1):
        for k in range(sides):
            n = (k + 1) % sides
            fs.append((i * sides + k, i * sides + n, (i + 1) * sides + n, (i + 1) * sides + k))
    fs += [tuple(range(sides))[::-1], tuple(range((len(points) - 1) * sides, len(points) * sides))]
    me = bpy.data.meshes.new('rod')
    me.from_pydata(vs, [], fs)
    me.materials.append(mat)
    me.shade_smooth()
    return bpy.data.objects.new('rod', me)


def bow(grip, up, ahead, stuff, nock=None):
    """A long bow, made larger than life so it is seen from far away; with [nock] (the
    hand on the string) it is drawn, with an arrow on it."""
    ahead = (ahead - up * ahead.dot(up)).normalized()
    wood, dark, string, shaft, white = stuff
    tall, deep = (0.98, 0.50) if nock else (1.08, 0.34)
    N, points, radii = 12, [], []
    for i in range(-N, N + 1):
        s = i / N
        tip = max(0, abs(s) - 0.78) / 0.22       # the ends curl ahead
        points.append(grip + up * (tall * s) + ahead * (-deep * abs(s) ** 1.7 + 0.12 * tip ** 1.5))
        radii.append(0.078 - 0.040 * abs(s))
    out = [tube(points, radii, wood), tube([grip - up * 0.17, grip + up * 0.17], [0.098, 0.098], dark)]
    ends = [points[0], points[-1]]
    if nock is None:
        return out + [tube(ends, [0.016, 0.016], string, 5)]
    out += [tube([e, nock], [0.016, 0.016], string, 5) for e in ends]
    way = (grip + up * 0.06 - nock).normalized()
    tip = grip + up * 0.06 + way * 0.42
    out.append(tube([nock, tip], [0.026, 0.026], shaft, 6))
    out.append(tube([tip - way * 0.02, tip + way * 0.20], [0.070, 0.004], dark, 6))
    out.append(tube([nock + way * 0.05, nock + way * 0.24], [0.066, 0.030], white, 4))
    return out


def moved(thing, m):
    me = thing.data.copy()
    me.transform(m)
    return bpy.data.objects.new(thing.name, me)


def prop(name):
    """A thing of the pack on its own (it is hidden; its copies are drawn)."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + '.gltf'))
    new = next(o for o in bpy.data.objects if o not in before and o.type == 'MESH')
    new.data.transform(new.matrix_world)
    new.matrix_world = Matrix()
    paint([new])
    return new


def build(unit, spec):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    rows, info = [], {}
    if spec.get('flag'):
        return [[[flag(i / STEPS, *spec['flag'])] for i in range(STEPS)]], info
    if spec.get('dragon'):
        arm, meshes = load('dragon')
        paint(meshes)
        print('BONES', [b.name for b in arm.pose.bones])
        for m in {s.material for o in meshes for s in o.material_slots if s.material}:
            b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
            was = [round(c, 3) for c in b.inputs['Base Color'].default_value[:3]]
            print('MAT', m.name, was, bool(b.inputs['Base Color'].links))
            for key, name in DRAGON.items():
                if m.name.split('.')[0] == key:
                    c = spec['dragon'][name] if name in spec['dragon'] else name
                    if name == 'dark':
                        c = [v * 0.45 for v in spec['dragon']['body']]
                    b.inputs['Base Color'].default_value = (*c, 1)
        lean = Matrix.Rotation(math.radians(46), 4, 'X')       # it flies lying on the air
        rows.append([])
        for i in range(STEPS):
            wear(arm, pose(arm, 'DragonArmature|Dragon_Flying', i / STEPS))
            for bone, by in NECK:
                if bone in arm.pose.bones:
                    turn(arm, bone, by)
            cell = freeze(meshes, 'f')
            for o in cell:
                o.data.transform(lean)
            rows[0].append(cell)
        return rows, info

    arm, meshes = load(spec['who'])
    weapons = [o for o in meshes if not o.name.startswith(spec['who'].split('_')[0] + '_') or 'Shield' in o.name or 'Hat' in o.name or 'Helmet' in o.name or 'Cape' in o.name]
    for o in weapons:
        if o.name.split('.')[0] not in spec['keep']:
            meshes.remove(o)
    paint(meshes, spec.get('hue'))

    horse = None
    if spec.get('horse'):
        harm, hm = load(spec['horse'])
        paint(hm)
        k = 0.64
        harm.scale = harm.scale * k
        bpy.context.view_layer.update()
        horse = (harm, hm)
        sit = pose(arm, 'Sit_Chair_Idle', 0)
        cloth, covered = colour('saddle', spec['cloth']), saddle_faces(hm[0])

    how = spec.get('hold')
    if how:
        quiver = prop('quiver')
        sword = prop('sword_1handed') if how == 'sword' else None
        stuff = [colour(n, c) for n, c in (('bow', (0.42, 0.17, 0.05)), ('grip', (0.10, 0.05, 0.03)), ('string', (0.86, 0.82, 0.70)),
                                           ('shaft', (0.62, 0.42, 0.20)), ('feathers', (0.92, 0.90, 0.84)))]

    def carried(kind, axis):
        """The weapon in its hand and, for the archers, the quiver on the back."""
        side, other = HAND[how]
        hand = at_bone(arm, 'handslot.' + side)
        slot = (arm.matrix_world @ arm.pose.bones['handslot.' + side].matrix).to_3x3().normalized()
        reach = (arm.matrix_world.to_3x3() @ arm.pose.bones['hand.' + side].y_axis).normalized()
        axis = axis or slot.col[1].normalized()
        if how == 'sword':
            wide = axis.cross(EYE).normalized()       # its flat side towards us
            return [moved(sword, Matrix.Translation(hand) @ Matrix((wide, axis.cross(wide), axis)).transposed().to_4x4())]
        chest = arm.pose.bones['chest']
        back = arm.matrix_world @ chest.matrix @ chest.bone.matrix_local.inverted()
        sling = Matrix.Translation((0.20, 0.44, 1.12)) @ Matrix.Rotation(math.radians(-24), 4, 'X') @ Matrix.Scale(1.15, 4)
        nock = at_bone(arm, 'handslot.' + other) if kind in ('point', 'guard') else None
        ahead = reach if kind in ('point', 'guard', 'fall') else Vector((0, -1, 0))
        return bow(hand, axis, ahead, stuff, nock) + [moved(quiver, back @ sling)]

    aim = pose(arm, '1H_Melee_Attack_Stab', 0.40)
    block = pose(arm, 'Blocking', 0.5)
    feet = []
    for kind in ('walk', 'point', 'cheer', 'guard'):
        row = []
        for i in range(STEPS):
            t = i / STEPS
            got = dict(sit) if horse else pose(arm, 'Walking_A', t)
            if how:
                pass        # the arms are set below, on the posed body
            elif kind == 'point':
                got.update({b: aim[b] for b in ARM_R})
            elif kind == 'cheer':
                c = pose(arm, 'Spellcast_Raise', 0.48 + 0.14 * math.sin(t * 2 * math.pi))
                got.update({b: c[b] for b in ARM_R + ARM_L + ('head', 'chest') if b in c})
            elif kind == 'guard':
                got.update({b: block[b] for b in ARM_L + ('chest',) if b in block})
            if horse:
                harm, hm = horse
                wear(harm, pose(harm, 'AnimalArmature|Walk', t))
                wear(arm, got)
                arm.location = Vector((0, 0, 0))
                bpy.context.view_layer.update()
                for side, out in (('l', 1), ('r', -1)):       # a leg on each side of the horse
                    b = arm.pose.bones['upperleg.' + side]
                    to = Matrix.Translation(b.head)
                    b.matrix = to @ Matrix.Rotation(out * math.radians(62), 4, 'Z' if arm.matrix_world[2][2] > 0.9 else 'Y') @ to.inverted() @ b.matrix
                bpy.context.view_layer.update()
                at = arm.matrix_world @ arm.pose.bones['hips'].head
                e = hm[0].evaluated_get(bpy.context.evaluated_depsgraph_get())
                vs = [e.matrix_world @ v.co for v in e.data.vertices]
                mid = (min(v.y for v in vs) + max(v.y for v in vs)) / 2 + SEAT
                top = max(v.z for v in vs if abs(v.x) < 0.2 and abs(v.y - mid) < 0.2)
                arm.location = Vector((0, mid - at.y, top - at.z + 0.16))
                bpy.context.view_layer.update()
                if kind == 'walk':
                    feet.append(foot(hm[0], feet))
                extra = carried(kind, hold(arm, how, kind, t)) if how else []
                row.append(freeze(meshes + hm, 'f') + [saddle(hm[0], covered, cloth)] + extra)
            else:
                wear(arm, got)
                if kind == 'walk':
                    feet.append(foot(next(o for o in meshes if 'LegLeft' in o.name), feet))
                extra = carried(kind, hold(arm, how, kind, t)) if how else []
                row.append(freeze(meshes, 'f') + extra)
        rows.append(row)
    if horse is None:
        row = []
        for i in range(FALL):
            wear(arm, pose(arm, 'Death_A', i / (FALL - 1)))
            row.append(freeze(meshes, 'f') + (carried('fall', None) if how else []))
        rows.append(row)
    info['stride'] = round(travel(feet), 3)
    info['feet'] = [[round(p.y, 2), round(p.z, 2)] for p in feet]
    return rows, info


def light(sc):
    def sun(vec, energy, color, angle):
        l = bpy.data.lights.new('sun', 'SUN')
        l.energy, l.color, l.angle = energy, color, angle
        o = bpy.data.objects.new('sun', l)
        o.rotation_euler = vec.to_track_quat('Z', 'Y').to_euler()
        sc.collection.objects.link(o)
    # the sun of the landscape is up on the right
    sun((RIGHT * 0.75 + UP * 0.8 + EYE * 0.65).normalized(), 3.5, (1.0, 0.95, 0.84), 0.25)
    sun((RIGHT * -0.8 + UP * 0.2 + EYE * 0.6).normalized(), 0.6, (0.72, 0.84, 1.0), 0.6)
    w = bpy.data.worlds.new('w')
    sc.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND')
    bg.inputs[0].default_value = (0.74, 0.84, 0.95, 1)
    bg.inputs[1].default_value = 0.6


def render(unit, spec, px):
    rows, info = build(unit, spec)
    sc = bpy.context.scene
    for o in list(sc.collection.all_objects):
        o.hide_render = True
    box = [1e9, 1e9, -1e9, -1e9]
    for row in rows:
        for cell in row:
            for o in cell:
                for v in o.data.vertices:
                    p = flat(v.co)
                    box = [min(box[0], p.x), min(box[1], p.y), max(box[2], p.x), max(box[3], p.y)]
    pad = 0.08
    box = [box[0] - pad, box[1] - pad, box[2] + pad, box[3] + pad]
    w, h = math.ceil((box[2] - box[0]) * px), math.ceil((box[3] - box[1]) * px)
    cols = max(len(r) for r in rows)
    n = 0
    for r, row in enumerate(rows):
        for c, cell in enumerate(row):
            # each at another depth, so none throws its shadow on another
            at = RIGHT * ((c * w) / px - box[0]) + UP * (-((r + 1) * h) / px - box[1]) - EYE * (40 * n)
            n += 1
            for o in cell:
                o.data.transform(Matrix.Translation(at))
                sc.collection.objects.link(o)
    light(sc)
    W, H = cols * w, len(rows) * h
    cam = bpy.data.cameras.new('cam')
    cam.type, cam.ortho_scale, cam.clip_end = 'ORTHO', max(W, H) / px, 40 * n + 400
    co = bpy.data.objects.new('cam', cam)
    co.matrix_world = Matrix((RIGHT, UP, EYE)).transposed().to_4x4()
    co.location = RIGHT * (W / 2 / px) - UP * (H / 2 / px) + EYE * 100
    sc.collection.objects.link(co)
    sc.camera = co
    rs = sc.render
    rs.engine = 'CYCLES'
    sc.cycles.samples = int(os.environ.get('SAMPLES', '32'))
    sc.cycles.use_denoising = os.environ.get('DENOISE', '1') == '1'
    sc.cycles.max_bounces = 3
    rs.film_transparent = True
    rs.resolution_x, rs.resolution_y, rs.resolution_percentage = W, H, 100
    rs.threads_mode, rs.threads = 'FIXED', int(os.environ.get('THREADS', '6'))
    sc.view_settings.view_transform = 'Standard'
    rs.image_settings.file_format = 'PNG'
    rs.image_settings.color_mode = 'RGBA'
    rs.filepath = os.path.join(OUT, unit + '.png')
    bpy.ops.render.render(write_still=True)
    info.update(cell=[w, h], anchor=[-box[0] * px, box[3] * px], px=px, rows=[len(r) for r in rows])
    json.dump(info, open(os.path.join(OUT, unit + '.json'), 'w'))
    print('DONE', unit, W, H, 'cell', w, h, 'stride', info.get('stride'))


for u, s in UNITS.items():
    if not ONLY or u in ONLY:
        render(u, s, float(os.environ.get('PX', '40')))
