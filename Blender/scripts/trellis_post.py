"""Blender background pass for a trellis.cpp GLB.

blender -b --factory-startup --python trellis_post.py -- <trellis.glb> <reference.fbx|-> <outdir> <target_tris> [back]

1. imports the trellis GLB, joins its meshes, counts triangles
2. makes a decimated copy at <target_tris> and exports it as GLB (JPEG textures, Roblox-safe)
3. imports the reference model (optional), lines all three up at the same height
4. renders a side-by-side comparison PNG and writes stats.json
"""
import bpy
import sys
import os
import json
import math
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1 :]
glb_path, ref_path, outdir, target = argv[0], argv[1], argv[2], int(argv[3])
os.makedirs(outdir, exist_ok=True)
stem = os.path.splitext(os.path.basename(glb_path))[0]

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def mesh_objects(objs):
    return [o for o in objs if o.type == "MESH"]


def tri_count(obj):
    dg = bpy.context.evaluated_depsgraph_get()
    ev = obj.evaluated_get(dg)
    me = ev.to_mesh()
    n = sum(len(p.vertices) - 2 for p in me.polygons)
    ev.to_mesh_clear()
    return n


def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = name
    # drop parents (glTF/FBX empties) but keep the world transform
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return obj


def world_bounds(obj):
    pts = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def normalize(obj, height, x):
    lo, hi = world_bounds(obj)
    s = height / max(hi.z - lo.z, 1e-6)
    obj.scale = obj.scale * s
    bpy.context.view_layer.update()
    lo, hi = world_bounds(obj)
    c = (lo + hi) / 2
    obj.location += Vector((x - c.x, -c.y, -lo.z))
    bpy.context.view_layer.update()


stats = {}

# 1. trellis GLB
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=glb_path)
raw = join(mesh_objects(set(bpy.data.objects) - before), "Trellis_raw")
stats["trellis_raw_tris"] = tri_count(raw)
lo, hi = world_bounds(raw)
stats["trellis_raw_dims"] = [round(v, 4) for v in (hi - lo)]

# 2. decimated copy
dec = raw.copy()
dec.data = raw.data.copy()
dec.name = "Trellis_decimated"
scene.collection.objects.link(dec)
mod = dec.modifiers.new("Decimate", "DECIMATE")
mod.ratio = min(1.0, target / max(stats["trellis_raw_tris"], 1))
bpy.context.view_layer.objects.active = dec
bpy.ops.object.modifier_apply(modifier=mod.name)
stats["trellis_decimated_tris"] = tri_count(dec)

bpy.ops.object.select_all(action="DESELECT")
dec.select_set(True)
bpy.context.view_layer.objects.active = dec
out_glb = os.path.join(outdir, f"{stem}_dec{target // 1000}k.glb")
bpy.ops.export_scene.gltf(
    filepath=out_glb,
    use_selection=True,
    export_format="GLB",
    export_image_format="JPEG",
    export_apply=True,
)
stats["decimated_glb"] = out_glb
stats["decimated_glb_bytes"] = os.path.getsize(out_glb)

# 3. reference model
height = 4.0
gap = 4.5
ref = None
if ref_path != "-":
    before = set(bpy.data.objects)
    if ref_path.lower().endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=ref_path)
    else:
        bpy.ops.import_scene.gltf(filepath=ref_path)
    ref = join(mesh_objects(set(bpy.data.objects) - before), "Reference")
    stats["reference_tris"] = tri_count(ref)
    normalize(ref, height, -gap)
normalize(raw, height, 0 if ref else -gap / 2)
normalize(dec, height, gap if ref else gap / 2)

# 4. render
world = bpy.data.worlds.new("World")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.72, 0.78, 0.86, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
scene.world = world

sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.data.energy = 3.5
sun.rotation_euler = (math.radians(50), 0, math.radians(35))
scene.collection.objects.link(sun)

cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
cam.data.type = "ORTHO"
cam.data.ortho_scale = 15.5 if ref else 11
scene.collection.objects.link(cam)
scene.camera = cam
# 3/4 front view: glTF/FBX "forward" faces -Y in Blender
back = len(argv) > 4 and argv[4] == "back"
cam.location = Vector((-7, 26, 9)) if back else Vector((7, -26, 9))
if back:
    stem = stem + "_back"
direction = Vector((0, 0, height / 2)) - cam.location
cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()

scene.render.resolution_x = 1500 if ref else 1100
scene.render.resolution_y = 560
scene.render.film_transparent = False
try:
    scene.render.engine = "BLENDER_EEVEE"
except TypeError:
    scene.render.engine = "BLENDER_EEVEE_NEXT"
render_path = os.path.join(outdir, f"{stem}_compare.png")
scene.render.filepath = render_path
try:
    bpy.ops.render.render(write_still=True)
    stats["render_engine"] = scene.render.engine
except Exception as e:  # EEVEE needs a GPU context; fall back to Workbench
    stats["eevee_error"] = str(e)
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.color_type = "TEXTURE"
    bpy.ops.render.render(write_still=True)
    stats["render_engine"] = "BLENDER_WORKBENCH"
stats["render"] = render_path

with open(os.path.join(outdir, f"{stem}_stats.json"), "w") as f:
    json.dump(stats, f, indent=2)
print("STATS " + json.dumps(stats))
