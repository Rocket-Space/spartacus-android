# Blender 3.x/4.x headless asset generator for the documented 2011 equipment catalogue.
# All meshes are original reconstructions from item names/types, NOT recovered game files.
import bpy
import math
import os
import json
from mathutils import Vector

OUT = os.environ.get("SPARTACUS_ASSET_OUT", os.path.abspath("recursos/modelos/reconstruidos"))
PREVIEW_OUT = os.environ.get("SPARTACUS_PREVIEW_OUT", os.path.abspath("recursos/imagenes/equipamiento"))
BLEND_OUT = os.environ.get("SPARTACUS_BLEND_OUT", os.path.abspath("../spartacus_equipment_library.blend"))
os.makedirs(OUT, exist_ok=True)
os.makedirs(PREVIEW_OUT, exist_ok=True)
os.makedirs(os.path.dirname(BLEND_OUT), exist_ok=True)

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.cameras, bpy.data.lights):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)

def material(name, color, metallic=0.0, roughness=0.55):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bs = mat.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1.0)
    bs.inputs["Metallic"].default_value = metallic
    bs.inputs["Roughness"].default_value = roughness
    return mat

MATS = {
    "wood": material("Reconstruction_Wood", (0.27, 0.12, 0.055), 0.0, 0.8),
    "linen": material("Reconstruction_Linen", (0.58, 0.49, 0.34), 0.0, 0.95),
    "leather": material("Reconstruction_Leather", (0.20, 0.075, 0.035), 0.0, 0.85),
    "copper": material("Reconstruction_Copper", (0.58, 0.29, 0.13), 0.72, 0.38),
    "iron": material("Reconstruction_Iron", (0.24, 0.27, 0.29), 0.82, 0.34),
    "bronze": material("Reconstruction_Bronze", (0.48, 0.34, 0.12), 0.78, 0.36),
    "gold": material("Reconstruction_Brass", (0.68, 0.48, 0.16), 0.8, 0.3),
    "dark": material("Reconstruction_Dark_Leather", (0.075, 0.035, 0.025), 0.0, 0.8),
}

def assign(obj, mat):
    obj.data.materials.append(mat)
    return obj

def bevel(obj, width=0.025, segments=2):
    mod = obj.modifiers.new("Soft forged edges", "BEVEL")
    mod.width = width
    mod.segments = segments
    return obj

def cube(name, loc, scale, mat, bevel_width=0.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    assign(obj, mat)
    if bevel_width:
        bevel(obj, bevel_width)
    return obj

def cylinder(name, loc, radius, depth, mat, vertices=12, rotation=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rotation or (0,0,0))
    obj = bpy.context.object
    obj.name = name
    assign(obj, mat)
    bevel(obj, min(radius * 0.15, 0.025), 2)
    return obj

def sphere(name, loc, scale, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    assign(obj, mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj

def extruded_profile(name, points, depth, mat):
    verts = []
    for y in (-depth/2, depth/2):
        verts.extend([(x, y, z) for x, z in points])
    n = len(points)
    faces = [tuple(range(n-1, -1, -1)), tuple(range(n, 2*n))]
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, j+n, i+n))
    mesh = bpy.data.meshes.new(name + "_mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bevel(obj, min(depth * 0.18, 0.018), 2)
    return obj

def make_sword(kind, tier):
    tier_mat = {"wood": MATS["wood"], "copper": MATS["copper"], "iron": MATS["iron"], "bronze": MATS["bronze"]}[tier]
    grip_mat = MATS["dark"] if tier != "wood" else MATS["wood"]
    if kind == "gladius":
        profile = [(-0.055,0.45),(-0.105,0.72),(-0.09,1.45),(0,1.83),(0.09,1.45),(0.105,0.72),(0.055,0.45)]
        guard_w, blade_depth = 0.34, 0.075
    elif kind == "sica":
        profile = [(-0.04,0.42),(-0.11,0.72),(-0.18,1.02),(-0.17,1.32),(-0.06,1.58),(0.16,1.78),(0.22,1.84),(0.13,1.50),(0.02,1.28),(0.015,0.98),(0.06,0.68),(0.04,0.42)]
        guard_w, blade_depth = 0.30, 0.07
    else:
        profile = [(-0.045,0.42),(-0.075,0.75),(-0.07,1.78),(0,2.48),(0.07,1.78),(0.075,0.75),(0.045,0.42)]
        guard_w, blade_depth = 0.38, 0.065
    blade_mat = MATS["wood"] if tier == "wood" else tier_mat
    extruded_profile(kind.title()+" blade", profile, blade_depth, blade_mat)
    cube("Cross guard", (0,0,0.38), (guard_w,0.14,0.075), MATS["gold"] if tier in ("bronze","iron") else grip_mat, 0.025)
    cylinder("Grip", (0,0,-0.02), 0.07, 0.72, grip_mat, 10)
    sphere("Pommel", (0,0,-0.40), (0.11,0.11,0.11), tier_mat if tier != "wood" else grip_mat)
    for z in (-0.22, 0.0, 0.20):
        cylinder("Grip wrap", (0,0,z), 0.074, 0.025, MATS["gold"] if tier == "bronze" else MATS["leather"], 10)

def make_shield(kind, tier):
    mat = MATS[tier]
    rim = MATS["gold"] if tier in ("bronze","iron") else MATS["leather"]
    if kind == "parma":
        sphere("Parma wooden core", (0,0,0), (0.70,0.12,0.78), MATS["wood"])
        # Raised outer rim represented by four curved-ish bars around an oval.
        for x,z,sx,sz in [(0,-0.76,1.32,0.055),(0,0.76,1.32,0.055),(-0.68,0,0.055,1.45),(0.68,0,0.055,1.45)]:
            cube("Parma rim", (x,-0.01,z), (sx,0.09,sz), rim, 0.025)
    else:
        cube("Scutum core", (0,0,0), (1.10,0.16,1.75), MATS["wood"], 0.18)
        for x in (-0.52,0.52):
            cube("Scutum rim", (x,-0.02,0), (0.07,0.10,1.65), rim, 0.025)
        for z in (-0.83,0.83):
            cube("Scutum rim", (0,-0.02,z), (1.0,0.10,0.07), rim, 0.025)
    sphere("Shield boss", (0,-0.12,0), (0.23,0.11,0.23), mat)
    if "spiked" in kind:
        cylinder("Boss spike", (0,-0.30,0), 0.10, 0.38, mat, 8, (math.pi/2,0,0))
    # Rivets as visual detail.
    for x in (-0.40,0.40):
        for z in (-0.60,0.60):
            sphere("Rivet", (x,-0.105,z), (0.035,0.025,0.035), rim)

def setup_camera():
    bpy.ops.object.camera_add(location=(3.0,-5.5,2.2))
    cam=bpy.context.object
    cam.name="PreviewCamera"
    target=Vector((0,0,0.65))
    cam.rotation_euler=(target-cam.location).to_track_quat("-Z","Y").to_euler()
    cam.data.type="ORTHO"
    cam.data.ortho_scale=3.6
    bpy.context.scene.camera=cam
    bpy.ops.object.light_add(type="AREA", location=(2.5,-3.5,4.0))
    key=bpy.context.object
    key.data.energy=480
    key.data.shape="DISK"
    key.data.size=4.0
    bpy.ops.object.light_add(type="AREA", location=(-3.0,-1.5,1.5))
    fill=bpy.context.object
    fill.data.energy=180
    fill.data.size=3.0
    bpy.context.scene.render.engine="BLENDER_EEVEE"
    bpy.context.scene.render.resolution_x=512
    bpy.context.scene.render.resolution_y=512
    bpy.context.scene.render.resolution_percentage=100
    bpy.context.scene.render.image_settings.file_format="PNG"
    bpy.context.scene.render.film_transparent=True

def export_asset(asset_id, build_fn, metadata):
    clear_scene()
    build_fn()
    # Parent all geometry to a single named root for clean Godot import.
    parts=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    root=bpy.data.objects.new(asset_id+"_root", None)
    bpy.context.collection.objects.link(root)
    for obj in parts:
        obj.parent=root
    setup_camera()
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active=root
    glb=os.path.join(OUT, asset_id+".glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", use_selection=True, export_apply=True)
    # Render preview using the same complete scene.
    bpy.context.scene.render.filepath=os.path.join(PREVIEW_OUT, asset_id+".png")
    bpy.ops.render.render(write_still=True)
    metadata["glb"]=os.path.relpath(glb, os.path.dirname(OUT))
    metadata["preview"]=os.path.relpath(bpy.context.scene.render.filepath, os.path.dirname(PREVIEW_OUT))

items=[]
builders=[]
weapon_names=["gladius","sica","spatha"]
tiers=["wood","copper","iron","bronze"]
for kind in weapon_names:
    for tier in tiers:
        asset_id=f"weapon_{tier}_{kind}"
        meta={"id":asset_id,"type":"weapon","shape":kind,"material_tier":tier,
              "classification":"RECONSTRUCTED","source":"2011 player equipment catalogue; geometry is original procedural reconstruction",
              "historical_name":f"{tier.title()} {kind.title()}"}
        builder = lambda k=kind,t=tier: make_sword(k,t)
        export_asset(asset_id, builder, meta)
        builders.append((asset_id, builder))
        items.append(meta)

shield_variants=[
    ("shield_wood_parma","parma","wood","Wood Parma"),
    ("shield_wood_scutum","scutum","wood","Wood Scutum"),
    ("shield_copper_parma","parma","copper","Copper Parma"),
    ("shield_copper_scutum","scutum","copper","Copper Scutum"),
    ("shield_iron_parma","parma","iron","Iron Parma"),
    ("shield_iron_scutum","scutum","iron","Iron Scutum"),
    ("shield_spiked_iron_scutum","spiked_scutum","iron","Spiked Iron Scutum"),
    ("shield_bronze_parma","parma","bronze","Bronze Parma"),
    ("shield_bronze_scutum","scutum","bronze","Bronze Scutum"),
    ("shield_spiked_bronze_scutum","spiked_scutum","bronze","Spiked Bronze Scutum"),
]
for asset_id,shape,tier,name in shield_variants:
    meta={"id":asset_id,"type":"shield","shape":shape,"material_tier":tier,
          "classification":"RECONSTRUCTED","source":"2011 player equipment catalogue; geometry is original procedural reconstruction",
          "historical_name":name}
    builder = lambda s=shape,t=tier: make_shield(s,t)
    export_asset(asset_id, builder, meta)
    builders.append((asset_id, builder))
    items.append(meta)

manifest={"schema_version":1,"engine":"Blender Python API","generator":"tools/blender/generate_equipment.py",
          "notice":"No original game mesh or texture has been recovered. These low-poly meshes and previews are reconstructed interpretations of catalogue entries, not extracted assets.",
          "source_catalogue":"game/data/equipment_catalog_2011_02.json","assets":items}
with open(os.path.join(OUT,"asset_manifest.json"),"w",encoding="utf-8") as f:
    json.dump(manifest,f,ensure_ascii=False,indent=2)
# Build an editable master .blend containing all reconstructed items in a grid.
clear_scene()
for index, (asset_id, builder) in enumerate(builders):
    builder()
    parts = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    root = bpy.data.objects.new(asset_id, None)
    bpy.context.collection.objects.link(root)
    for obj in parts:
        obj.parent = root
    root.location = ((index % 5) * 3.2, (index // 5) * 3.2, 0)
bpy.ops.wm.save_as_mainfile(filepath=BLEND_OUT)
print("Generated",len(items),"reconstructed equipment models, previews and editable Blender master.")
