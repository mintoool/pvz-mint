extends SceneTree
## A firing stem should affect the lower leaf fan without translating
## its root or the rigid inner patch that touches the soil.
const Rig := preload("res://scripts/ui/plant_stem_rig.gd")
const TYPES := ["peashooter", "sunflower", "corn_thrower", "watermelon"]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world := MintBattle.new(MintRun.new(MintCatalog.from_baseline(), 713))
	var art = load("res://scripts/ui/battle_art.gd").new()
	root.add_child(art)
	art.connect_model(world, MintLawnProjection.new(world.lawn))
	var travel := {}
	for row in TYPES.size():
		var p := world.add_plant(TYPES[row], Vector2i(3,row))
		p.mint_until = 2000.0
		p.ready_at = 6000.0
		p.last_shot = 200.0
		travel[p.id] = 0.0
	var failed := ""
	for tick in 66:
		world.now = tick * 1000.0 / 60.0
		art.update_views(1.0 / 60.0)
		for p: MintPlant in world.plants.values():
			var view: Dictionary = art.peeks[p.get_instance_id()]
			var rig: Rig = view.stem_rig
			if not rig.leaf_left or not rig.leaf_right:
				failed = "unbound blades"
				break
			if rig.leaf_left.get_parent() != rig.root_bone or rig.leaf_right.get_parent() != rig.root_bone:
				failed = "unrooted leaf"
			for field in ["leaf_bind","leaf_axes"]:
				var body: Variant = view.sprite.material.get_shader_parameter(field)
				if body != rig.get(field) or body != view.mint_rim.material.get_shader_parameter(field):
					failed = "disconnected blade paint"
			for pin in [Vector2(0.26,0.90),Vector2(0.82,0.92)]:
				if rig.skin(pin) != pin: failed = "sliding soil contact"
			# The far blade has weight 1.0. Its painted and skeletal points
			# must coincide even when the head and stem are in recoil.
			var tip := Vector2(0.06,0.86)
			var hinge := Vector2(rig.leaf_bind.x,rig.leaf_bind.y)
			var bone := rig.leaf_left.to_global((tip-hinge)*rig.size)
			var painted := rig.to_global(rig.skin(tip)*rig.size)
			if painted.distance_to(bone) > 0.005: failed = "detached leaf tip"
			travel[p.id] = maxf(travel[p.id],absf(rig.leaf_left.rotation + rig.leaf_right.rotation))
		if not failed.is_empty(): break
	for kind in travel:
		if failed.is_empty() and travel[kind] < 0.025: failed = "coupled leaves on " + kind
	if failed.is_empty(): failed = _check_roots(world, art)
	art.queue_free()
	await process_frame
	if failed.is_empty(): print("PASS: rooted leaf pairs, tip skinning, mint silhouette and independent rotation ",travel)
	else: printerr("FAIL: ",failed)
	quit(int(not failed.is_empty()))

func _check_roots(world: MintBattle, art) -> String:
	# Include item plants and the developer barrier alongside every seed.
	var kinds := world.run.catalog.plants.keys() + ["garlic", "spikeweed", MintPlant.AIR_BARRIER_KIND]
	var plants: Array[MintPlant] = []
	for i in kinds.size():
		var p := world.add_plant(kinds[i], Vector2i(i % 3, i / 3))
		p.born = -5000.0
		if p.id == "chomper":
			p.has_pumpkin_shell = true
			p.shield = 100.0
			p.shield_max = 100.0
		plants.append(p)
	var forms := MintPlantLaunch.PEA_PORTS.keys()
	for tick in forms.size():
		world.now += 95.0
		for p in plants:
			if p.id == "peashooter":
				p.art = forms[tick]
				p.last_shot = world.now - 54.0
			if tick == 4 and p.id == "chomper": p.bonus_passives.append("double_chomper")
		art.update_views(1.0 / 60.0)
		for p in plants:
			var view: Dictionary = art.peeks[p.get_instance_id()]
			var sprite: Sprite2D = view.sprite
			if p.id == "chomper":
				var jaw = view.double_chomper_rig
				if jaw.get_index() >= view.overlay.get_index(): return "leaves in front of pumpkin"
				for leaf: Bone2D in jaw.leaves:
					if leaf.position != leaf.rest.origin: return "sliding leaf joint"
				continue
			var foot := sprite.to_global(sprite.offset + Vector2(0, sprite.texture.get_height() * 0.5))
			var origin: Vector2 = view.node.global_position
			if p.id == "watermelon": origin.x -= 4.0 # Fixed offset of the throwing canvas.
			if foot.distance_to(origin) > 0.01: return "sliding ground contact on " + p.id
			if p.id == "peashooter":
				var rig: Rig = view.stem_rig
				for port: Vector2 in MintPlantLaunch.PEA_PORTS[p.art]:
					if rig.skin(port) != MintPeaMotion.port(port, rig.bend, rig.split, rig.limb, rig.roll, rig.flex):
						return "leaf moved a barrel on " + p.art
	print("PASS: fixed soil contact on ", kinds.size(), " kinds, covered leaves and ", forms.size(), " pea forms")
	return ""
