# Offline diagnostic model review only: proxy colors, lights and layout.
# Run inside Blender, not regular Python. No user assets are copied.
import bpy,json,math,sys
from mathutils import Matrix,Vector
from pathlib import Path
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
if len(args)!=2: raise SystemExit('Usage: blender -b --python tools/render_survivor_camp_review.py -- <input.json> <output.png>')
data=json.loads(Path(args[0]).read_text())
C=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
origins={'WaterAndSupplies':(8.25,0,.8),'RainwaterShelter':(8.25,0,.8),'DryingRack':(8.,0,4.5),'StorehouseFinish':(-9.1,0,-6.),'BridgekeeperStation':(-17.6,0,8.1)}
slots={'WaterAndSupplies':(-4.2,0,0),'RainwaterShelter':(-4.2,0,0),'DryingRack':(-4.2,3.2,0),'StorehouseFinish':(0,0,0),'BridgekeeperStation':(4.4,0,0)}
mats={};meshes={}
def srgb(x): return x/12.92 if x<=0.04045 else ((x+.055)/1.055)**2.4
def mat(name,col):
 key=(name,tuple(col))
 if key in mats:return mats[key]
 m=bpy.data.materials.new(name);m.diffuse_color=tuple(col)+(1,);m.use_nodes=True
 bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=tuple(srgb(x) for x in col)+(1,);bs.inputs['Roughness'].default_value=.36 if name=='Water' else .87
 if name=='Shack' and min(col)>.95:bs.inputs['Base Color'].default_value=(.21,.13,.075,1)
 if name=='Glass':bs.inputs['Emission Color'].default_value=(.95,.51,.15,1);bs.inputs['Emission Strength'].default_value=.4
 if name in ['Timber','Shack','Stone']:
  tex=m.node_tree.nodes.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=11;tex.inputs['Detail'].default_value=3
  bump=m.node_tree.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.17;bump.inputs['Distance'].default_value=.045;m.node_tree.links.new(tex.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
 mats[key]=m;return m
def base_mesh(shape):
 if shape in meshes:return meshes[shape]
 if shape=='Tile':
  vs=[];fs=[]
  for i in range(7):
   a=math.pi*i/6
   for z in [-.5,.5]:vs.append((.5*math.cos(a),-z,.5*math.sin(a)))
  for i in range(6):fs.append((2*i,2*i+2,2*i+3,2*i+1))
  mesh=bpy.data.meshes.new('KawaraTile');mesh.from_pydata(vs,[],fs);mesh.update()
  for poly in mesh.polygons:poly.use_smooth=True
  mesh.use_fake_user=True;meshes[shape]=mesh;return mesh
 if shape=='Box':bpy.ops.mesh.primitive_cube_add(size=1)
 elif shape in ['Cylinder','Band']:bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=.5,depth=1,end_fill_type='NOTHING' if shape=='Band' else 'NGON')
 else:bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=6,radius=.5)
 obj=bpy.context.object;mesh=obj.data;mesh.use_fake_user=True;bpy.data.objects.remove(obj,do_unlink=True);meshes[shape]=mesh;return mesh
for p in data:
 cat=p['parcel'];shape=p['shape'];raw=p['pose'];rot=Matrix(raw[:3]).transposed()
 offset=Vector(raw[3])-Vector(origins[cat])
 A=(C @ rot @ C.inverted()).to_4x4();A.translation=C@offset+Vector(slots[cat])
 m=mat(p['mat'],p['col']);source=base_mesh(shape)
 # share mesh shape but materials are set at object level
 obj=bpy.data.objects.new(cat+'-'+p['mat'],source);bpy.context.collection.objects.link(obj);obj.matrix_world=A
 if len(obj.data.materials)==0:obj.data.materials.append(m)
 obj.material_slots[0].link='OBJECT';obj.material_slots[0].material=m
bpy.ops.mesh.primitive_plane_add(size=40);o=bpy.context.object;o.location.z=-.025;o.data.materials.append(mat('Ground',[.28,.32,.27]))
world=bpy.context.scene.world;world.use_nodes=True;world.node_tree.nodes['Background'].inputs[0].default_value=(.19,.26,.35,1);world.node_tree.nodes['Background'].inputs[1].default_value=.6
def aim(obj,target):obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.light_add(type='AREA',location=(-4,-5,8));l=bpy.context.object;l.data.energy=1250;l.data.shape='DISK';l.data.size=7;aim(l,(0,0,0))
bpy.ops.object.light_add(type='AREA',location=(3,7,6));l=bpy.context.object;l.data.energy=1050;l.data.color=(.54,.72,1);l.data.size=8;aim(l,(0,0,0))
bpy.ops.object.camera_add(location=(.8,-15,9.0));cam=bpy.context.object;aim(cam,(0,.5,.8));cam.data.type='ORTHO';cam.data.ortho_scale=14.9
s=bpy.context.scene;s.camera=cam;s.render.engine='CYCLES';s.cycles.samples=24;s.cycles.use_denoising=False;s.render.resolution_x=1450;s.render.resolution_y=800;s.render.resolution_percentage=100;s.render.filepath=str(Path(args[1]).resolve());s.view_settings.view_transform='AgX';s.render.image_settings.file_format='PNG';bpy.ops.render.render(write_still=True)
