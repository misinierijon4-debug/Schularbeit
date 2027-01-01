import bpy as b, os,json
b.ops.wm.read_factory_settings(use_empty=True)
b.ops.import_scene.gltf(filepath=os.path.abspath('Hasan.gltf'))
stats=json.load(open('messung.json'))
assert len(b.data.objects)==9
assert set(stats)==set(b.data.objects.keys())
for name,(p,d) in stats.items():
 o=b.data.objects[name]
 assert max(abs(a-b) for a,b in zip(o.dimensions,[d[0],d[2],d[1]]))<.0001
 assert not o.data.validate(verbose=True)
dreiecke = sum(len(o.data.polygons) for o in b.data.objects)
assert len(b.data.images)==2
print('9 Meshes,', dreiecke, 'Dreiecke, 2 Texturen')
