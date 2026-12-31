extends Skeleton2D
## One skeleton per living plant. Work in the painted crop's pixel space, so
## a round face stays round even on a very tall or wide atlas tile. The body,
## launch sockets and thin mint outline all read this same pose.
const Sunflower := preload("res://scripts/ui/sunflower_motion.gd")
var bloom: Sunflower
var root_bone: Bone2D
var stem: Bone2D
var head: Bone2D
var front: Bone2D
var rear: Bone2D
var scoop: Bone2D
var leaf_left: Bone2D
var leaf_right: Bone2D
# Shared blade hinge (xy) and upper edge of the leaf fan (z). The fourth
# value controls travel: broad pea leaves are more flexible than a husk.
const LEAF_BIND := {
	"peashooter": Vector4(0.50, 0.92, 0.64, 1.0),
	# The stacked rear-firing portrait has a forward muzzle at y=0.70.
	# Start the leaf weights below its chin, on the small basal pair.
	"peashooter_threepeater": Vector4(0.50, 0.92, 0.73, 0.85),
	"peashooter_threepeater_split": Vector4(0.47, 0.93, 0.79, 0.78),
	"sunflower": Vector4(0.50, 0.93, 0.71, 1.08),
	"sunflower_twin": Vector4(0.46, 0.92, 0.64, 1.0),
	"corn_thrower": Vector4(0.66, 0.94, 0.68, 0.68),
	"watermelon": Vector4(0.60, 0.93, 0.73, 0.69)
}
var leaf_bind := Vector4.ZERO
var leaf_axes := Vector4.ZERO
var size := Vector2.ZERO
var pivot := Vector2.ZERO
var bend := Vector4.ZERO
var roll := Vector4.ZERO
var limb := Vector4.ZERO
var flex := Vector4.ZERO
var split := false
var active := false

func _joint(parent: Node, label: String, angle: float) -> Bone2D:
	var bone := Bone2D.new()
	bone.name = label
	bone.set_autocalculate_length_and_angle(false)
	bone.set_bone_angle(angle)
	parent.add_child(bone)
	return bone

func build(sprite: Sprite2D, corn: bool) -> void:
	name = "StemSkeleton"
	sprite.add_child(self)
	root_bone = _joint(self, "Root", -PI/2)
	stem = _joint(root_bone, "Stalk", -PI/2)
	head = _joint(stem, "Crown", -PI/2)
	front = _joint(head, "Front", 0.0)
	if corn:
		rear = _joint(head, "Rear", PI)
		scoop = _joint(rear, "Scoop", -2.75)

func _bind(bone: Bone2D, at: Vector2, length: float) -> void:
	bone.length = length
	bone.rest = Transform2D(0.0, at)
	bone.transform = bone.rest

func _bind_crop(sprite: Sprite2D, pin: Vector2, cup: Vector2) -> void:
	size = sprite.texture.get_size()
	position = sprite.get_rect().position
	pivot = pin
	_bind(root_bone, size * Vector2(0.5, 1.0), 0.12 * size.y)
	_bind(stem, Vector2(0.0, -root_bone.length), (0.88 - pin.y) * size.y)
	_bind(head, Vector2(0.0, -stem.length), size.y * 0.18)
	_bind(front, Vector2(0.19 * size.x, 0.0), size.x * 0.19)
	if leaf_left: _bind_leaves(leaf_bind)
	if rear:
		_bind(rear, Vector2(-0.19 * size.x, 0.0), size.x * 0.19)
	if scoop:
		_bind(scoop, (cup - pin) * size - rear.position, size.x * 0.34)

func pose(sprite: Sprite2D, spec: Dictionary, motion: Vector4, forked: bool,
		angle: float, cup: Vector4, swell: float, follow := Vector4(0, 0, 1, 1)) -> void:
	var pin := Vector2(0.5, float(spec.get("pivot_y", 0.37)))
	# The first display can precede the first action tick, which selects
	# the final portrait. Add the rear branch when it actually appears.
	if forked and rear == null:
		rear = _joint(head, "Rear", PI)
		size = Vector2.ZERO
	if sprite.texture.get_size() != size or pin != pivot:
		_bind_crop(sprite, pin, spec.get("limb_pivot", Vector2.ZERO))
	active = true
	split = forked
	# The stem inclines and shortens under pressure. The face follows a
	# little later, with a separate kick for each active shooting direction.
	var reach := head.rest.origin + Vector2(motion.w, motion.z) * size
	stem.rotation = atan2(reach.x, -reach.y)
	head.position = Vector2(0.0, -reach.length())
	head.rotation = angle - stem.rotation
	head.scale = Vector2(follow.z, follow.w) * swell
	var crown := root_bone.transform * stem.transform * head.transform
	var offset := crown.origin / size - pivot
	var to_head := crown.affine_inverse()
	front.position = front.rest.origin + to_head.basis_xform(Vector2(motion.x, follow.x) * size)
	var kick := crown.basis_xform(front.position - front.rest.origin) / size
	var back := Vector2.ZERO
	if rear:
		rear.position = rear.rest.origin + to_head.basis_xform(Vector2(motion.y, follow.y) * size)
		back = crown.basis_xform(rear.position - rear.rest.origin) / size
	bend = Vector4(kick.x, back.x, offset.y, offset.x)
	flex = Vector4(kick.y, back.y, -crown.y.x - crown.x.y, crown.y.y - crown.x.x)
	roll = Vector4(crown.x.x - 1.0, crown.x.y, size.x / size.y, pivot.y)
	limb = Vector4.ZERO
	if scoop:
		scoop.rotation = cup.z
		if cup.z != 0.0:
			var hinge := pivot + (rear.rest.origin + scoop.rest.origin) / size
			limb = Vector4(hinge.x, hinge.y, scoop.rotation, cup.w)

func _bind_leaves(binding: Vector4) -> void:
	leaf_bind = binding
	if not leaf_left:
		leaf_left = _joint(root_bone, "LeftLeaf", PI)
		leaf_right = _joint(root_bone, "RightLeaf", 0.0)
	var socket := Vector2(binding.x, binding.y) * size - root_bone.position
	_bind(leaf_left, socket, binding.x * size.x)
	_bind(leaf_right, socket, (1.0 - binding.x) * size.x)

func _flutter(age: float) -> float:
	if age <= 0.0 or age >= 388.0: return 0.0
	# Delayed lift, then a smaller ripple on the way down.
	return sin(PI * smoothstep(0.0, 208.0, age)) - 0.39 * sin(PI * smoothstep(171.0, 388.0, age))

func pose_leaves(p: MintPlant, view: Dictionary, now: float, amount := 1.0) -> void:
	if not LEAF_BIND.has(p.id): return
	var form := p.art
	if form.begins_with("peashooter_threepeater"):
		form = "peashooter_threepeater_split" if form.ends_with("_split") else "peashooter_threepeater"
	var binding: Vector4 = LEAF_BIND.get(form, LEAF_BIND[p.id])
	var paint: ShaderMaterial = view.pea_body
	if binding != leaf_bind:
		_bind_leaves(binding)
		paint.set_shader_parameter("leaf_bind", leaf_bind)
	var phase := MintPeaMotion.phase_at(p, MintPeaMotion.profile(p), now - 105.0)
	var shot := now - maxf(p.last_shot,p.last_rear)
	var struck := now - float(view.get("body_struck", -INF))
	var feeling := float(view.get("feeling", 0.0))
	var raise := 0.0
	match view.get("display_mood", ""):
		"hello","bloom","kill","blast","cheer": raise = 0.068 * feeling
		"lost","dug": raise = -0.052 * feeling
		"hammer","threat","bite": raise = 0.043 * feeling
	if bloom:
		bloom.bind_faces(self,view)
		raise += bloom.blades
	var travel := binding.w * amount
	var lift := 0.032 + raise + 0.071 * _flutter(struck)
	leaf_left.rotation = travel * clampf(lift + 0.049 * sin(phase) + 0.109 * _flutter(shot - 34.0), -0.055, 0.166)
	leaf_right.rotation = -travel * clampf(lift + 0.052 * sin(phase - 1.65) + 0.094 * _flutter(shot), -0.055, 0.166)
	# Pack each rotation relative to its rest basis once, outside the fragment
	# shader's inverse skinning loop. The ward must follow the same silhouette.
	var l := leaf_left.transform.x
	var r := leaf_right.transform.x
	leaf_axes = Vector4(l.x - 1.0, l.y, r.x - 1.0, r.y)
	paint.set_shader_parameter("leaf_axes", leaf_axes)
	var rim: Sprite2D = view.get("mint_rim")
	if rim and rim.visible:
		rim.material.set_shader_parameter("leaf_bind", leaf_bind)
		rim.material.set_shader_parameter("leaf_axes", leaf_axes)

func skin(at: Vector2) -> Vector2:
	if not active: return at
	var pin := bloom.skin(at,split) if bloom else at
	var crown := MintPeaMotion.port(pin, bend, split, limb, roll, flex)
	if leaf_bind.w == 0.0 or at.y <= leaf_bind.z: return crown
	var delta := at - Vector2(leaf_bind.x, leaf_bind.y)
	var weight := smoothstep(leaf_bind.z, leaf_bind.z + 0.10, at.y) * smoothstep(0.04, 0.29, absf(delta.x))
	var tip := smoothstep(0.325, 0.415, absf(at.x - 0.5))
	weight *= maxf(tip, 1.0 - smoothstep(0.78, 0.90, at.y))
	if weight == 0.0: return crown
	var blade := leaf_left if delta.x < 0.0 else leaf_right
	var moved := blade.transform.basis_xform(delta * size) / size - delta
	return crown.lerp(at + moved, weight)
