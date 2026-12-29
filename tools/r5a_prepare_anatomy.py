"""Reproducible source-only preparation, using Blender 4.5.14 already installed.

Does not alter source downloads or production pickup owners. Exports are proof
assets until the neutral Godot view admits their anatomy and material quality.
"""
import bpy
import json
from mathutils import Vector
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'art_source/r5a-anatomy'
OUT = ROOT / 'artifacts/r5a-review/neutral-assets'
OUT.mkdir(parents=True, exist_ok=True)

def activate(obj):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

def export(name):
    bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE / (name + '-proof.blend')))
    bpy.ops.export_scene.gltf(filepath=str(OUT / (name + '.glb')), export_format='GLB', export_apply=True, export_yup=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.obj_import(filepath=str(SOURCE / 'makehuman/makehuman/data/eyes/high-poly/high-poly.obj'), forward_axis='Z', up_axis='Y')
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.separate(type='LOOSE')
bpy.ops.object.mode_set(mode='OBJECT')
outer = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and len(o.data.vertices) == 276 and sum(v.co.x for v in o.data.vertices) < 0)
for obj in list(bpy.context.scene.objects):
    if obj != outer:
        bpy.data.objects.remove(obj, do_unlink=True)
activate(outer)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
low = Vector([min(v.co[i] for v in outer.data.vertices) for i in range(3)])
high = Vector([max(v.co[i] for v in outer.data.vertices) for i in range(3)])
center = (low + high) / 2
for v in outer.data.vertices:
    q = (v.co - center) * (1.10 / (high.x - low.x))
    v.co = Vector((-q.x, -q.y, q.z))
outer.name = 'MakeHumanEyeSurface'
for p in outer.data.polygons:
    p.use_smooth = True
sub = outer.modifiers.new('SourceSurfaceSubdivision', 'SUBSURF')
sub.levels = 2
sub.render_levels = 2
mat = bpy.data.materials.new('MakeHumanBrownEyeOpaqueProof')
mat.use_nodes = True
nodes = mat.node_tree.nodes
bsdf = nodes.get('Principled BSDF')
bsdf.inputs['Roughness'].default_value = 0.23
bsdf.inputs['Coat Weight'].default_value = 0.30
tex = nodes.new('ShaderNodeTexImage')
tex.image = bpy.data.images.load(str(SOURCE / 'makehuman/makehuman/data/eyes/materials/brown_eye.png'))
mat.node_tree.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
outer.data.materials.clear()
outer.data.materials.append(mat)
# A tapered optic-nerve remnant, authored separately from the anatomical globe.
# Blender -Y is the eye's front. This attachment stays behind it in +Y.
curve = bpy.data.curves.new('OpticNerveRemnant', 'CURVE')
curve.dimensions = '3D'
curve.resolution_u = 12
curve.bevel_depth = 0.105
curve.bevel_resolution = 3
spline = curve.splines.new('BEZIER')
spline.bezier_points.add(4)
for point, co, radius in zip(spline.bezier_points,
        [(0,.38,-.06),(.06,.57,-.12),(.02,.71,-.32),(-.14,.75,-.49),(-.30,.71,-.53)],
        [1.45,1.0,.82,.67,.42]):
    point.co = co
    point.radius = radius
    point.handle_left_type = point.handle_right_type = 'AUTO'
nerve = bpy.data.objects.new('OpticNerveAttachment', curve)
bpy.context.collection.objects.link(nerve)
nerve_mat = bpy.data.materials.new('NerveTissue')
nerve_mat.diffuse_color = (.28,.075,.066,1)
nerve_mat.use_nodes = True
nerve_mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.28,.075,.066,1)
nerve_mat.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = .38
nerve.data.materials.append(nerve_mat)
activate(nerve)
bpy.ops.object.convert(target='MESH')
export('eye')

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.open_mainfile(filepath=str(SOURCE / 'drummyfish/head.blend'), load_ui=False, use_scripts=False)
for o in list(bpy.data.objects):
    if o.name != 'brain':
        bpy.data.objects.remove(o, do_unlink=True)
objects = [o for o in bpy.context.scene.objects if o.type == 'MESH']
points = [o.matrix_world @ v.co for o in objects for v in o.data.vertices]
low = Vector([min(v[i] for v in points) for i in range(3)])
high = Vector([max(v[i] for v in points) for i in range(3)])
center = (low + high) / 2
scale = 2.10 / (high.x - low.x)
mat = bpy.data.materials.new('NeutralTissueProof')
mat.diffuse_color = (0.46, 0.27, 0.24, 1)
mat.use_nodes = True
bsdf = mat.node_tree.nodes.get('Principled BSDF')
bsdf.inputs['Base Color'].default_value = (0.46, 0.27, 0.24, 1)
bsdf.inputs['Roughness'].default_value = 0.40
for o in objects:
    world = o.matrix_world.copy()
    o.parent = None
    o.matrix_world.identity()
    for v in o.data.vertices:
        v.co = (world @ v.co - center) * scale
    o.data.materials.clear()
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
bpy.ops.object.select_all(action='DESELECT')
for o in objects:
    o.select_set(True)
bpy.context.view_layer.objects.active = objects[0]
bpy.ops.object.join()
brain = bpy.context.object
brain.name = 'DrummyfishBrain'
sub = brain.modifiers.new('SourceTopologySubdivision', 'SUBSURF')
sub.levels = 2
sub.render_levels = 2
for o in list(bpy.context.scene.objects):
    if o != brain:
        bpy.data.objects.remove(o, do_unlink=True)
export('brain')
(OUT / 'preparation.json').write_text(json.dumps({'status': 'NEUTRAL PROOF ONLY, NOT ADMITTED', 'brain_source_bounds_blender': [list(low), list(high)], 'brain_width_m': 2.1, 'eye_width_m': 1.1, 'brain_subdivision': 2, 'brain_source': 'drummyfish CC0'}, indent=2))
print('ANATOMY_PROOFS_EXPORTED')
