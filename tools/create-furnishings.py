"""Original Whiskerwood furniture kit. Run: blender -b -t 2 --python tools/create-furnishings.py"""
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
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,location=loc(x,y,z))
    o=bpy.context.object;o.scale=(w/2,d/2,h/2);o.rotation_euler=(rx,ry,rz)
    for p in o.data.polygons:p.use_smooth=True
    return finish(o,name,mat)
def cyl(name,x,y,z,rad,h,mat,r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=24,radius1=rad,radius2=rad if r2 is None else r2,depth=h,location=loc(x,y,z))
    o=bpy.context.object
    for p in o.data.polygons:p.use_smooth=len(p.vertices)==4
    return finish(o,name,mat)
def ring(name,x,y,z,major,minor,mat):
    bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=8,location=loc(x,y,z),major_radius=major,minor_radius=minor)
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
bed(-2.38,-1.50,'rose','blush')
bed(-2.33,1.26,'teal','mint')
# Cushioned round activity rug and paw detail.
cyl('Round woven rug',-1.66,.065,-.08,.89,.025,'lavender')
ring('Rug trim',-1.66,.084,-.08,.82,.025,'cream')
paw(-1.66,.09,-.05,'cream',1.6)
# Reception: solid panels, curved countertop, drawers, monitor, mug and plant.
x,z=2.38,-1.56
box('Reception cabinet',x,.47,z,1.97,.80,.62,'oak',.075)
box('Reception countertop',x,.91,z,2.12,.15,.82,'light',.055)
for i in range(3):
    cx=x-.62+i*.62
    box('Shaker door',cx,.49,z+.32,.55,.59,.075,'dark',.025)
    box('Door inset',cx,.49,z+.37,.43,.46,.046,'oak',.020)
    box('Brass pull',cx,.59,z+.40,.18,.05,.055,'gold',.018)
box('Monitor foot',x-.43,1.01,z,.31,.06,.23,'ink')
box('Monitor stand',x-.43,1.12,z,.09,.19,.08,'ink')
box('Monitor housing',x-.43,1.31,z,.51,.32,.10,'ink',.04)
box('Monitor display',x-.43,1.31,z+.06,.44,.25,.025,'blue',.025)
box('Keyboard',x-.42,1.005,z+.26,.41,.04,.16,'cream',.02)
cyl('Ceramic mug',x+.51,1.08,z+.08,.086,.16,'teal')
ring('Mug lip',x+.51,1.16,z+.08,.074,.014,'cream')
def plant(x,z,y,scale=1):
    cyl('Ceramic planter',x,y+.13*scale,z,.13*scale,.26*scale,'coral',.19*scale)
    cyl('Pot soil',x,y+.267*scale,z,.16*scale,.018*scale,'soil')
    for i in range(7):
        a=i*math.tau/7
        sphere('Plant leaf',x+math.cos(a)*.14*scale,y+.37*scale+(i%2)*.055*scale,z+math.sin(a)*.14*scale,.14*scale,.45*scale,.10*scale,'leaf2' if i%2 else 'leaf',rx=.6*math.sin(a),ry=.6*math.cos(a))
plant(x+.79,z-.16,.99,.7)
# Two open bookcases with softly rounded frames and authored supplies.
def shelf(x,z,width=1.42):
    for ox in [-width/2,width/2]:box('Shelf side',x+ox,.66,z,.12,1.24,.40,'oak',.035)
    for y in [.12,.52,.92,1.28]:box('Shelf board',x,y,z,width+.12,.09,.45,'light',.025)
    box('Shelf back',x,.67,z-.20,width,1.19,.08,'dark',.025)
    colors=['rose','teal','gold','blue','cream','lavender']
    for level,y in enumerate([.18,.58,.98]):
        for i in range(5):
            w=.15 if i%2 else .17; h=.23+((i+level)%3)*.04
            bx=x-width/2+.20+i*.20
            box('Book / supply carton',bx,y+h/2,z+.02,w,h,.24,colors[(i+level)%6],.02)
            box('Spine label',bx,y+h*.62,z+.15,w*.58,.05,.012,'cream',.004)
shelf(2.48,2.14)
shelf(-2.28,-2.14)
# Cat tower: sisal wrapped column, layered platforms, felt ball and little den.
x,z=-.64,1.46
box('Cat tower base',x,.13,z,1.02,.15,.92,'light',.075)
cyl('Sisal core',x,.67,z,.14,1.13,'dark')
for i in range(15):
    ring('Sisal band',x,.19+i*.064,z,.145,.023,'cream' if i%4==0 else 'oak')
box('Upper perch',x,1.28,z,1.04,.13,.76,'oak',.05)
box('Perch pad',x,1.37,z,.90,.13,.63,'teal',.055)
cyl('Dangling cord',x+.37,.99,z,.014,.52,'ink')
sphere('Felt toy',x+.37,.72,z,.22,.22,.22,'rose')
# A low entrance planter grouping.
plant(3.40,1.58,.06,.95)
plant(-3.12,2.22,.06,.72)
# Merge by material; few draw calls and individually editable procedural source.
mesh_objects=list(o for o in bpy.context.scene.objects if o.type=='MESH')
for material in mats.values():
    objs=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.data.materials and o.data.materials[0]==material]
    if not objs:continue
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    bpy.ops.object.join()
    bpy.context.object.name='Furnishings_'+material.name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
out=Path.cwd()/'whiskerwood_godot/assets/models/shelter/furnishings.glb'
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_apply=True,export_yup=True,export_materials='EXPORT')
print('EXPORTED',out,out.stat().st_size)
