"""Original Whiskerwood annex kit. Run from repository root: blender -b -t 2 --python tools/create-annex.py"""
import bpy, math, random
from pathlib import Path
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
random.seed(31)
def rgba(hex):
    rgb=[int(hex[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(v/12.92 if v<=0.04045 else ((v+0.055)/1.055)**2.4 for v in rgb)+(1,)
palette = dict(oak='C39972', light='E8CAA2', dark='90664E', cream='FFF0D8', rose='D88FA0', blush='F3C7C5', teal='91B9AD', mint='C5DCC8', gold='E7BB70', leaf='638E73', leaf2='8AB58A', soil='8B6654', blue='91A9C2', lavender='B9A4C4', ink='5C554F', coral='C68070')
mats={}
for key,value in palette.items():
    m=bpy.data.materials.new(key); m.diffuse_color=rgba(value); m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF'); p.inputs['Base Color'].default_value=rgba(value); p.inputs['Roughness'].default_value=.79
    mats[key]=m
def loc(x,y,z): return (x,-z,y)
def finish(obj,name,mat):
    obj.name=name; obj.data.materials.append(mats[mat]); return obj
def box(name,x,y,z,w,h,d,mat,r=.04):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc(x,y,z)); o=bpy.context.object
    o.dimensions=(w,d,h); bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if r>0:
        mod=o.modifiers.new('Soft edges','BEVEL');mod.width=min(r,min(w,h,d)*.39);mod.segments=2
        bpy.ops.object.modifier_apply(modifier=mod.name)
        mod=o.modifiers.new('Weighted normals','WEIGHTED_NORMAL');bpy.ops.object.modifier_apply(modifier=mod.name)
    return finish(o,name,mat)
def sphere(name,x,y,z,w,h,d,mat,rx=0,ry=0,rz=0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=6,location=loc(x,y,z))
    o=bpy.context.object;o.scale=(w/2,d/2,h/2);o.rotation_euler=(rx,ry,rz)
    for p in o.data.polygons:p.use_smooth=True
    return finish(o,name,mat)
def cyl(name,x,y,z,rad,h,mat,r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=16,radius1=rad,radius2=rad if r2 is None else r2,depth=h,location=loc(x,y,z))
    o=bpy.context.object
    for p in o.data.polygons:p.use_smooth=len(p.vertices)==4
    return finish(o,name,mat)
def ring(name,x,y,z,major,minor,mat):
    bpy.ops.mesh.primitive_torus_add(major_segments=16,minor_segments=6,location=loc(x,y,z),major_radius=major,minor_radius=minor)
    o=bpy.context.object
    for p in o.data.polygons:p.use_smooth=True
    return finish(o,name,mat)
def paw(x,y,z,c,scale=1):
    sphere('Paw pad',x,y,z,.22*scale,.018,.18*scale,c)
    for ox,oz in [(-.14,-.11),(-.05,-.17),(.06,-.17),(.14,-.1)]:
        sphere('Toe',x+ox*scale,y,z+oz*scale,.085*scale,.018,.09*scale,c)
def bed(x,z,mat,cushion):
    box('Rounded oak plinth',x,.12,z,1.30,.16,.99,'oak',.075)
    box('Upholstered bed',x,.24,z,1.41,.23,1.06,mat,.11)
    box('Soft mattress',x,.35,z,1.21,.20,.85,cushion,.095)
    box('Padded back',x,.47,z-.43,1.34,.38,.23,mat,.11)
    for ox in [-.59,.59]:box('Padded arm',x+ox,.41,z-.04,.23,.30,.81,mat,.10)
    sphere('Pillow',x-.22,.48,z-.23,.55,.18,.31,'cream')
    paw(x+.22,.46,z+.07,mat,.65)

# Two genuinely climbable stair/perch structures with soft pads and sisal supports.
for side in [-1,1]:
    x=side*2.42
    for i,z in enumerate([-4.46,-5.04,-5.62,-6.20]):
        top=.39+i*.35
        box('Oak perch',x,top-.13,z,1.12,.17,.77,'oak',.055)
        box('Upholstered climbing pad',x,top-.045,z,1.04,.09,.70,'mint' if side<0 else 'blush',.04)
        for dx in [-.36,.36]:
            cyl('Wood support',x+dx,(top-.20)/2,z,.07,max(.15,top-.20),'dark')
        if i in (1,3):
            for band in range(9):
                ring('Sisal rope',x+.36,.16+band*(top-.20)/10,z,.078,.012,'cream')
    # Small hanging toy below platform, separate from cat walk route.
    cyl('Dangling cord',x-.30,.78,-5.62,.012,.34,'ink')
    sphere('Felt ball',x-.30,.58,-5.62,.23,.23,.23,'rose')
# Warm oval rug and original toy cluster in the middle of playroom.
cyl('Playroom woven rug',0,.069,-4.80,1.10,.027,'lavender')
ring('Playroom rug border',0,.087,-4.80,1.02,.023,'cream')
paw(-.35,.096,-4.80,'mint',1.1)
paw(.32,.096,-4.55,'rose',.85)
# Open hollow play tunnel, aligned on the X axis. The central corridor is walkable.
# A short ring shell with rounded cloth ribs (torus vertical around X).
for j in range(9):
    x=-.82+j*.205
    o=ring('Padded tunnel rib',x,.73,-5.86,.61,.072,'teal' if j%2==0 else 'mint')
    o.rotation_euler=(0,math.pi/2,0)
# Fabric roof and side walls as an open segmented arch, leave floor accessible.
for i in range(11):
    a=math.pi*i/10
    y=.73+.59*math.sin(a)
    z=-5.86+.59*math.cos(a)
    o=box('Tunnel fabric',0,y,z,1.65,.075,.22,'teal',.028)
    o.rotation_euler=(math.pi/2-a,0,0)
# Planter islands with flower clusters and curved wood edges.
for x,z in [(-2.42,4.20),(2.55,4.24)]:
    box('Garden planter',x,.18,z,1.12,.25,1.08,'oak',.075)
    box('Soil',x,.30,z,.97,.05,.94,'soil',.035)
    for j in range(6):
        a=j*math.tau/6
        px,pz=x+.33*math.cos(a),z+.33*math.sin(a)
        cyl('Flower stem',px,.44,pz,.028,.31,'leaf')
        for k in range(5):
            b=k*math.tau/5
            sphere('Flower petal',px+.075*math.cos(b),.61,pz+.075*math.sin(b),.12,.075,.12,'rose' if j%2 else 'gold')
        sphere('Flower center',px,.64,pz,.09,.07,.09,'cream')
    sphere('Garden foliage',x,.47,z,.39,.40,.39,'leaf2')
# Low stepping stones through the garden, intentionally traversable.
for i in range(4):
    cyl('Garden stepping stone',(-1)**i*.16,.067,3.13+i*.67,.34,.025,'light')
# Fences around outer garden edge. Continuous low visual boundary, no obstruction inside.
for side in [-1,1]:
    for i in range(7):
        z=2.9+i*.44
        box('Garden fence post',side*3.68,.43,z,.14,.78,.14,'cream',.035)
    for y in [.32,.64]:
        box('Fence rail',side*3.68,y,4.22,.10,.10,2.85,'light',.025)
for i in range(16):
    x=-3.6+i*.48
    box('Garden fence post',x,.43,5.72,.14,.78,.14,'cream',.035)
for y in [.32,.64]:
    box('Fence rail',0,y,5.72,7.48,.10,.10,'light',.025)
# Merge by material to keep draw calls low.
mesh_objects=list(o for o in bpy.context.scene.objects if o.type=='MESH')
for material in mats.values():
    objs=[o for o in bpy.context.scene.objects if o.type=="MESH" and o.data.materials and o.data.materials[0]==material]
    if not objs:continue
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    bpy.ops.object.join()
    bpy.context.object.name='Annex_'+material.name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
out=Path.cwd()/'whiskerwood_godot/assets/models/shelter/annex.glb'
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_apply=True,export_yup=True,export_materials='EXPORT')
print('EXPORTED',out,out.stat().st_size)
