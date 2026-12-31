extends SceneTree
## Real mixed board: stationary leaf landmarks, opening shot + simultaneous
## bite, pumpkin absorption, mint, and a nearby pair with almost equal old phase.
func _initialize() -> void:
	call_deferred("_test")

func _leaf(texture: Texture2D) -> Vector2:
	var image := texture.get_image()
	var size := Vector2(image.get_size())
	var sample := Vector2(0.5,1.0)
	for y in range(ceili(size.y*0.90),int(size.y),4):
		# Outer tips flutter. Track opaque ink in the planted inner patch.
		for x in range(ceili(size.x*0.18),floori(size.x*0.82),5):
			if image.get_pixel(x,y).a > 0.8 and absf(x/size.x - 0.5) > absf(sample.x - 0.5):
				sample = Vector2(x,y)/size
	return sample

func _test() -> void:
	var args := OS.get_cmdline_user_args()
	var baseline := args.has("baseline")
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(800,480) if args.has("small") else Vector2i(1200,720)
	var run := MintRun.new(MintCatalog.from_baseline(),591)
	if args.has("twin"): run.passives = {"twin_sunflower":"blue","split_pea":"white"}
	var world := MintBattle.new(run)
	world.next_sky = 60000.0
	world.waves.next_regular_ms = 60000.0
	var plants: Array[MintPlant] = []
	for row in 4:
		plants.append(world.add_plant(["sunflower","corn_thrower","peashooter","sunflower"][row],Vector2i(4,row+1)))
	run.add_item("pumpkin","white")
	if not MintItems.activate_in_battle(world,"pumpkin|white",plants[3].bounds.get_center()): return _fail("shield setup")
	plants.append(world.add_plant("peashooter",Vector2i(5,0)))
	plants.append(world.add_plant("corn_thrower",Vector2i(1,3)))
	plants[4].mint_until = 4000.0
	plants[5].mint_until = 4000.0
	var stage = load("res://scenes/battle.tscn").instantiate()
	stage.state = world
	root.add_child(stage)
	stage.set_process(false)
	stage.set_physics_process(false)
	await process_frame
	var roots := [0.0,0.0,0.0,0.0,0.0,0.0]
	var hits := [0.0,0.0,0.0,0.0]
	var leaves: Array[Vector2] = []
	var held: Array[Vector4] = []
	var held_limb: Array[Vector4] = []
	var scoop := args.has("scoop")
	var tip_peak := 0.0
	var enemies: Array[MintZombie] = []
	var gap := 0.0
	var shots := []
	var damage := []
	world.projectile_contact.connect(func(kind,element,_at,_direction,_small): shots.append([kind,element,stage.state.now]))
	world.corn_landed.connect(func(variant,_at,_row,_target): shots.append([variant,stage.state.now]))
	for frame in 51:
		if frame == 18:
			for row in 4:
				var z := world.add_zombie(row+1,"normal",false)
				z.x = plants[row].bounds.end.x - 1.0
				z.last_bite = world.now - z.bite_interval
				enemies.append(z)
		stage.paused = frame in [21,22,23]
		stage._physics_process(1.0/30.0)
		stage._process(1.0/30.0)
		var waves: Array[float] = []
		for i in plants.size():
			var p := plants[i]
			var v: Dictionary = stage.art.peeks[p.get_instance_id()]
			var spr: Sprite2D = v.sprite
			if frame == 0:
				leaves.append(_leaf(spr.texture))
				if absf(leaves[i].x-0.5) < 0.05: return _fail("no opaque leaf")
			var bent: bool = v.has("pea_body") and spr.material == v.pea_body
			var crown: Vector4 = spr.material.get_shader_parameter("crown_pose") if bent else Vector4.ZERO
			var kick: Vector4 = spr.material.get_shader_parameter("bend") if bent else Vector4.ZERO
			if not baseline and not bent: return _fail("missing shared stem")
			var limb: Vector4 = spr.material.get_shader_parameter("stem_limb") if scoop and bent else Vector4.ZERO
			if scoop and plants[i].id == "corn_thrower":
				var cup := Vector2(0.16,0.17)
				var rest := MintPeaMotion.port(cup,kick,true,Vector4.ZERO,crown)
				var moved_tip := MintPeaMotion.port(cup,kick,true,limb,crown)
				tip_peak = maxf(tip_peak, (moved_tip - rest).length())
			elif limb != Vector4.ZERO: return _fail("other stems get no local scoop motion")
			var uv: Vector2 = leaves[i]
			var moved: Vector2 = v.stem_rig.skin(uv) if bent else uv
			var size := spr.texture.get_size()
			var shown := spr.to_global((moved-Vector2(0.5,0.5))*size)
			var at_rest: Vector2 = v.node.to_global((uv-Vector2(0.5,1.0))*size*spr.scale)
			if frame >= 8: roots[i] = maxf(roots[i],shown.distance_to(at_rest))
			if i >= 4:
				waves.append(kick.w)
				if v.mint_rim.material.get_shader_parameter("crown_pose") != crown: return _fail("detached crown")
				if v.mint_rim.material.get_shader_parameter("bend") != kick: return _fail("detached ward")
				if scoop and v.mint_rim.material.get_shader_parameter("stem_limb") != limb: return _fail("ward split from the scoop")
			if frame == 20:
				held.append(kick)
				held_limb.append(limb)
			if stage.paused and (held[i] != kick or held_limb[i] != limb): return _fail("stem moved while paused")
			if i < 4 and frame >= 18:
				var shot := Vector4.ZERO
				if i == 1: shot = MintPeaMotion.cup_recoil(world.now-p.last_shot)
				if i == 2: shot = MintPeaMotion.recoil(p,world.now)
				# The shield absorbs damage but does not block the plant
				# from reacting to an attack on its neighbour.
				var gesture: Vector4 = v.get("pose", Vector4.ZERO)
				var impact := kick.z + gesture.y * 0.38 - shot.z
				hits[i] = maxf(hits[i],absf(impact))
				if frame == 18:
					damage.append([p.health, p.bite_hits, p.last_shot])
					if i < 3 and (p.bite_hits != 1 or p.health != p.max_health-enemies[i].bite): return _fail("wrong hit")
					if i == 3 and (p.bite_hits != 0 or p.health != p.max_health or p.shield >= p.shield_max): return _fail("shield should absorb")
					if i in [1,2] and p.last_shot != world.now: return _fail("bite/launch must coincide")
				if frame == 50 and not is_zero_approx(impact): return _fail("impulse did not settle")
		if frame < 18: gap = maxf(gap,absf(waves[0]-waves[1]))
		await RenderingServer.frame_post_draw
		if frame in ([14,18,19,20,24,26,32,49] if scoop else [14,20,32,49]) and root.get_texture().get_image().save_png(args[0].path_join("stem-%d.png"%frame)) != OK:
			return _fail("snapshot")
	print("ROOT leaf drift ",roots,", adjacent phase amplitude gap ",gap)
	print("MOTION impact-only peaks ",hits,", damage and shot clocks ",damage,", contacts ",shots)
	if scoop:
		print("MOTION scoop differential ", tip_peak)
		if tip_peak < 0.045 or tip_peak > 0.125: return _fail("local leaf excursion too small or large")
	if shots.size() < 2: return _fail("need live hits")
	if not baseline and (roots.max() > 0.05 or gap < 0.015 or hits[3] > 0.0001 or hits.slice(0,3).min() < 0.018):
		return _fail("anchor, phase, absorption or hit response")
	print("PASS: living mixed plants, real bites, mint, pumpkin, launch, pause and recovery")
	await preload("res://tests/scene_cleanup.gd").finish(self, stage)
	quit()

func _fail(reason: String) -> void:
	printerr("FAIL: " + reason)
	quit(1)
