"""Builds the level-node pedestal used on the world map.

Run (bpy wheel, Python 3.13):  python -I blender/make_node_pedestal.py assets/models/node_pedestal.glb
Re-run after editing; commit the .glb. Materials must use Principled BSDF base color
(plain diffuse_color exports as white).
"""
import math
import sys

import bpy

out = sys.argv[-1]
bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Roughness"].default_value = 1.0
    return m


stone = mat("Stone", (0.42, 0.40, 0.37))
dark = mat("StoneDark", (0.28, 0.27, 0.25))

# low octagonal plinth with a bevelled top step
bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=1.4, depth=0.16, location=(0, 0, 0.08))
base = bpy.context.active_object
base.data.materials.append(dark)
bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=1.18, depth=0.12, location=(0, 0, 0.22))
top = bpy.context.active_object
top.data.materials.append(stone)
# four small corner stones
for i in range(4):
    a = math.pi / 4 + i * math.pi / 2
    bpy.ops.mesh.primitive_cube_add(size=0.22, location=(math.cos(a) * 1.32, math.sin(a) * 1.32, 0.2))
    bpy.context.active_object.data.materials.append(stone)

for o in bpy.context.scene.objects:
    o.select_set(True)
bpy.context.view_layer.objects.active = base
bpy.ops.object.join()
base.name = "NodePedestal"
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True)
print("wrote", out)
