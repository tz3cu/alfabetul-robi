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
    exported=trimesh.exchange.gltf.export_gltf(target)
    doc=json.loads(exported["model.gltf"])
    for buffer in doc.get("buffers",[]):
        buffer["uri"]="data:application/octet-stream;base64,"+base64.b64encode(exported[buffer["uri"]]).decode("ascii")
    (OUT/filename).write_text(json.dumps(doc,separators=(",",":")),encoding="utf-8")

# Robo: rounded pearl helmet, turquoise body, luminous eyes and raised waving hand.
sphere(scene,"Torso",(0,.38,0),(.62,.68,.48),TEAL,4)
sphere(scene,"Helmet",(0,1.42,.02),(.78,.70,.60),WHITE,4)
sphere(scene,"Face screen",(0,1.36,.525),(.59,.43,.12),DARK,3)
for x in (-.23,.23):
    sphere(scene,"Blue eye",(x,1.48,.635),(.115,.145,.055),BLUE,3)
    sphere(scene,"Eye sparkle",(x-.025,1.535,.681),(.035,.045,.018),WHITE,2)
for i in range(7):
    x=-.13+i*.043; y=1.18+.07*(1-(x/.13)**2)
    sphere(scene,"Smile",(x,y,.646),(.023,.023,.018),PINK,2)
rod(scene,"Antenna",(0,2.04,0),(0,2.22,0),.055,TEAL)
sphere(scene,"Orange antenna tip",(0,2.30,0),(.13,.13,.13),ORANGE)
rod(scene,"Left arm",(-.53,.70,0),(-.83,.43,.05),.13,WHITE)
sphere(scene,"Left hand",(-.88,.39,.05),(.16,.16,.15),ORANGE)
rod(scene,"Raised right arm",(.53,.70,0),(.82,.96,.08),.13,WHITE)
sphere(scene,"Waving hand",(.86,1.04,.08),(.17,.17,.16),WHITE)
for x in (-.32,.32):
    rod(scene,"Leg",(x,0,0),(x,-.18,0),.12,WHITE)
    sphere(scene,"Foot",(x,-.23,.08),(.24,.14,.31),TEAL)
sphere(scene,"Chest badge",(0,.48,.49),(.22,.22,.07),ORANGE)
sphere(scene,"Heart left",(-.06,.51,.57),(.075,.08,.05),PINK)
sphere(scene,"Heart right",(.06,.51,.57),(.075,.08,.05),PINK)
OUT.mkdir(parents=True,exist_ok=True)
save_scene(scene,"robo.gltf")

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
save_scene(plane,"airplane.gltf")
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
    save_scene(letter_scene,"letter_"+letter+".gltf")
print("Generated five rounded 3D letter toys.")
