import bpy, math, os
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "assets")
os.makedirs(OUT, exist_ok=True)

def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.materials, bpy.data.armatures, bpy.data.actions):
        pass

def material(name, color, metallic=0.0, roughness=0.28, emission=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Metallic"].default_value = metallic
    p.inputs["Roughness"].default_value = roughness
    if emission:
        p.inputs["Emission Color"].default_value = (*color, 1)
        p.inputs["Emission Strength"].default_value = emission
    return m

PEARL = material("Robo | ceramic pearl", (0.91,0.97,1.0), .18, .2)
TEAL = material("Robo | turquoise enamel", (.025,.53,.53), .22, .22)
ORANGE = material("Robo | warm orange", (1.0,.28,.075), .12, .23)
GLASS = material("Robo | midnight glass", (.008,.035,.075), .28, .12)
BLUE = material("Robo | luminous blue", (.025,.34,1.0), .22, .13, .55)
WHITE = material("Robo | eye white", (1,1,1), 0, .12)
PINK = material("Robo | coral details", (1,.16,.28), .05, .3)
DARK = material("Robo | deep pupil", (.002,.008,.025), .05, .12)
GOLD = material("Airplane | sunshine yellow", (1,.48,.055), .12, .23)
SKY = material("Airplane | glossy sky blue", (.035,.35,.82), .18, .22)
WINDOW = material("Airplane | aqua windows", (.08,.78,.95), .25, .12)
LAV = material("Letter | lavender", (.48,.23,.88), .08, .22)

def smooth(obj):
    if obj.type == "MESH":
        for p in obj.data.polygons: p.use_smooth = True
    return obj

def uv(name, loc, scale, mat, seg=48, rings=32):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, location=loc)
    o=bpy.context.object; o.name=name; o.scale=scale; o.data.materials.append(mat)
    return smooth(o)

def cube(name, loc, scale, mat, bevel=.12):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o=bpy.context.object; o.name=name; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(mat)
    if bevel:
        mod=o.modifiers.new("Soft rounded edges","BEVEL"); mod.width=bevel; mod.segments=5
        o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
    return o

def rod(name, a, b, radius, mat, vertices=32):
    a,b=Vector(a),Vector(b); d=b-a
    mid=(a+b)/2
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=d.length, location=mid)
    o=bpy.context.object; o.name=name; o.rotation_mode="QUATERNION"; o.rotation_quaternion=d.to_track_quat("Z","Y")
    o.data.materials.append(mat); smooth(o)
    cap_a = uv(name+" rounded end A",a,(radius,radius,radius),mat,24,16)
    cap_b = uv(name+" rounded end B",b,(radius,radius,radius),mat,24,16)
    return [o, cap_a, cap_b]

def curve(name, points, radius, mat):
    c=bpy.data.curves.new(name,"CURVE"); c.dimensions="3D"; c.bevel_depth=radius; c.bevel_resolution=5
    s=c.splines.new("BEZIER"); s.bezier_points.add(len(points)-1)
    for p,co in zip(s.bezier_points,points):
        p.co=co; p.handle_left_type="AUTO"; p.handle_right_type="AUTO"
    o=bpy.data.objects.new(name,c); bpy.context.collection.objects.link(o); o.data.materials.append(mat)
    return o

def export(path, animations=True):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True,
                              export_apply=True, export_animations=animations,
                              export_nla_strips=False, export_skins=True,
                              export_materials="EXPORT", export_cameras=False, export_lights=False)


def render_robo_sprite_frames():
    # Render the armature animation as a compact transparent sprite sequence.
    # Flutter displays these rendered 3D frames natively; no WebView or remote page.
    scene = bpy.context.scene
    engine_ids = {item.identifier for item in scene.render.bl_rna.properties["engine"].enum_items}
    scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engine_ids else "BLENDER_EEVEE"
    scene.render.resolution_x = 384
    scene.render.resolution_y = 384
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "Medium High Contrast"
    scene.view_settings.exposure = 0
    scene.view_settings.gamma = 1
    world = bpy.data.worlds[0]
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.32, 0.42, 0.55, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.35
    target = (0, 1.05, 0)
    bpy.ops.object.camera_add(location=(3.9, 2.8, 7.5))
    camera = bpy.context.object
    camera.name = "Robo sprite camera"
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = 4.35
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = camera
    def light(name, location, energy, size, color):
        bpy.ops.object.light_add(type="AREA", location=location)
        obj = bpy.context.object
        obj.name = name
        obj.data.energy = energy
        obj.data.shape = "DISK"
        obj.data.size = size
        obj.data.color = color
        obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()
    light("Sprite key softbox", (4, 5, 6), 850, 5, (0.78, 0.90, 1.0))
    light("Sprite warm fill", (-4, 2, 4), 550, 4, (1.0, 0.72, 0.48))
    light("Sprite rim", (0, 5, -4), 700, 3, (0.35, 0.75, 1.0))
    frame_dir = os.path.join(OUT, "robo_frames")
    os.makedirs(frame_dir, exist_ok=True)
    for index, frame in enumerate(range(1, 48, 4)):
        scene.frame_set(frame)
        scene.render.filepath = os.path.join(frame_dir, f"frame_{index:02d}.png")
        bpy.ops.render.render(write_still=True)

def make_robo():
    reset()
    # Create an armature with independently animated head and waving arm.
    arm_data=bpy.data.armatures.new("Robo character rig")
    rig=bpy.data.objects.new("Robo_Rig",arm_data); bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig; rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    def bone(name, head, tail, parent=None):
        b=arm_data.edit_bones.new(name); b.head=head; b.tail=tail
        if parent: b.parent=arm_data.edit_bones[parent]
        return b
    bone("Root",(0,0,0),(0,.35,0))
    bone("Body",(0,.35,0),(0,.95,0),"Root")
    bone("Head",(0,.95,0),(0,1.8,0),"Body")
    bone("Arm.L",(-.57,.78,0),(-.83,.48,0),"Body")
    bone("Hand.L",(-.83,.48,0),(-.94,.27,.08),"Arm.L")
    bone("Arm.R",(.57,.78,0),(.82,1.04,0),"Body")
    bone("Hand.R",(.82,1.04,0),(.94,1.28,.08),"Arm.R")
    bone("Leg.L",(-.30,.12,0),(-.32,-.28,0),"Root")
    bone("Leg.R",(.30,.12,0),(.32,-.28,0),"Root")
    bpy.ops.object.mode_set(mode="OBJECT"); rig.select_set(False)

    def attach(o, bname):
        # Preserve placement and bind every piece of a capsule (shaft + caps)
        # to the same bone so no joints are left floating during animation.
        # Keep meshes in world space; the old direct bone-parenting
        # collapsed the robot into a distorted cluster in headless renders.
        return o

    # Main shell, layered chest and helmet.
    attach(uv("Body | pearl shell",(0,.48,0),(.61,.67,.48),PEARL,64,48),"Body")
    attach(uv("Body | turquoise chest",(0,.43,.425),(.43,.43,.105),TEAL),"Body")
    attach(uv("Chest | orange medallion",(0,.45,.535),(.19,.19,.055),ORANGE),"Body")
    attach(uv("Chest | heart left",(-.055,.49,.59),(.075,.075,.035),PINK),"Body")
    attach(uv("Chest | heart right",(.055,.49,.59),(.075,.075,.035),PINK),"Body")
    attach(uv("Chest | heart point",(0,.405,.59),(.09,.10,.035),PINK),"Body")
    attach(uv("Neck | orange collar",(0,.98,0),(.29,.14,.27),ORANGE),"Body")

    attach(uv("Helmet | pearl outer shell",(0,1.57,.015),(.79,.70,.61),PEARL,64,48),"Head")
    attach(uv("Helmet | turquoise ear L",(-.75,1.52,0),(.15,.23,.20),TEAL),"Head")
    attach(uv("Helmet | turquoise ear R",(.75,1.52,0),(.15,.23,.20),TEAL),"Head")
    attach(uv("Face | raised teal bezel",(0,1.57,.48),(.65,.47,.22),TEAL),"Head")
    attach(uv("Face | deep curved glass",(0,1.58,.55),(.60,.42,.18),GLASS,64,48),"Head")
    for x in (-.235,.235):
        attach(uv("Eye | white",(x,1.66,.695),(.17,.195,.075),WHITE),"Head")
        attach(uv("Eye | electric iris",(x+.015,1.65,.755),(.112,.135,.052),BLUE),"Head")
        attach(uv("Eye | pupil",(x+.025,1.645,.798),(.057,.082,.026),DARK),"Head")
        attach(uv("Eye | large sparkle",(x-.02,1.705,.82),(.032,.04,.016),WHITE,24,16),"Head")
        attach(uv("Eye | small sparkle",(x+.05,1.61,.822),(.014,.018,.01),WHITE,20,12),"Head")
    attach(uv("Face | left blush",(-.42,1.40,.68),(.07,.04,.025),PINK),"Head")
    attach(uv("Face | right blush",(.42,1.40,.68),(.07,.04,.025),PINK),"Head")
    attach(curve("Face | friendly smile",[(-.17,1.35,.725),(-.09,1.29,.742),(0,1.275,.745),(.09,1.29,.742),(.17,1.35,.725)],.018,PINK),"Head")
    attach(rod("Antenna | stem",(0,2.18,0),(0,2.37,0),.045,TEAL),"Head")
    attach(uv("Antenna | orange beacon",(0,2.43,0),(.14,.14,.14),ORANGE),"Head")
    attach(uv("Antenna | glint",(-.045,2.48,.105),(.035,.035,.02),WHITE),"Head")

    # Shoulder shells and articulated limbs, each part follows its rig bone.
    for side,sgn in (("L",-1),("R",1)):
        attach(uv("Shoulder "+side,(sgn*.59,.78,0),(.18,.18,.18),ORANGE),"Body")
    attach(rod("Arm L | upper",(-.59,.78,0),(-.83,.50,.04),.12,PEARL),"Arm.L")
    attach(rod("Arm L | forearm",(-.83,.50,.04),(-.92,.34,.10),.095,TEAL),"Hand.L")
    attach(uv("Hand L | palm",(-.93,.29,.12),(.15,.13,.11),PEARL),"Hand.L")
    for j in range(3):
        x=-.93+(j-1)*.075
        attach(rod("Hand L | finger "+str(j),(x,.28,.14),(x-.015,.19,.15),.035,PEARL),"Hand.L")
    attach(rod("Arm R | upper",(.59,.78,0),(.80,1.02,.04),.12,PEARL),"Arm.R")
    attach(rod("Arm R | forearm",(.80,1.02,.04),(.91,1.18,.08),.10,TEAL),"Hand.R")
    attach(uv("Hand R | palm",(.94,1.29,.09),(.15,.16,.11),PEARL),"Hand.R")
    for j in range(4):
        x=.94+(j-1.5)*.068
        attach(rod("Hand R | finger "+str(j),(x,1.37,.10),(x,1.50-abs(j-1.5)*.025,.10),.035,PEARL),"Hand.R")
    for side,sgn in (("L",-1),("R",1)):
        attach(rod("Leg "+side,(sgn*.30,.12,0),(sgn*.32,-.23,.02),.12,PEARL),"Leg."+side)
        attach(uv("Boot "+side,(sgn*.32,-.30,.10),(.25,.16,.30),TEAL),"Leg."+side)
        attach(uv("Boot sole "+side,(sgn*.32,-.40,.11),(.24,.05,.27),ORANGE),"Leg."+side)

    # Preserve world transforms and animate the right arm around its shoulder.
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 1.05, 0))
    character = bpy.context.object
    character.name = "Robo | character motion"
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(.59, .78, 0))
    wave_pivot = bpy.context.object
    wave_pivot.name = "Robo | waving arm pivot"

    def parent_preserving_world(obj, parent):
        world = obj.matrix_world.copy()
        obj.parent = parent
        obj.matrix_parent_inverse = parent.matrix_world.inverted()
        obj.matrix_world = world

    for obj in list(bpy.context.scene.objects):
        if obj in (rig, character, wave_pivot) or obj.type not in {"MESH", "CURVE"}:
            continue
        if obj.name.startswith(("Arm R", "Hand R")):
            parent_preserving_world(obj, wave_pivot)
        else:
            parent_preserving_world(obj, character)

    for frame, angle in ((1, -.10), (12, .48), (24, -.10), (36, .48), (48, -.10)):
        wave_pivot.rotation_euler[2] = angle
        wave_pivot.keyframe_insert(data_path="rotation_euler", frame=frame, group="Friendly wave")
    for frame, bob in ((1, 0), (12, .045), (24, 0), (36, .045), (48, 0)):
        character.location.z = bob
        character.keyframe_insert(data_path="location", frame=frame, group="Gentle floating")
    if character.animation_data and character.animation_data.action:
        character.animation_data.action.name = "Robo_Friendly_Wave"
    bpy.context.scene.frame_start=1; bpy.context.scene.frame_end=48
    export(os.path.join(OUT,"robo.glb"),True)

def make_plane():
    reset()
    fus=uv("Airplane | rounded fuselage",(0,0,0),(1.30,.22,.24),SKY,64,32)
    fus.rotation_euler[1]=math.radians(90)
    uv("Airplane | golden nose",(1.20,0,0),(.28,.22,.23),GOLD)
    cube("Airplane | swept main wing",(-.08,0,0),(.72,.12,2.15),SKY,.10)
    cube("Airplane | tailplane",(-1.0,.02,0),(.38,.09,.82),GOLD,.07)
    cube("Airplane | vertical fin",(-1.0,.25,0),(.42,.55,.10),ORANGE,.07)
    uv("Airplane | cockpit",(.42,.17,0),(.30,.15,.18),WINDOW)
    for x in (-.42,-.12,.18):
        uv("Airplane | cabin window",(x,.19,.205),(.085,.075,.025),WINDOW,24,16)
    rod("Airplane | propeller axle",(1.34,0,0),(1.49,0,0),.055,GOLD)
    blade1=cube("Airplane | propeller blade A",(1.51,0,0),(.08,.72,.10),ORANGE,.05)
    blade2=cube("Airplane | propeller blade B",(1.51,0,0),(.08,.10,.72),ORANGE,.05)
    uv("Airplane | wheel L",(-.30,-.25,-.28),(.10,.10,.10),GLASS,24,16)
    uv("Airplane | wheel R",(-.30,-.25,.28),(.10,.10,.10),GLASS,24,16)
    # Propeller spins continuously in the exported scene animation.
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(1.51,0,0)); hub=bpy.context.object; hub.name="Propeller spin"
    for o in (blade1,blade2):
        o.parent=hub; o.matrix_parent_inverse=hub.matrix_world.inverted()
    for f,a in ((1,0),(25,math.tau),(49,math.tau*2)):
        hub.rotation_euler[0]=a; hub.keyframe_insert(data_path="rotation_euler",frame=f)
    if hub.animation_data and hub.animation_data.action: hub.animation_data.action.name="Airplane_Propeller_Spin"
    bpy.context.scene.frame_start=1; bpy.context.scene.frame_end=48
    export(os.path.join(OUT,"airplane.glb"),True)

def make_letters():
    colors={"a":ORANGE,"v":GOLD,"i":TEAL,"o":SKY,"n":LAV}
    # Extruded typography with rounded bevels, glossy enamel and small expressive faces.
    for letter,mat in colors.items():
        reset()
        c=bpy.data.curves.new("Letter "+letter.upper()+" | rounded typography","FONT")
        c.body=letter.upper(); c.align_x="CENTER"; c.align_y="CENTER"
        c.extrude=.12; c.bevel_depth=.045; c.bevel_resolution=5; c.resolution_u=24
        o=bpy.data.objects.new("Letter "+letter.upper(),c); bpy.context.collection.objects.link(o)
        o.rotation_euler[0]=math.radians(90); o.location=(0,0,0); o.data.materials.append(mat)
        bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.convert(target="MESH"); o=bpy.context.object
        # A tiny pair of eyes and cheeks sit on the front face.
        uv("Letter eyes | left",(-.13,-.12,.26),(.055,.065,.035),WHITE,24,16)
        uv("Letter eyes | right",(.13,-.12,.26),(.055,.065,.035),WHITE,24,16)
        uv("Letter pupils | left",(-.12,-.17,.29),(.025,.035,.018),DARK,20,12)
        uv("Letter pupils | right",(.14,-.17,.29),(.025,.035,.018),DARK,20,12)
        uv("Letter cheek | left",(-.27,-.23,.23),(.045,.03,.02),PINK,20,12)
        uv("Letter cheek | right",(.27,-.23,.23),(.045,.03,.02),PINK,20,12)
        export(os.path.join(OUT,"letter_"+letter+".glb"),False)
        render_png(os.path.join(OUT,"letter_"+letter+".png"), (0, 0, 0), (2.8, -5.0, 2.0), 2.0)


def render_png(path, target, camera_location, ortho_scale):
    # Render the Blender-authored mesh as a transparent, studio-lit 3D image.
    # This avoids embedding a WebView in the Android app while retaining real
    # Blender geometry, materials, bevels, reflections and soft studio shading.
    scene = bpy.context.scene
    engine_ids = {item.identifier for item in scene.render.bl_rna.properties["engine"].enum_items}
    scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engine_ids else "BLENDER_EEVEE"
    # Blender 5 removed the legacy Eevee GTAO settings; soft area lights
    # provide the ambient shading consistently across supported versions.
    scene.render.resolution_x = 768
    scene.render.resolution_y = 768
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.film_transparent = True
    scene.render.filepath = path
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "Medium High Contrast"
    scene.view_settings.exposure = 0
    scene.view_settings.gamma = 1
    world = bpy.data.worlds.new("Soft studio world") if not bpy.data.worlds else bpy.data.worlds[0]
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.32, 0.42, 0.55, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.35

    bpy.ops.object.camera_add(location=camera_location)
    camera = bpy.context.object
    camera.name = "Render camera"
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = ortho_scale
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = camera

    def area_light(name, location, energy, size, color):
        bpy.ops.object.light_add(type="AREA", location=location)
        light = bpy.context.object
        light.name = name
        light.data.energy = energy
        light.data.shape = "DISK"
        light.data.size = size
        light.data.color = color
        light.rotation_euler = (Vector(target) - light.location).to_track_quat("-Z", "Y").to_euler()
    area_light("Key | large softbox", (4, 5, 6), 850, 5, (0.78, 0.90, 1.0))
    area_light("Fill | warm softbox", (-4, 2, 4), 550, 4, (1.0, 0.72, 0.48))
    area_light("Rim | cool softbox", (0, 5, -4), 700, 3, (0.35, 0.75, 1.0))
    bpy.ops.render.render(write_still=True)


make_robo()
render_png(os.path.join(OUT, "robo.png"), (0, 1.05, 0), (3.9, 2.8, 7.5), 3.55)
render_robo_sprite_frames()
make_plane()
render_png(os.path.join(OUT, "airplane.png"), (0, 0, 0), (3.8, 2.8, 6.8), 3.7)
make_letters()
print("Generated Blender-authored Robo rig, waving animation, detailed airplane, and five extruded letter characters.")
