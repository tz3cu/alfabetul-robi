import base64, json
from pathlib import Path
import numpy as np
import trimesh

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets"
scene = trimesh.Scene()

def mat(name, color, metallic=0.0, rough=0.3):
    return trimesh.visual.material.PBRMaterial(name=name, baseColorFactor=color, metallicFactor=metallic, roughnessFactor=rough)

WHITE = mat("Pearl white", [0.94,0.98,1,1], .08, .24)
TEAL = mat("Robo turquoise", [.04,.72,.70,1], .15, .28)
ORANGE = mat("Warm orange", [1,.48,.20,1], .05, .28)
BLUE = mat("Glowing blue eyes", [.08,.55,.98,1], .25, .12)
DARK = mat("Face visor", [.025,.09,.15,1], .1, .18)
PINK = mat("Smile", [1,.38,.35,1], 0, .4)

def sphere(target, name, pos, scale, material, detail=3):
    m=trimesh.creation.icosphere(subdivisions=detail, radius=1)
    m.apply_scale(scale); m.apply_translation(pos)
    m.visual=trimesh.visual.TextureVisuals(material=material)
    target.add_geometry(m,node_name=name,geom_name=name)

def rod(target,name,a,b,r,material):
    a,b=np.asarray(a,float),np.asarray(b,float); d=b-a
    m=trimesh.creation.cylinder(radius=r,height=float(np.linalg.norm(d)),sections=24)
    m.apply_transform(trimesh.geometry.align_vectors([0,0,1],d)); m.apply_translation((a+b)/2)
    m.visual=trimesh.visual.TextureVisuals(material=material)
    target.add_geometry(m,node_name=name,geom_name=name)

def save_scene(target, filename):
    # Binary GLB keeps geometry and materials self-contained for the native renderer.
    binary = trimesh.exchange.gltf.export_glb(target)
    (OUT / filename).write_bytes(binary)

# Robo: premium toy-like mascot with layered pearl shell, expressive face and detailed limbs.
# All parts are separate named meshes so the model can later be rigged in Blender.
def capsule(target, name, a, b, radius, material):
    a,b=np.asarray(a,float),np.asarray(b,float)
    direction=b-a
    length=float(np.linalg.norm(direction))
    shaft=trimesh.creation.cylinder(radius=radius,height=length,sections=48)
    shaft.apply_transform(trimesh.geometry.align_vectors([0,0,1],direction))
    shaft.apply_translation((a+b)/2)
    shaft.visual=trimesh.visual.TextureVisuals(material=material)
    target.add_geometry(shaft,node_name=name+" shaft",geom_name=name+" shaft")
    sphere(target,name+" joint A",a,(radius,radius,radius),material,3)
    sphere(target,name+" joint B",b,(radius,radius,radius),material,3)

# Rounded torso and separate belly shell.
sphere(scene,"Torso pearl shell",(0,.40,0),(.66,.72,.52),WHITE,5)
sphere(scene,"Turquoise belly panel",(0,.37,.465),(.49,.48,.105),TEAL,4)
sphere(scene,"Neck collar",(0,.94,0),(.30,.16,.29),ORANGE,3)
# Oversized helmet with cheek-side ear caps.
sphere(scene,"Helmet pearl shell",(0,1.52,.015),(.82,.73,.64),WHITE,5)
sphere(scene,"Left ear cap",(-.78,1.48,0),(.15,.22,.20),TEAL,4)
sphere(scene,"Right ear cap",(.78,1.48,0),(.15,.22,.20),TEAL,4)
# Deep curved-looking visor with layered glass rim.
sphere(scene,"Visor teal rim",(0,1.52,.505),(.665,.475,.205),TEAL,4)
sphere(scene,"Glossy dark face glass",(0,1.53,.565),(.615,.425,.17),DARK,5)
# Big expressive eyes: white sclera, blue irises, dark pupils and two highlights.
for x in (-.245,.245):
    sphere(scene,"Eye white",(x,1.62,.704),(.175,.205,.075),WHITE,4)
    sphere(scene,"Iris electric blue",(x+.018,1.615,.766),(.112,.142,.052),BLUE,4)
    sphere(scene,"Pupil deep navy",(x+.025,1.61,.808),(.060,.090,.026),DARK,3)
    sphere(scene,"Eye main sparkle",(x-.018,1.675,.831),(.035,.045,.018),WHITE,3)
    sphere(scene,"Eye micro sparkle",(x+.055,1.575,.832),(.016,.020,.012),WHITE,2)
# Curved smiling mouth built as a smooth sequence of tiny rounded segments.
smile_points=[]
for t in np.linspace(-1,1,13):
    smile_points.append((float(t*.17),float(1.34-.075*(1-t*t)),.735))
for idx,(a,b) in enumerate(zip(smile_points[:-1],smile_points[1:])):
    capsule(scene,"Smile curve "+str(idx),a,b,.018,PINK)
# Soft blush discs on the visor.
for x in (-.43,.43):
    sphere(scene,"Rosy cheek",(x,1.38,.69),(.075,.045,.025),PINK,3)
# Antenna with a metallic collar and orange luminous-looking tip.
capsule(scene,"Antenna stem",(0,2.13,0),(0,2.34,0),.052,TEAL)
sphere(scene,"Antenna collar",(0,2.13,0),(.105,.055,.105),ORANGE,3)
sphere(scene,"Antenna orange orb",(0,2.43,0),(.145,.145,.145),ORANGE,5)
sphere(scene,"Antenna highlight",(-.045,2.48,.105),(.038,.038,.025),WHITE,3)
# Articulated shoulders, arms and hands; raised right arm reads as a friendly wave.
for x in (-.60,.60):
    sphere(scene,"Shoulder joint",(x,.78,0),(.19,.19,.19),ORANGE,4)
capsule(scene,"Left upper arm",(-.60,.78,0),(-.83,.55,.06),.125,WHITE)
capsule(scene,"Left forearm",(-.83,.55,.06),(-.91,.37,.12),.105,TEAL)
sphere(scene,"Left palm",(-.92,.31,.14),(.17,.14,.12),WHITE,4)
for j in range(3):
    dx=(j-1)*.085
    capsule(scene,"Left finger "+str(j),(-.92+dx,.30,.15),(-.94+dx,.19,.17),.042,WHITE)
capsule(scene,"Raised upper arm",(.60,.78,0),(.79,1.02,.04),.13,WHITE)
capsule(scene,"Raised forearm",(.79,1.02,.04),(.91,1.18,.08),.105,TEAL)
sphere(scene,"Waving palm",(.94,1.28,.09),(.17,.18,.12),WHITE,4)
for j in range(4):
    dx=(j-1.5)*.075
    capsule(scene,"Wave finger "+str(j),(.94+dx,1.36,.09),(.97+dx,1.53-(abs(j-1.5)*.035),.10),.043,WHITE)
# Short rounded legs and oversized toy boots.
for x in (-.34,.34):
    capsule(scene,"Leg", (x,.00,0),(x,-.23,.015),.13,WHITE)
    sphere(scene,"Turquoise boot",(x,-.29,.11),(.27,.16,.34),TEAL,4)
    sphere(scene,"Boot sole",(x,-.39,.12),(.25,.055,.30),ORANGE,3)
# Chest emblem: orange medallion and a clearly visible heart.
sphere(scene,"Chest medallion",(0,.43,.57),(.205,.205,.075),ORANGE,4)
sphere(scene,"Heart left lobe",(-.065,.47,.645),(.085,.085,.045),PINK,4)
sphere(scene,"Heart right lobe",(.065,.47,.645),(.085,.085,.045),PINK,4)
sphere(scene,"Heart point",(0,.375,.65),(.095,.105,.045),PINK,4)
# Tiny shoulder accents add visual finish.
for x in (-.60,.60):
    sphere(scene,"Shoulder accent",(x,.78,.15),(.055,.055,.035),ORANGE,3)

OUT.mkdir(parents=True,exist_ok=True)
save_scene(scene,"robo.glb")

# Small toy airplane for the lesson intro and the success fly-by.
plane=trimesh.Scene()
SKY=mat("Sky blue enamel",[.12,.56,.88,1],.22,.26)
NAVY=mat("Navy trim",[.06,.22,.42,1],.15,.3)
GOLD=mat("Orange details",[1,.48,.16,1],.1,.28)
GLASS=mat("Cockpit glass",[.35,.82,.98,1],.2,.16)
def box(name, extents, pos, material):
    m=trimesh.creation.box(extents=extents); m.apply_translation(pos)
    m.visual=trimesh.visual.TextureVisuals(material=material)
    plane.add_geometry(m,node_name=name,geom_name=name)
rod(plane,"Fuselage",(-1.25,0,0),(1.1,0,0),.22,SKY)
sphere(plane,"Rounded nose",(1.13,0,0),(.25,.22,.22),GOLD)
box("Main wings",(.78,.12,2.2),(-.05,0,0),SKY)
box("Tail wings",(.42,.10,.85),(-.98,.05,0),NAVY)
box("Vertical tail",(.48,.58,.12),(-.98,.27,0),GOLD)
sphere(plane,"Cockpit",(.42,.18,0),(.30,.16,.18),GLASS)
rod(plane,"Propeller shaft",(1.25,0,0),(1.43,0,0),.055,NAVY)
box("Propeller blade",(.08,.72,.10),(1.45,0,0),GOLD)
box("Propeller cross blade",(.08,.10,.72),(1.45,0,0),GOLD)
save_scene(plane,"airplane.glb")
print("Generated Robo and airplane 3D assets.")


# Chunky rounded 3D letter toys: each letter is its own lightweight GLB-compatible glTF scene.
LETTER_COLORS = {
    "a": mat("Coral enamel", [1,.32,.25,1], .08,.23),
    "v": mat("Honey yellow enamel", [1,.67,.12,1], .08,.23),
    "i": mat("Turquoise enamel", [.08,.73,.68,1], .08,.23),
    "o": mat("Ocean blue enamel", [.20,.48,.96,1], .08,.23),
    "n": mat("Lavender enamel", [.62,.40,.91,1], .08,.23),
}
def letter_bar(target, name, start, end, radius, material):
    start,end=np.asarray(start,float),np.asarray(end,float)
    direction=end-start
    length=float(np.linalg.norm(direction))
    mesh=trimesh.creation.cylinder(radius=radius,height=length,sections=32)
    mesh.apply_transform(trimesh.geometry.align_vectors([0,0,1],direction))
    mesh.apply_translation((start+end)/2)
    mesh.visual=trimesh.visual.TextureVisuals(material=material)
    target.add_geometry(mesh,node_name=name,geom_name=name)
    for idx,point in enumerate((start,end)):
        sphere(target,name+" rounded cap "+str(idx),point,(radius,radius,radius),material,2)

LETTER_SEGMENTS = {
    "a": [((-.48,-.55,0),(0,.60,0)),((0,.60,0),(.48,-.55,0)),((-.27,-.05,.02),(.27,-.05,.02))],
    "v": [((-.48,.55,0),(0,-.55,0)),((0,-.55,0),(.48,.55,0))],
    "i": [((-.30,.55,0),(.30,.55,0)),((0,.55,0),(0,-.55,0)),((-.30,-.55,0),(.30,-.55,0))],
    "o": [((-.32,.55,0),(.32,.55,0)),((.32,.55,0),(.32,-.55,0)),((.32,-.55,0),(-.32,-.55,0)),((-.32,-.55,0),(-.32,.55,0))],
    "n": [((-.40,-.55,0),(-.40,.55,0)),((-.40,.55,0),(.40,-.55,0)),((.40,-.55,0),(.40,.55,0))],
}
for letter, segments in LETTER_SEGMENTS.items():
    letter_scene=trimesh.Scene()
    for idx,(start,end) in enumerate(segments):
        letter_bar(letter_scene,letter.upper()+" stroke "+str(idx),start,end,.14,LETTER_COLORS[letter])
    # Small glossy highlights and a cheerful face on the front plane.
    face_y=-.18 if letter in ("a","v","n") else -.12
    for eye_x in (-.12,.12):
        sphere(letter_scene,"Eye white",(eye_x,face_y,.16),(.065,.075,.035),WHITE,2)
        sphere(letter_scene,"Blue pupil",(eye_x,face_y,.19),(.032,.042,.02),BLUE,2)
    sphere(letter_scene,"Happy cheek left",(-.27,face_y-.13,.12),(.055,.035,.025),PINK,2)
    sphere(letter_scene,"Happy cheek right",(.27,face_y-.13,.12),(.055,.035,.025),PINK,2)
    save_scene(letter_scene,"letter_"+letter+".glb")
print("Generated five rounded 3D letter toys.")
