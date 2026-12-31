extends Node2D
## A rooted rigid-part skeleton: five leaves, one or two neck/head/jaw
## chains. The left head uses the same right-facing paint under a mirrored
## neck bone, never a duplicated full plant picture.
const FOLDER := "res://assets/combat/double_chomper_"
const PlantSpring := preload("res://scripts/ui/plant_spring.gd")
const NAMES := ["root", "neck", "upper", "lower"]
# Cancel the rig's idle angles where the two portrait cutouts meet.
const PAIR_UPPER := 0.056
const PAIR_LOWER := 0.17
# Trace the two ink seams on the original 520 x 224 rosette. The middle
# leaf sits behind both side leaves. Only the two near leaves cross the stem.
const HEART := Vector2(264, 170)
const FRONT_EDGE := [
	Vector2(0,130), Vector2(48,130), Vector2(68,111), Vector2(92,96),
	Vector2(122,85), Vector2(156,81), Vector2(184,82), Vector2(209,89),
	Vector2(231,100), Vector2(248,117), Vector2(259,138), Vector2(264,152),
	Vector2(270,137), Vector2(281,117), Vector2(305,99), Vector2(334,88),
	Vector2(366,82), Vector2(391,82), Vector2(423,87), Vector2(449,95),
	Vector2(475,112), Vector2(499,128), Vector2(520,128)]
const BACK_EDGE := [
	Vector2(0,0), Vector2(206,0), Vector2(206,41), Vector2(225,58),
	Vector2(245,75), Vector2(258,101), Vector2(264,123), Vector2(271,101),
	Vector2(284,77), Vector2(306,57), Vector2(334,43), Vector2(334,0), Vector2(520,0)]
const LEAVES := ["BackCenter", "BackLeft", "BackRight", "FrontLeft", "FrontRight"]
static var cutouts: Dictionary = {}
var body_hit := {}
var skeleton: Skeleton2D
var root_bone: Bone2D
var leaves: Array[Bone2D] = []
var mood := ""
var feeling := 0.0
var attention := Vector2.ZERO
var heads: Array[Dictionary] = []
var parts: Array[Sprite2D] = []

static func available() -> bool:
	for kind: String in NAMES:
		if not cutouts.has(kind) and not ResourceLoader.exists(FOLDER + kind + ".png"): return false
	return true

static func art(kind: String) -> Texture2D:
	if not cutouts.has(kind): cutouts[kind] = load(FOLDER + kind + ".png") as Texture2D
	return cutouts[kind]

# Keep a narrow overlap underneath the ink so independently bending blades
# never expose the lawn. This runs only on first use, across all plants.
static func _separate(paint: Image, edge: Array, overlap: int) -> Image:
	var behind := paint.duplicate() as Image
	for i in range(1, edge.size()):
		var a: Vector2 = edge[i-1]
		var b: Vector2 = edge[i]
		for x in range(int(a.x), int(b.x)):
			var y := roundi(remap(x, a.x, b.x, a.y, b.y))
			if y > 0:
				paint.fill_rect(Rect2i(x, 0, 1, y), Color.TRANSPARENT)
				y += overlap
			behind.fill_rect(Rect2i(x, y, 1, behind.get_height() - y), Color.TRANSPARENT)
	return behind

static func _cache_leaves() -> void:
	if cutouts.has(LEAVES[0]): return
	var front := art("root").get_image()
	front.convert(Image.FORMAT_RGBA8)
	var back := _separate(front, FRONT_EDGE, 18)
	var center := _separate(back, BACK_EDGE, 26)
	center.fix_alpha_edges()
	cutouts[LEAVES[0]] = ImageTexture.create_from_image(center)
	for i in 4:
		var layer := back if i < 2 else front
		var left := 0 if i % 2 == 0 else int(HEART.x)
		var right := int(HEART.x) if left == 0 else layer.get_width()
		var piece := layer.get_region(Rect2i(left, 0, right - left, layer.get_height()))
		piece.fix_alpha_edges()
		cutouts[LEAVES[i+1]] = ImageTexture.create_from_image(piece)

func _leaf(index: int) -> void:
	var fit := 59.0 / art("root").get_width()
	var hinge := (HEART - anchor("root","foot")) * fit
	var leaf := _bone(root_bone, LEAVES[index], hinge, 19.0 if index == 0 else 29.5)
	leaf.set_bone_angle(-PI/2 if index == 0 else (PI if index % 2 == 1 else 0.0))
	leaves.append(leaf)
	var pivot := Vector2(0, HEART.y) if index in [2,4] else HEART
	_part(leaf, LEAVES[index], pivot, fit)

# Part anchors are expressed in original art coordinates, then converted into
# the same rig scale. All upper/lower jaws meet at one genuine hinge.
static func anchor(kind: String, key: String) -> Vector2:
	# Pixel anchors measured on the approved cutouts (never inferred from
	# unrelated portrait dimensions): root 520x224, neck 239x549,
	# upper 552x427, lower 488x248. Both jaw pivots coincide.
	return {
		"root:foot":Vector2(260,214),
		"neck:foot":Vector2(45,480), "neck:top":Vector2(207,42),
		"upper:hinge":Vector2(164,395), "lower:hinge":Vector2(40,43)
	}.get(kind+":"+key, art(kind).get_size()*0.5)

func build(extent: Vector2, dual := true) -> void:
	scale = Vector2.ONE * minf(extent.x / (94.0 if dual else 83.0), extent.y / (86.0 if dual else 82.0))
	skeleton = Skeleton2D.new()
	skeleton.name = "DoubleChomperSkeleton"
	add_child(skeleton)
	root_bone = _bone(skeleton, "SharedRoot", Vector2.ZERO, 10.0)
	_cache_leaves()
	for i in 3: _leaf(i)
	for i in (2 if dual else 1):
		var facing := 1.0 if i==0 else -1.0
		var side := "Front" if i==0 else "Rear"
		# Fit the stem from the heart to the original jaw socket. Turn only
		# its paint, so the bite and the head keep their own orientation.
		var foot := leaves[0].position + Vector2(0.75 * facing if dual else 0.0, 0.0)
		var socket := (Vector2(21,-51) if i == 0 else Vector2(19,-46)) if dual else Vector2(-5,-41)
		var reach := socket - Vector2(foot.x * facing, foot.y)
		var neck := _bone(root_bone, side+"Neck", foot, reach.length())
		# The two inner bends need clearance when the heads sway inward.
		var proportion := Vector2(0.80 if dual else 1.0, 1.0)
		var neck_delta := (anchor("neck","top") - anchor("neck","foot")) * proportion
		neck.set_bone_angle(reach.angle())
		neck.scale = Vector2(facing, 1.0)
		neck.rest = neck.transform
		var neck_fit := reach.length() / neck_delta.length()
		# End the tapered tail inside the rosette, with a few pixels of
		# overlap below the pivot. Its thin free tip would poke out below.
		var base := anchor("neck","foot")
		var neck_paint := _part(neck,"neck",base,neck_fit)
		var visible_neck := AtlasTexture.new()
		visible_neck.atlas = art("neck")
		visible_neck.region = Rect2(0, 0, art("neck").get_width(), base.y + 5)
		visible_neck.filter_clip = true
		neck_paint.texture = visible_neck
		neck_paint.scale = proportion * neck_fit
		neck_paint.rotation = neck_delta.angle_to(reach)
		var extended := _long_stem(neck)
		var hinge := _bone(neck,side+"Head",reach, 22.0)
		var upper := _bone(hinge,side+"UpperJaw",Vector2.ZERO, 23.0)
		var lower := _bone(hinge,side+"LowerJaw",Vector2.ZERO, 24.0)
		var head_fit := (45.0 if dual else 59.0) / art("upper").get_width()
		# The paired jaws already include the tongue up to the back of
		# the throat. Only fill the narrow gap exposed when they rotate.
		var lining := _mouth_lining(hinge, head_fit, dual)
		var chin := _part(lower,"lower",anchor("lower","hinge"),head_fit)
		var crown := _part(upper,"upper",anchor("upper","hinge"),head_fit)
		if dual:
			var jaws := MintPlantCombatArt.pair_jaws()
			crown.texture = jaws[0]
			chin.texture = jaws[1]
			for part in [crown, chin]:
				part.offset = -MintPlantCombatArt.OPEN_HINGE
				part.scale = Vector2.ONE * head_fit * MintPlantCombatArt.OPEN_FIT
			crown.rotation = PAIR_UPPER
			chin.rotation = PAIR_LOWER
		lower.z_index = 1
		upper.z_index = 2
		heads.append({"lining":lining,"neck":neck,"head":hinge,"upper":upper,"lower":lower,"facing":facing,"foot":neck.position,
			"rest_head":hinge.position,"neck_paint":neck_paint,"extended":extended,"mouth_tip":head_fit*365.0,
			"crown":crown,"fit":head_fit,"open_texture":crown.texture,
			"open_offset":crown.offset,"open_transform":crown.transform})
	# Same canvas depth as the neck, after both stems but before the shell.
	_leaf(3)
	_leaf(4)

# The two jaw paintings stop at the teeth. Sample only the dark throat
# and tongue of the original portrait, behind both tooth rows.
func _mouth_lining(hinge: Bone2D, fit: float, dual: bool) -> Polygon2D:
	var lining := Polygon2D.new()
	lining.name = "MouthLining"
	lining.texture = MintPlantCombatArt.OPEN_PORTRAIT
	hinge.add_child(lining)
	if dual:
		lining.uv = PackedVector2Array([
			Vector2(182,203), Vector2(213,179), Vector2(236,195), Vector2(244,165),
			Vector2(275,180), Vector2(315,170), Vector2(319,227), Vector2(261,218), Vector2(196,215)])
		var patch := lining.uv
		for i in patch.size():
			patch[i] -= MintPlantCombatArt.OPEN_HINGE
		lining.polygon = patch
		lining.scale = Vector2.ONE * fit * MintPlantCombatArt.OPEN_FIT
		return lining
	lining.uv = PackedVector2Array([
		Vector2(197,201), Vector2(214,183), Vector2(235,195), Vector2(245,163),
		Vector2(274,182), Vector2(285,150), Vector2(306,167), Vector2(302,179),
		Vector2(301,194), Vector2(306,209), Vector2(316,222), Vector2(333,241),
		Vector2(319,252), Vector2(293,246), Vector2(268,258), Vector2(262,224),
		Vector2(232,239), Vector2(208,218)])
	lining.polygon = PackedVector2Array([
		Vector2(0,0), Vector2(49,-83), Vector2(104,-108), Vector2(158,-135),
		Vector2(222,-150), Vector2(300,-162), Vector2(267,-119), Vector2(236,-83),
		Vector2(218,-34), Vector2(221,10), Vector2(243,47), Vector2(302,110),
		Vector2(286,135), Vector2(240,134), Vector2(188,140), Vector2(151,129),
		Vector2(87,113), Vector2(42,67)])
	lining.scale = Vector2.ONE * fit
	return lining

# A long neck is a continuous curved stem between the actual grounded neck
# bone and movable head hinge. Three tapered layers preserve the painted
# olive edge, green core and soft highlight; never stretch a whole plant.
func _long_stem(parent: Node2D) -> Array[Line2D]:
	var layers: Array[Line2D] = []
	for width: float in [14.0,11.0,7.0,2.5]:
		var line := Line2D.new()
		line.width = width
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_NONE
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.antialiased = true
		var taper := Curve.new()
		taper.add_point(Vector2(0.0,0.80))
		taper.add_point(Vector2(0.20,1.0))
		taper.add_point(Vector2(0.76,0.86))
		taper.add_point(Vector2(1.0,0.65))
		line.width_curve = taper
		parent.add_child(line)
		line.hide()
		layers.append(line)
	return layers

func layers_count(h: Dictionary) -> int: return h.extended.size()

func _curve_stem(h: Dictionary, head_at: Vector2, gray: bool, hurt: float) -> void:
	var outline: PackedVector2Array = []
	var gleam: PackedVector2Array = []
	var c1 := Vector2(minf(48.0,head_at.x*0.24),-minf(67.0,35.0+head_at.x*0.10))
	var c2 := Vector2(head_at.x*0.72,head_at.y+17.0)
	for i in 29:
		var t := float(i)/28.0
		var point := Vector2.ZERO.bezier_interpolate(c1,c2,head_at,t)
		outline.append(point)
		gleam.append(point + Vector2(0.0,-1.9*sin(t*PI)))
	var colors := [Color("#3a531a"),Color("#72a539"),Color("#94be4c"),Color("#b8d36a")]
	for i in layers_count(h):
		var line: Line2D = h.extended[i]
		var color: Color = colors[i].lerp(Color.WHITE,clampf(hurt,0.0,1.0))
		if gray:
			var luminance := color.r*0.299+color.g*0.587+color.b*0.114
			color = Color(luminance,luminance,luminance)
		line.default_color = color
		line.points = gleam if i==3 else outline
		line.show()

func _bone(parent: Node, named: String, at: Vector2, length: float) -> Bone2D:
	var bone := Bone2D.new()
	bone.name = named
	# Explicit lengths are established before entering the tree so the
	# runtime never tries to infer them from not-yet-attached child bones.
	bone.set_autocalculate_length_and_angle(false)
	bone.set_length(length)
	bone.set_bone_angle(0.0)
	bone.position = at
	bone.rest = Transform2D(0.0,at)
	parent.add_child(bone)
	return bone

func _part(parent: Node2D, kind: String, pivot: Vector2, fit: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = kind.capitalize()+ "Paint"
	sprite.texture = art(kind)
	sprite.centered = false
	sprite.offset = -pivot
	sprite.scale = Vector2.ONE * fit
	parent.add_child(sprite)
	parts.append(sprite)
	return sprite

func response(manner: String, strength: float, toward: Vector2) -> void:
	mood = manner
	feeling = strength
	attention = toward

# An eyeless plant acts with a soft jaw, a recoil of the neck and a
# delayed rustle. The two mouths look towards a neighbour in turn.
func _gesture(clock: float, facing: float) -> Vector3:
	var weight := feeling * clampf(0.8 + attention.x * facing * 0.4,0.4,1.0)
	if weight <= 0.0: return Vector3.ZERO
	var wag := sin(clock*0.006)
	match mood:
		"hello","bloom","cheer": return Vector3(0.08 + 0.03*wag,0.09*wag,0.06)*weight
		"kill","blast": return Vector3(-0.09 + 0.04*wag,0.18+0.09*wag,0.12)*weight
		"threat": return Vector3(0.16,0.39,0.09)*weight
		"bite","hammer": return Vector3(-0.20,0.36,-0.12)*weight
		"lost","dug": return Vector3(0.20,-0.46,-0.10)*weight
	return Vector3.ZERO

func update_pose(plant: MintPlant, now: float, swallow_time: float, surface: Material, flash_time: float, jump: float, proj_scale_x := 1.0) -> void:
	position.y = -jump
	for sprite in parts:
		if sprite.material != surface: sprite.material = surface
	# Only the neck flexes when the body takes damage. A pumpkin may have
	# absorbed the hit that triggered the flash.
	var since := PlantSpring.body_age(plant, body_hit, now, flash_time)
	var hurt := 0.133 * MintPeaMotion.impact(since, {"settle":310.0})
	var last_snap := maxf(plant.front_chomp_bite_at,plant.rear_chomp_bite_at)
	var release := MintPeaMotion.impact(now-last_snap-90.0,{"settle":305.0}) if last_snap >= 0.0 else 0.0
	var leaf_clock := now + plant.cell.x*100.0 + plant.cell.y*74.0
	leaves[0].rotation = 0.027 * sin(leaf_clock * 0.004) + 0.038 * (release - hurt)
	for i in range(1, leaves.size()):
		var side := -1.0 if i % 2 == 1 else 1.0
		var phase := leaf_clock - 92.0 * (i - 1)
		var lift := 0.046*sin(phase*0.004) + _gesture(phase, side).z + 0.16*release - hurt
		if i <= 2: lift *= 0.86
		# Flex the tips around the common midrib without splitting its seam.
		leaves[i].transform = Transform2D(Vector2(1.0,-side*lift), Vector2.DOWN, leaves[i].rest.origin)
	for i in heads.size():
		var rear := i == 1
		var h: Dictionary = heads[i]
		var state: String = plant.rear_chomp_state if rear else plant.state
		var ready: float = plant.rear_chomp_ready_at if rear else plant.ready_at
		var bite_at: float = plant.rear_chomp_bite_at if rear else plant.front_chomp_bite_at
		var pressure: bool = plant.rear_chomp_pressure if rear else plant.front_chomp_pressure
		var sweep: Dictionary = plant.rear_chomp_sweep if rear else plant.front_chomp_sweep
		var age := now - bite_at if bite_at >= 0.0 else INF
		var clock := now + plant.cell.x * 180.0 + plant.cell.y * 117.0 + i * 410.0
		var breath := clock * (0.00324 if rear else 0.00353)
		var idle := 0.80 + 0.075 * sin(breath - 0.67)
		var drive := 0.055 * sin(breath) + 0.014 * sin(2.0*breath + 0.31)
		var gesture := _gesture(clock,h.facing)
		var engaged := not sweep.is_empty() or age < 245.0
		if engaged: gesture *= 1.0 - smoothstep(0.0,62.0,age)
		elif age < 410.0: gesture *= smoothstep(245.0,410.0,age)
		drive += gesture.x
		idle += gesture.y
		var opening := idle
		var belly := 0.0
		var swallow := 0.0
		if state == "digesting" or state == "swallowing":
			# Inflate only as the jaw locks. Fade the same pose into a
			# swallow, including when a checkpoint resumes mid-chew.
			if state == "swallowing":
				swallow = clampf(1.0 - (ready - now) / maxf(swallow_time, 1.0), 0.0, 1.0)
			var chew := smoothstep(133.0, 258.0, age) * (1.0 - smoothstep(0.0, 1.0, swallow))
			belly = (0.19 + 0.025 * sin(clock * 0.008)) * chew
			drive += 0.03 * sin(clock * 0.006) * chew - 0.18 * sin(swallow * PI)
			opening = lerpf(0.039 + 0.024 * sin(clock * 0.011), idle, smoothstep(0.32, 1.0, swallow))
		if sweep.is_empty() and age >= 0.0 and age < 245.0:
			var snap := smoothstep(0.0, 52.0, age)
			var lunge := smoothstep(0.0, 85.0, age) * (1.0 - smoothstep(85.0, 195.0, age))
			drive += 0.30 * lunge - 0.092 * sin(clampf((age - 118.0) / 127.0, 0.0, 1.0) * PI)
			opening = lerpf(idle, 1.30 if pressure else 1.42, snap) * (1.0 - smoothstep(82.0, 158.0, age))
			if pressure or state.is_empty():
				opening += idle * smoothstep(174.0, 245.0, age)
			else:
				opening += (0.039 + 0.024 * sin(clock * 0.011)) * smoothstep(158.0, 245.0, age)
		var neck: Bone2D = h.neck
		var head: Bone2D = h.head
		var upper: Bone2D = h.upper
		var lower: Bone2D = h.lower
		var facing: float = h.facing
		# Keep both basal pivots fixed. Mirror the whole local chain once,
		# so Godot never decomposes a negative X scale between frames.
		neck.transform = Transform2D(facing * (drive - hurt), Vector2(facing, 1.0), 0.0, h.foot)
		head.position = h.rest_head
		head.rotation = -drive * 0.25 + 0.033 * sin(breath - 0.84) * opening
		head.scale = Vector2(1.0 + belly * 0.65, 1.0 + belly)
		upper.rotation = -0.07 * opening
		lower.rotation = lerpf(-0.69, -0.04, opening)
		if not sweep.is_empty():
			_sweep_pose(h, plant, sweep, now, proj_scale_x, hurt, drive)
		# The outward sweep can already have a victim while the jaw is still wide.
		var full := state == "digesting" or state == "swallowing"
		var closed_for := age - (155.0 if sweep.is_empty() else MintPlantActions.CHOMP_EXTEND_MS + 45.0)
		var closed := full and closed_for >= 0.0 and swallow < 0.52
		var sleeve := closed and (rear or not plant.front_ate_plant) and swallow < 0.33
		_set_crown(h, closed, sleeve)
		if closed:
			head.rotation += 0.08 * sin(clock * 0.006) * smoothstep(0.0, 145.0, closed_for)
		# Follow the final jaw angles (including an extended bite), not the
		# attack timer: one jaw can swallow while its partner is still open.
		var lining: Polygon2D = h.lining
		var gap := lower.rotation - upper.rotation + 0.72
		lining.visible = not closed and gap > 0.02
		if lining.visible:
			if lining.material != surface: lining.material = surface
			if heads.size() == 2:
				var top := upper.rotation + PAIR_UPPER
				var bottom := lower.rotation + PAIR_LOWER
				lining.rotation = (top + bottom) * 0.5
				lining.scale.y = lining.scale.x * maxf(0.01, 1.1 + 3.1 * (bottom - top))
			else:
				lining.rotation = (lower.rotation + upper.rotation) * 0.5 - 0.19
				lining.scale.y = lining.scale.x * gap * 1.46
		MintPlantCombatArt.mouthful(head, sleeve, h.fit * MintPlantCombatArt.FULL_FIT,
			clock, closed_for, swallow, surface)
		# Blend the painted S-curve into the moving neck at both ends.
		# The extended stem always terminates at the same head hinge.
		var stretch := smoothstep(0.0,15.0,head.position.x - h.rest_head.x)
		h.neck_paint.modulate.a = 1.0 - stretch
		if stretch > 0.0: _curve_stem(h, head.position, plant.immortality_used, hurt)
		for line: Line2D in h.extended:
			line.modulate.a = stretch
			line.visible = stretch > 0.0

# Swap only the skin on the existing joint. A whole portrait here would
# also replace the shared roots, or reset the other head mid-bite.
func _set_crown(h: Dictionary, closed: bool, sleeve: bool) -> void:
	var crown: Sprite2D = h.crown
	var texture: Texture2D = MintPlantCombatArt.full_head(sleeve) if closed else h.open_texture
	if crown.texture == texture: return
	h.lower.visible = not closed
	crown.texture = texture
	crown.rotation = 0.0
	if sleeve:
		crown.offset = -MintPlantCombatArt.FULL_HINGE
		crown.scale = Vector2.ONE * h.fit * MintPlantCombatArt.FULL_FIT
	elif closed:
		crown.offset = -Vector2(440, 535)
		crown.scale = Vector2.ONE * h.fit * (552.0 / 856.0)
	else:
		crown.offset = h.open_offset
		crown.transform = h.open_transform

func _sweep_pose(h: Dictionary, plant: MintPlant, sweep: Dictionary, now: float, proj_scale_x: float, hurt: float, drive: float) -> void:
	var elapsed := now - float(sweep.start)
	var turn := MintPlantActions.CHOMP_EXTEND_MS
	var finish := turn + MintPlantActions.CHOMP_RETURN_MS
	var returning := smoothstep(turn, finish, elapsed)
	var carry := smoothstep(0.0, 52.0, elapsed) * (1.0 - smoothstep(finish - 52.0, finish, elapsed))
	var close := smoothstep(turn - 18.0, turn + 52.0, elapsed)
	var ate := bool(sweep.ate)
	var neck: Bone2D = h.neck
	var head: Bone2D = h.head
	var upper: Bone2D = h.upper
	var lower: Bone2D = h.lower
	var facing: float = h.facing
	# Follow the same outward crossing as the battle. Bend into the reach
	# and settle back to the current idle/digest pose at either endpoint.
	var distance := absf(float(sweep.mouth_x) - plant.bounds.get_center().x) * proj_scale_x / maxf(scale.x, 0.01)
	var rest: Vector2 = h.rest_head
	var reach := maxf(rest.x, distance - float(h.mouth_tip) - h.facing*float(h.foot.x))
	neck.transform = Transform2D(facing * (drive - hurt) * (1.0 - carry), Vector2(facing, 1.0), 0.0, h.foot)
	head.position.x = lerpf(rest.x,reach,carry)
	head.rotation = lerpf(head.rotation, lerpf(-0.03, 0.02, close), carry)
	var fullness := smoothstep(turn, turn + 100.0, elapsed) if ate else 0.0
	head.scale = Vector2.ONE.lerp(head.scale, fullness)
	var closed := 0.0 if ate else lerpf(0.19, 0.80, smoothstep(0.25, 1.0, returning))
	var opening := lerpf(1.35, closed, close)
	upper.rotation = lerpf(upper.rotation, -0.07 * opening, carry)
	lower.rotation = lerpf(lower.rotation, -0.69 + 0.65 * opening, carry)
