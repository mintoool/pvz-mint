extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0]
	var before := args.has("before")
	var catalog := MintCatalog.from_baseline()
	var ranks := {"single": ["", 1], "double": ["_double", 2], "gatling": ["_gatling", 4]}
	var new_textures: Array[Texture2D] = []
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1200, 720)
	for mode: String in ranks:
		var run := MintRun.new(catalog, 404)
		run.passives = {"threepeater": "purple"}
		if mode == "double": run.passives.double_pea = "blue"
		if mode == "gatling": run.passives.gatling_pea = "purple"
		var world := MintBattle.new(run)
		world.sun = 360
		world.waves.next_regular_ms = 60000.0
		world.next_sky = 60000.0
		var view = load("res://scenes/battle.tscn").instantiate()
		view.state = world
		root.add_child(view)
		view.set_physics_process(false)
		var plant := world.add_plant("peashooter", Vector2i(3, 2))
		var library := root.get_node("Library")
		world.advance(0.28)
		await process_frame
		await process_frame
		var key := "peashooter_threepeater" + str(ranks[mode][0])
		var card: Texture2D = view.cards.peashooter.figure.texture
		if plant.art != key or card != library.plant_art(key + "_spread"):
			return _fail("wrong upgrade art key: " + mode)
		view._select("peashooter")
		var actor: Sprite2D = view.art.peeks[plant.get_instance_id()].sprite
		if not before:
			if not card is AtlasTexture or card != actor.texture or card != view.preview.texture or card in new_textures:
				return _fail("one distinct render for card, plant and preview: " + mode)
			new_textures.append(card)
		if args.has("pigment"):
			var figure: TextureRect = view.cards.peashooter.figure
			var grade: float = actor.material.get_shader_parameter("leaf_grade")
			if mode in ["single", "gatling"]:
				var detail: Vector3 = actor.material.get_shader_parameter("painted_details")
				if (mode == "gatling" and detail.z != 2.0) or (mode == "single" and detail != Vector3.ZERO):
					return _fail("unexpected portrait detail layout")
				if grade <= 0.0 or figure.material == null or view.preview.material != figure.material:
					return _fail("the field, card and cursor share the marked plant palette")
				if not is_equal_approx(grade, float(figure.material.get_shader_parameter("leaf_grade"))) or figure.material.get_shader_parameter("painted_details") != detail:
					return _fail("compact and planted green finishes diverged")
			elif grade != 0.0 or figure.material != null:
				return _fail("one plant profile must not recolor the adjacent tiers")
		view._cancel()
		if not await _capture(folder, "pea-" + mode): return _fail("battle screenshot " + mode)
		for lane in [1, 2, 3]:
			world.add_zombie(lane, "conehead", false).x = 790.0
		plant.last_shot = -100000.0
		world.advance(0.016)
		var shots: int = ranks[mode][1]
		if world.projectiles.size() != shots * 3: return _fail("full board volley " + mode)
		var lanes := {1: 0, 2: 0, 3: 0}
		for pea: MintProjectile in world.projectiles:
			if pea.row not in lanes or pea.heading != 1 or pea.amount != float(world.t.BULLET_DAMAGE):
				return _fail("front shots unchanged " + mode)
			lanes[pea.row] += 1
		if not lanes.values().all(func(n: int) -> bool: return n == shots): return _fail("shots per lane unchanged " + mode)
		if args.has("ports") and mode != "gatling":
			if card.atlas.resource_path.get_file() != "pea_three_front_pairs.png": return _fail("revised normal and double portraits")
			await process_frame
			if view.art.plant_launch.marks.size() != 3 or not await _capture(folder, "pea-" + mode + "-release"):
				return _fail("three painted muzzle accents appear simultaneously")
		world.plants.clear()
		world.projectiles.clear()
		var edge := world.add_plant("peashooter", Vector2i(3, 0))
		edge.last_shot = -100000.0
		world.advance(0.016)
		if world.projectiles.size() != shots * 2: return _fail("top row still clips one lane " + mode)
		if mode != "single" or args.has("ports"):
			root.size = Vector2i(800, 480)
			await process_frame
			await process_frame
			if not await _capture(folder, "pea-" + mode + "-small"): return _fail("small window screenshot " + mode)
			root.size = Vector2i(1200, 720)
		if args.has("fusion") and mode == "gatling":
			# Exercise the shop's real elemental unlock, not a synthetic projectile.
			if not run.acquire_passive("fire_pea", "gold") or not run.acquire_passive("ice_fire", "gold"):
				return _fail("the fusion requires an existing elemental pea")
			world.plants.clear()
			world.projectiles.clear()
			world.advance(0.22)
			var dual := world.add_plant("peashooter", Vector2i(3, 2))
			dual.last_shot = -100000.0
			world.advance(0.05)
			await process_frame
			if world.projectiles.size() != 12: return _fail("fusion must not add or remove shots")
			for i in 12:
				var shot: MintProjectile = world.projectiles[i]
				if shot.element != ("fire" if i % 2 == 0 else "ice"): return _fail("alternating elements")
				var sprite: Sprite2D = view.art.peeks[shot.get_instance_id()].sprite
				var size := sprite.scale * sprite.texture.get_size()
				if maxf(size.x, size.y) > 17.1: return _fail("fusion overpainted a launch port")
			if not await _capture(folder, "fusion-launch"): return _fail("mixed launch")
			world.advance(0.18)
			await process_frame
			for shot: MintProjectile in world.projectiles:
				var sprite: Sprite2D = view.art.peeks[shot.get_instance_id()].sprite
				if not is_equal_approx(sprite.modulate.a, 1.0): return _fail("fusion failed to leave its ports")
			if not await _capture(folder, "fusion-flight"): return _fail("mixed flight")
			print("MIXED three lanes: twelve alternating peas, opacity restored after release")
		root.remove_child(view)
		view.queue_free()
		await process_frame
	await preload("res://tests/scene_cleanup.gd").finish(self)
	print("PASS: all three front upgrade looks, preview, firing lanes and counts")
	quit()

func _capture(folder: String, name: String) -> bool:
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(folder.path_join(name + ".png"))
	await process_frame
	return result == OK

func _fail(reason: String) -> void:
	printerr("FAIL: " + reason)
	quit(1)
