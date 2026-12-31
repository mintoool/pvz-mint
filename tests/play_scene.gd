extends SceneTree

## Renders a reproducible scene and drives its real node inputs.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("FAIL: missing scene capture arguments")
		quit(2)
		return
	if args.size() >= 3:
		var size_parts := args[2].split("x")
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(int(size_parts[0]), int(size_parts[1]))
	match args[0]:
		"battle": await _battle(args[1])
		"giant": await _giant(args[1])
		"imp": await _imp(args[1])
		"kit": await _kit(args[1])
		"pause": await _pause(args[1])
		"title": await _title(args[1])
		"loss": await _loss(args[1], true, args[3] if args.size() > 3 else "normal", args.has("many-badges"))
		"loss-empty": await _loss(args[1], false)
		"seeds": await _seeds(args[1])
		"shop": await _shop(args[1])
		"reward": await _reward(args[1])
		"gold": await _gold(args[1])

func _click(point: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var pressed := InputEventMouseButton.new()
	pressed.button_index = button
	pressed.position = point
	pressed.pressed = true
	root.push_input(pressed, true)
	var released := pressed.duplicate() as InputEventMouseButton
	released.pressed = false
	root.push_input(released, true)

func _title(path: String) -> void:
	var view = load("res://scenes/title.tscn").instantiate()
	root.add_child(view)
	current_scene = view
	await process_frame
	if view.mode != "yards" or view.courtyard.signs.size() != 3:
		printerr("FAIL: expected three visible save signs")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	var saved := root.get_texture().get_image().save_png(path)
	var started_full := root.mode == Window.MODE_FULLSCREEN
	_click(view.find_child("Settings",true,false).get_global_rect().get_center())
	await process_frame
	_click(view.find_child("Display",true,false).get_global_rect().get_center())
	await process_frame
	if (root.mode == Window.MODE_FULLSCREEN) == started_full:
		printerr("FAIL: display button does not switch display mode")
		quit(1)
		return
	_press(KEY_F11)
	await process_frame
	if (root.mode == Window.MODE_FULLSCREEN) != started_full:
		printerr("FAIL: F11 does not return to previous display mode")
		quit(1)
		return
	_press(KEY_ESCAPE)
	await process_frame
	_click(view.find_child("Yard1",true,false).get_global_rect().get_center())
	await process_frame
	if current_scene != view or view.mode != "yard" or view.slot != 1:
		printerr("FAIL: entering slot must keep the same courtyard")
		quit(1)
		return
	print("PASS: 三块门牌、进入后院、显示按钮与 F11 正常切换")
	quit(saved)

func _battle(path: String) -> void:
	var view = load("res://scenes/battle.tscn").instantiate()
	root.add_child(view)
	await process_frame
	var p = view.cards["sunflower"]
	_click(p.get_global_rect().get_center())
	_click(view.projection.point(view.state.lawn.cell_rect(Vector2i(0, 0)).get_center()))
	await process_frame
	if not view.state.plants.has(Vector2i(0, 0)) or view.state.sun != 50:
		printerr("FAIL: clicking a seed card and the first board cell")
		quit(1)
		return
	var wallnut: MintBattleSeed = view.cards.wallnut
	_click(wallnut.get_global_rect().get_center())
	var far_cell := Vector2i(8, 4)
	var far_center: Vector2 = view.projection.point(view.state.lawn.cell_rect(far_cell).get_center())
	_click(Vector2(915.0, far_center.y))
	_click(Vector2(14.0, far_center.y))
	if view.state.plants.size() != 1 or view.state.sun != 50:
		printerr("FAIL: road or paving allowed a planting")
		quit(1)
		return
	_click(far_center)
	if not view.state.plants.has(far_cell) or view.state.sun != 0:
		printerr("FAIL: clicking the last board cell")
		quit(1)
		return
	print("PASS: 草坪首末格可种植并正常扣费，两侧石板和道路拒绝种植")
	view._demo()
	await create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	quit(root.get_texture().get_image().save_png(path))

func _giant(path: String) -> void:
	var run := MintRun.new(MintCatalog.from_baseline(), 531)
	run.level = 10
	run.boss_order.assign(["gargantuar", "dancer", "winged"])
	var world := MintBattle.new(run)
	var view = load("res://scenes/battle.tscn").instantiate()
	view.state = world
	root.add_child(view)
	view.set_physics_process(false)
	world.sun = 325
	var wall := world.add_plant("wallnut", Vector2i(5, 3))
	world.add_plant("sunflower", Vector2i(1, 2))
	world.add_plant("peashooter", Vector2i(2, 2))
	world.add_plant("corn_thrower", Vector2i(2, 3))
	var idle := world.add_boss("gargantuar", 2, false)
	idle.x = 814.0
	var attacker := world.add_boss("gargantuar", 3, false)
	attacker.x = ceilf(wall.bounds.get_center().x)
	var strike_bounds := attacker.bounds(world.lawn)
	world.advance(1.0 / 60.0)
	if not attacker.attacking or attacker.action_at < 0.0 or idle.attacking:
		printerr("FAIL: giant did not enter its real windup state on plant contact")
		quit(1)
		return
	await create_timer(0.2).timeout
	var views: Dictionary = view.art.peeks
	var idle_view: Sprite2D = views[idle.get_instance_id()].sprite
	var attack_view: Sprite2D = views[attacker.get_instance_id()].sprite
	if idle_view.texture != MintZombieVisuals.giant(false) or attack_view.texture != MintZombieVisuals.giant(true) or attacker.bounds(world.lawn) != strike_bounds:
		printerr("FAIL: giant atlas pose or logical collision bounds")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(path)
	var windup: float = world.t.GARGANTUAR_HAMMER_TIME
	world.advance((windup - 50.0) / 1000.0)
	if wall.health <= 0.0:
		printerr("FAIL: giant struck before its historical windup elapsed")
		quit(1)
		return
	world.advance(0.065)
	if wall.health > 0.0:
		printerr("FAIL: giant did not crush the target when its windup elapsed")
		quit(1)
		return
	print("PASS: 巨人搬锤、接触后蓄力、保持碰撞盒，仍在 3000 ms 后砸扁植物")
	quit(result)

func _imp(path: String) -> void:
	var run := MintRun.new(MintCatalog.from_baseline(), 194)
	run.level = 10
	run.boss_order.assign(["gargantuar", "dancer", "winged"])
	var world := MintBattle.new(run)
	world.waves.next_regular_ms = 50000
	world.next_sky = 50000
	var view = load("res://scenes/battle.tscn").instantiate()
	view.state = world
	root.add_child(view)
	view.set_physics_process(false)
	world.add_plant("sunflower", Vector2i(1, 1))
	world.add_plant("wallnut", Vector2i(5, 2))
	world.add_plant("peashooter", Vector2i(2, 3))
	var runner := world.add_zombie(4, "imp", false)
	runner.x = 704
	var ordinary := world.add_zombie(3, "normal", false)
	ordinary.x = 711
	var top_lane := OS.get_cmdline_user_args().has("top-lane")
	var giant := world.add_boss("gargantuar", 0 if top_lane else 2, false)
	giant.x = 828
	giant.life *= 0.75
	var film_throw := OS.get_cmdline_user_args().has("film-throw")
	if film_throw:
		view.art.update_views(0.0)
		await RenderingServer.frame_post_draw
	world.advance(0.016)
	var thrown: Array[MintZombie] = world.zombies.filter(func(foe: MintZombie) -> bool: return foe.id == "imp" and foe != runner)
	var frames := MintZombieVisuals.frames("imp")
	var steps := MintZombieVisuals.imp_steps().map(func(step): return step.texture)
	var catalog_entries: Array = load("res://scripts/ui/developer_entries.gd").zombies(run)
	var imp_entry: Array = catalog_entries.filter(func(row: Dictionary) -> bool: return row.id == "imp")
	if thrown.size() != 1 or frames.size() != 2 or imp_entry.size() != 1 or imp_entry[0].art != frames[0] or root.get_node("Library").zombie_art("imp") != frames[0]:
		printerr("FAIL: giant spawn and shared imp portrait")
		quit(1)
		return
	var seen := {}
	for i in 43:
		world.advance(0.016)
		view.art.update_views(0.016)
		var launched: Dictionary = view.art.peeks[thrown[0].get_instance_id()]
		var minimum_lift := 50.0 if top_lane else 120.0
		if (i == 8 and (launched.node.position.x < 510 or launched.sprite.position.y > -minimum_lift)) or (i == 26 and launched.has("throw_at")):
			printerr("FAIL: giant throw arc or landing")
			quit(1)
			return
		for imp in [runner, thrown[0]]:
			var pose: Texture2D = view.art.peeks[imp.get_instance_id()].sprite.texture
			var flying: bool = imp != runner and launched.has("throw_at") and world.now - launched.throw_at < 290.0
			var valid: bool = pose == MintZombieVisuals.imp_flight() if flying else pose in steps
			if not valid or imp.bounds(world.lawn).size != Vector2(34, 54):
				printerr("FAIL: imp returned to old artwork or changed its hitbox")
				quit(1)
				return
			if imp == runner: seen[pose] = true
		if film_throw:
			await RenderingServer.frame_post_draw
	if seen.size() != 4:
		printerr("FAIL: real imp movement did not show four matching stride frames")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	print("PASS: 小鬼四步、抛出蜷身和落地，图鉴和拖放用同一张，判定仍为 34×54")
	quit(root.get_texture().get_image().save_png(path))

func _kit(path: String) -> void:
	var run := MintRun.new(MintCatalog.from_baseline(), 217)
	run.level = 20
	run.boss_order.assign(["gargantuar", "winged", "writer"])
	run.passives = {"prepared_bag": "gold"}
	for key: String in ["mint", "fertilizer", "garlic", "first_aid", "coin_magnet", "copy_glove"]:
		run.add_item(key, "blue")
	var world := MintBattle.new(run)
	var view = load("res://scenes/battle.tscn").instantiate()
	view.state = world
	root.add_child(view)
	view.set_physics_process(false)
	var cases := [
		["football", 1, 583.0], ["pole_vault", 0, 760.0], ["exploder", 2, 770.0],
		["newspaper", 1, 426.0], ["winged", 2, 475.0], ["miner", 4, 740.0],
		["writer", 3, 670.0], ["dancer", 3, 480.0], ["imp", 4, 366.0],
		["worker_buckethead", 0, 322.0],
	]
	for entry: Array in cases:
		var z := world.add_zombie(entry[1], entry[0], false)
		z.x = entry[2]
		if z.id == "miner" or z.worker: z.mining = "surface"
		if z.id == "football": z.life *= 0.45
		if z.id == "writer": z.action_at = world.now
	for i in 5:
		world.add_plant(["peashooter", "wallnut", "chomper", "corn_thrower", "starfruit"][i], Vector2i(i % 3, i))
	await process_frame
	var slots: Array = view.hud.bag_slots
	if slots.size() != run.active_items.size() or slots.size() != run.item_slot_count():
		printerr("FAIL: expanded and fully loaded battle tool bag")
		quit(1)
		return
	_click(slots[0].get_global_rect().get_center())
	if not view.item_key.begins_with("mint|"):
		printerr("FAIL: selecting the first item in a full bag")
		quit(1)
		return
	await create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	print("PASS: 高品质背包槽位全部装满；按钮仍可选中道具")
	quit(root.get_texture().get_image().save_png(path))

func _press(key: Key) -> void:
	var input := InputEventKey.new()
	input.pressed = true
	input.keycode = key
	root.push_input(input, true)

func _pause(path: String) -> void:
	var view = load("res://scenes/campaign.tscn").instantiate()
	var temp_root := OS.get_environment("TEMP").path_join("pvz-mint-visual-" + str(OS.get_process_id()))
	view.storage = MintBackyards.new(temp_root, temp_root.path_join("yards"))
	root.add_child(view)
	view._start_campaign(MintCatalog.from_baseline().tuning.DEFAULT_PLANT_LOADOUT)
	await create_timer(0.23).timeout
	var world: MintBattle = view.battle
	var start_sun := world.sun
	for i in 4:
		var point := Vector2(415.0 + i * 8, 247)
		world.spawn_sun(point, point.y)
	world.advance(1.0 / 60.0, Vector2(425, 247))
	if not await _wait_for(func() -> bool: return world.sun > start_sun):
		printerr("FAIL: moving the cursor across the lawn did not collect the suns")
		quit(1)
		return
	_press(KEY_ESCAPE)
	var before := world.now
	await create_timer(0.15).timeout
	if not view.pause_menu_visible or not view.battle_view.suspended or world.now != before:
		printerr("FAIL: Escape did not freeze the real battle under the pause overlay")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	var saved := root.get_texture().get_image().save_png(path)
	_press(KEY_ESCAPE)
	await physics_frame
	await physics_frame
	if view.modal != null or world.now <= before:
		printerr("FAIL: Escape did not resume battle")
		quit(1)
		return
	world.waves.finished = true
	world.zombies.clear()
	if not await _wait_for(func() -> bool: return view.mode == "reward"):
		printerr("FAIL: clearing the lawn did not settle and open the reward")
		quit(1)
		return
	var skip: Button = view.get_node("Stage").get_child(0).get_node("Actions/Skip")
	await process_frame
	_click(skip.get_global_rect().get_center())
	if view.mode != "game" or view.run.level != 2:
		printerr("FAIL: clicking skip did not start the second battle")
		quit(1)
		return
	print("PASS: 阳光吸附和到账、Esc 暂停/继续、清场结算、跳过奖励后进入第二关")
	quit(saved)

func _loss(path: String, rich := true, intruder_id := "normal", many_badges := false) -> void:
	var report_args := OS.get_cmdline_user_args()
	var view = load("res://scenes/campaign.tscn").instantiate()
	view.storage = MintBackyards.new(OS.get_environment("TEMP").path_join("pvz-mint-loss-" + str(OS.get_process_id())), OS.get_environment("TEMP").path_join("pvz-mint-yard-loss-" + str(OS.get_process_id())))
	root.add_child(view)
	current_scene = view
	view._start_campaign(MintCatalog.from_baseline().tuning.DEFAULT_PLANT_LOADOUT)
	var battle: MintBattle = view.battle
	if rich:
		battle.run.level = 8
		battle.now = 87300
		battle.waves.next_regular_ms = 90000
		battle.next_sky = 90000
		battle.zombies_defeated = 31
		battle.plants_planted = 18
		battle.collected_sun = 1725
		battle.run.coins = 63
		battle.run.passives = {"prepared_bag": "blue", "thorn_nut": "purple", "trade_genius": "white", "supermarket": "gold"}
		if report_args.has("hunter-badges"):
			battle.run.passives = {"boss_hunter": "gold", "supersonic_pea": "purple", "trade_genius": "white", "supermarket": "gold"}
		elif report_args.has("garden-badges"):
			battle.run.passives = {"auto_collect_sun": "blue", "potato_chain": "purple", "trade_genius": "white", "supermarket": "gold"}
		if many_badges:
			for id: String in battle.run.catalog.passives:
				if battle.run.passives.size() >= 13: break
				battle.run.passives[id] = battle.run.catalog.passives[id].rarities[0]
	var worn := intruder_id.ends_with("_damaged")
	var furious := intruder_id == "newspaper_angry"
	var spent := intruder_id == "pole_vault_no_pole"
	var id := "newspaper" if furious else intruder_id.trim_suffix("_damaged").trim_suffix("_no_pole")
	var intruder: MintZombie
	if id == "backup_dancer":
		intruder = battle.add_boss("dancer", 2, false).followers.front
	else:
		intruder = battle.add_boss(id, 2, false) if id in battle.t.BOSS_TYPES else battle.add_zombie(2, id, false)
	if worn:
		if id == "football":
			battle.hit(intruder, intruder.max_life * 0.52, "pea")
		else:
			intruder.life *= 0.42 if id == "buckethead" else 0.64
	if spent:
		var wall := battle.add_plant("wallnut", Vector2i(5, 2))
		intruder.x = wall.bounds.end.x + 12.0
		if not await _wait_for(func() -> bool: return intruder.upgraded):
			printerr("FAIL: first wall did not trigger the vaulter's one-time jump")
			quit(1)
			return
		battle.now = 87300.0
	if furious:
		intruder.x = 760.0
		battle.hit(intruder, intruder.max_life * (1.0 - float(battle.t.NEWSPAPER_BREAK_HEALTH_RATIO) * 0.7), "pea")
		if not await _wait_for(func() -> bool: return intruder.portrait() == "newspaper_angry"):
			printerr("FAIL: newspaper was not enraged through its damage response")
			quit(1)
			return
	intruder.x = battle.lawn.origin.x - 1
	if not await _wait_for(func() -> bool: return battle.done):
		printerr("FAIL: an intruder crossing the left edge did not end combat")
		quit(1)
		return
	var scene = view.battle_view.breach_scene
	if scene == null or battle.intruder != intruder or view.mode != "game":
		printerr("FAIL: the same zombie must enter the porch before the loss screen")
		quit(1)
		return
	var frozen := battle.now
	var breach_x := intruder.x
	await create_timer(0.40).timeout
	var first_x: float = scene.actor.position.x
	var first_pose: int = scene.pose_index
	_press(KEY_ESCAPE)
	var saw_stride := await _wait_for(func() -> bool: return scene.pose_index != first_pose)
	await create_timer(0.34).timeout
	if view.mode != "game" or view.modal != null or battle.now != frozen or intruder.x != breach_x:
		printerr("FAIL: the cinematic must not advance, pause or change the completed battle")
		quit(1)
		return
	if scene.actor.position.x >= first_x - 60.0 or not saw_stride:
		printerr("FAIL: the walker must approach the doorway with changing poses")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	var saved := root.get_texture().get_image().save_png(path.get_basename() + "-porch.png")
	if saved != OK:
		quit(saved)
		return
	var gear_key := MintWalkerVisual.helmet_key(intruder)
	if id in ["conehead", "buckethead"]:
		if gear_key != intruder_id or scene.actor.fitted_key != MintFittedWalkerArt.key_for(gear_key, intruder.worker):
			printerr("FAIL: full or damaged helmet did not follow the intruder")
			quit(1)
			return
	if id == "newspaper" and (scene.actor.fitted_key != intruder_id or scene.actor.entering_poses.size() != (4 if furious else 3)):
		printerr("FAIL: the newspaper state or dedicated turn did not follow the intruder")
		quit(1)
		return
	if id == "football" and (intruder.portrait() != intruder_id or scene.actor.entering_poses.size() != 4 or scene.actor.walking_poses[0].texture != MintZombieVisuals.preview(id, intruder_id)):
		printerr("FAIL: the elite must use the matching costume through the door")
		quit(1)
		return
	if not await _wait_for(func() -> bool: return scene.foreground.visible):
		printerr("FAIL: the door frame did not cover the entering zombie")
		quit(1)
		return
	if OS.get_cmdline_user_args().has("porch-light"):
		var lighting: ShaderMaterial = scene.shot.get_child(0).material
		if lighting == null or lighting.shader.resource_path.get_file() != "porch_lighting.gdshader" or not scene.foreground.get_children().all(func(part: Polygon2D) -> bool: return part.material == lighting):
			printerr("FAIL: wall, sill and doorway overlays must share the same lighting material")
			quit(1)
			return
	await RenderingServer.frame_post_draw
	saved = root.get_texture().get_image().save_png(path.get_basename() + "-threshold.png")
	if saved != OK:
		quit(saved)
		return
	var target_pose := 2 if id == "newspaper" else (1 if id in ["gargantuar", "imp"] or not scene.actor.fitted_key.is_empty() else 2)
	if furious:
		var reach: AtlasTexture = scene.actor.figure.texture
		if reach.atlas.resource_path.get_file() != "reader_worker_transfer.png" or scene.actor.threshold_pose != 1:
			printerr("FAIL: angry reader handoff")
			quit(1)
			return
		target_pose = 3
	if id in ["newspaper", "backup_dancer", "pole_vault", "football", "exploder"]:
		if not await _wait_for(func() -> bool: return scene.actor.threshold_pose == (2 if furious else 1)):
			printerr("FAIL: threshold turning pose was skipped for ", id)
			quit(1)
			return
		await RenderingServer.frame_post_draw
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-pivot.png")
		if saved != OK:
			quit(saved)
			return
	if id in ["writer", "winged", "dancer"]:
		var contact_step := 2 if id == "dancer" else 1
		if scene.actor.entering_poses.size() != 4 or not await _wait_for(func() -> bool: return scene.actor.threshold_pose >= contact_step):
			printerr("FAIL: missing boss threshold transfer ", id)
			quit(1)
			return
		var plant: AtlasTexture = scene.actor.figure.texture
		var contact_x: float = scene.actor.entering_poses[contact_step].shoe * scene.actor.figure.scale.x
		if plant.atlas.resource_path.get_file() != "boss_threshold.png" or not is_equal_approx(scene.actor.contact.position.x, contact_x):
			printerr("FAIL: boss transfer art or grounded shoe ", id)
			quit(1)
			return
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-pivot.png")
		if saved != OK:
			quit(saved)
			return
		target_pose = 3
	if id in ["football", "exploder", "backup_dancer"]:
		var foot_index := 3 if id == "backup_dancer" else 2
		if scene.actor.entering_poses.size() != 4 or not await _wait_for(func() -> bool: return scene.actor.threshold_pose == foot_index):
			printerr("FAIL: missing visible weight-bearing step for ", id)
			quit(1)
			return
		var expected: String = {"football": "football_door_contact.png", "exploder": "exploder_door_contact.png", "backup_dancer": "disco_crew_door_contact.png"}[id]
		var planted: AtlasTexture = scene.actor.figure.texture
		var floor_x: float = scene.actor.figure.scale.x * float(scene.actor.entering_poses[foot_index].shoe)
		if planted.atlas.resource_path.get_file() != expected or not scene.foreground.visible or not is_equal_approx(scene.actor.contact.position.x, floor_x):
			printerr("FAIL: the shoe plant must use dedicated art and grounded shadow behind the original masking")
			quit(1)
			return
		if id == "football" and (planted.region.position.x > 900.0) != worn:
			printerr("FAIL: the planted pose must preserve the live helmet damage state")
			quit(1)
			return
		await RenderingServer.frame_post_draw
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-contact.png")
		if saved != OK:
			quit(saved)
			return
		target_pose = 3
	if id == "pole_vault" and not spent and OS.get_cmdline_user_args().has("held-turn"):
		if scene.actor.entering_poses.size() != 4 or not await _wait_for(func() -> bool: return scene.actor.threshold_pose == 2):
			printerr("FAIL: held pole needs a visible transfer step at the threshold")
			quit(1)
			return
		var turn: AtlasTexture = scene.actor.figure.texture
		if turn.atlas.resource_path.get_file() != "vaulter_pole_turn.png" or not scene.foreground.visible:
			printerr("FAIL: the handoff pose must share the existing doorway masking")
			quit(1)
			return
		await RenderingServer.frame_post_draw
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-pole-transfer.png")
		if saved != OK:
			quit(saved)
			return
		target_pose = 3
	if id == "imp" and OS.get_cmdline_user_args().has("imp-contact"):
		if scene.actor.entering_poses.size() != 4 or scene.actor.entering_poses[0].texture != MintZombieVisuals.imp_walk()[0].texture:
			printerr("FAIL: the same approach portrait starts the four-step imp turn")
			quit(1)
			return
		if not await _wait_for(func() -> bool: return scene.actor.threshold_pose == 2):
			printerr("FAIL: no middle shoe plant shown before the imp disappears")
			quit(1)
			return
		var turn: AtlasTexture = scene.actor.figure.texture
		if turn.atlas.resource_path.get_file() != "imp_threshold_steps.png" or not scene.foreground.visible:
			printerr("FAIL: imp turn must use the dedicated contact art behind the door")
			quit(1)
			return
		await RenderingServer.frame_post_draw
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-shoe-plant.png")
		if saved != OK:
			quit(saved)
			return
		target_pose = 3
	if OS.get_cmdline_user_args().has("threshold-steps"):
		if scene.actor.entering_poses.size() != 4 or scene.actor.handheld != null:
			printerr("FAIL: four whole-body poses, with no separate item or helmet")
			quit(1)
			return
		var sheet := "vaulter_empty_threshold.png" if spent else "armored_threshold_stride.png"
		var witnesses := [1, 2, 3] if spent else [2, 3]
		var previous_contact := NAN
		for step: int in witnesses:
			if not await _wait_for(func() -> bool: return scene.actor.threshold_pose == step):
				printerr("FAIL: missing visible threshold step ", step)
				quit(1)
				return
			var pose: AtlasTexture = scene.actor.figure.texture
			var expected_sheet := "vaulter_porch.png" if spent and step == 2 else sheet
			if pose.atlas.resource_path.get_file() != expected_sheet or not scene.foreground.visible:
				printerr("FAIL: the new shoe plant should use the painted costume under the door masks")
				quit(1)
				return
			if not is_nan(previous_contact) and absf(scene.actor.contact.position.x - previous_contact) < 10.0:
				printerr("FAIL: the contact shadow should follow the next weight-bearing shoe")
				quit(1)
				return
			previous_contact = scene.actor.contact.position.x
			await RenderingServer.frame_post_draw
			saved = root.get_texture().get_image().save_png(path.get_basename() + "-step-%d.png" % step)
			if saved != OK:
				quit(saved)
				return
		target_pose = 3
	if not await _wait_for(func() -> bool:
			return not is_instance_valid(scene) or scene.actor.threshold_pose >= target_pose):
		printerr("FAIL: missing second step into the doorway")
		quit(1)
		return
	if not is_instance_valid(scene):
		printerr("FAIL: no dedicated threshold sequence was rendered")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	saved = root.get_texture().get_image().save_png(path.get_basename() + "-inside.png")
	if saved != OK:
		quit(saved)
		return
	if not await _wait_for(func() -> bool: return scene.actor.modulate.a < 0.5):
		printerr("FAIL: the intruder did not disappear into the doorway")
		quit(1)
		return
	if scene.actor.position.y >= scene.ENTRY.y or view.mode != "game":
		printerr("FAIL: the zombie did not step into the opening before loss")
		quit(1)
		return
	if not await _wait_for(func() -> bool: return view.mode == "end"):
		printerr("FAIL: the completed porch cinematic did not open the loss screen")
		quit(1)
		return
	var end = view.get_node("Stage").get_child(0)
	if end.sky.texture != load("res://assets/ui/homestead/yard_loss.png"):
		printerr("FAIL: expected the moonlit yard on defeat")
		quit(1)
		return
	if end.book.visible or end.retry.disabled:
		printerr("FAIL: summary should start closed with an active retry")
		quit(1)
		return
	if report_args.has("report-stages"):
		await create_timer(0.115).timeout
		await RenderingServer.frame_post_draw
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-report-title.png")
		if saved != OK:
			quit(saved)
			return
		if report_args.has("staggered"):
			var heading: Control = end.find_child("Heading",true,false)
			if heading.modulate.a < 0.45 or end.book.visible or end.retry.disabled:
				printerr("FAIL: loss heading first, run summary later, retry remains enabled")
				quit(1)
				return
		if report_args.has("fast-retry"):
			_click(end.retry.get_global_rect().get_center())
			if view.mode != "seeds":
				printerr("FAIL: retry must be clickable before the report finishes entering")
				quit(1)
				return
			print("PASS: 失守战报仍在入场时，点击再开一轮立即进入种子台")
			quit()
			return
		await create_timer(0.125).timeout
		await RenderingServer.frame_post_draw
		saved = root.get_texture().get_image().save_png(path.get_basename() + "-report-stats.png")
		if saved != OK:
			quit(saved)
			return
	await create_timer(0.65).timeout
	_click(end.open_button.get_global_rect().get_center())
	await create_timer(0.25).timeout
	var floor_stats: GridContainer = end.report.get_node("FloorSummary/Metrics")
	var run_stats: GridContainer = end.report.get_node("RunSummary/Metrics")
	var floor_text: Array = floor_stats.get_children().map(func(metric: Node) -> String: return metric.get_node("Value").text)
	var run_text: Array = run_stats.get_children().map(func(metric: Node) -> String: return metric.get_node("Value").text)
	var expected_floor := ["1:27", "31", "18", "1725"] if rich else ["0:00", "0", "0", "0"]
	var expected_run := ["63", "13" if many_badges else "4"] if rich else ["0", "0"]
	if floor_text != expected_floor or run_text != expected_run or not end.book.visible or end.page != 0 or not end.retry.visible or end.retry.size.x <= end.back.size.x:
		printerr("FAIL: separated battle report values, layout or primary action: ", floor_text, " / ", run_text)
		quit(1)
		return
	await RenderingServer.frame_post_draw
	saved = root.get_texture().get_image().save_png(path)
	end.turn_page(1)
	await create_timer(0.24).timeout
	if not rich:
		var empty := end.report.get_node("EmptyBadges") as Label
		if empty.get_theme_font_size("font_size") < 17 or not empty.visible or end.report.has_node("Badges"):
			printerr("FAIL: zero-badge report shows the readable empty status")
			quit(1)
			return
	if report_args.has("hunter-badges") or report_args.has("garden-badges") or many_badges:
		var rack := end.report.get_node("Badges") as Control
		for badge in rack.get_children():
			var badge_id: String = badge.get_meta("passive_id")
			var icon: Texture2D = badge.get_node("Paint").get_child(1).texture
			badge.mouse_entered.emit()
			await process_frame
			if end.badge_tip.icon.texture != icon or end.badge_tip.heading.text != battle.run.catalog.passives[badge_id].name:
				printerr("FAIL: small badge and its disclosure share the same emblem")
				quit(1)
				return
			badge.mouse_exited.emit()
	if many_badges:
		_click(end.report.get_node("BadgeNext").get_global_rect().get_center())
		await process_frame
		if end.offset != 12 or end.badge_tip.visible or end.report.get_node("Badges").get_child_count() != 1:
			printerr("FAIL: final passive must remain accessible with no stale tooltip")
			quit(1)
			return
	end.close_book()
	end.retry.grab_focus()
	if not end.retry.has_focus():
		printerr("FAIL: focus not restored after closing the book")
		quit(1)
		return
	if report_args.has("back-title"):
		_click(end.back.get_global_rect().get_center())
		await process_frame
		await process_frame
		if current_scene == null or current_scene.scene_file_path != "res://scenes/title.tscn":
			printerr("FAIL: the report back button did not reach the title")
			quit(1)
			return
		print("PASS: 空徽章战报及返回标题入口")
		await preload("res://tests/scene_cleanup.gd").finish(self, current_scene)
		quit(saved)
		return
	_click(end.retry.get_global_rect().get_center())
	if view.mode != "seeds":
		printerr("FAIL: retry did not return to crew choice")
		quit(1)
		return
	print("PASS: %s 保持原身份与装备；越线后战斗冻结，跨槛后显示六项战报，再开一轮进入种子台" % intruder_id)
	await preload("res://tests/scene_cleanup.gd").finish(self, view)
	quit(saved)

func _wait_for(condition: Callable) -> bool:
	for i in 180:
		if condition.call(): return true
		await physics_frame
	return false

func _seeds(path: String) -> void:
	var view = load("res://scenes/seed_table.tscn").instantiate()
	root.add_child(view)
	if OS.get_cmdline_user_args().has("drift"):
		await create_timer(6.5).timeout
	await process_frame
	var start = view.get_node("Bottom/Start")
	if not start.disabled:
		printerr("FAIL: empty crew can start")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path.get_basename() + "-empty.png") != OK:
		quit(1)
		return
	var p = view.picked["corn_thrower"]
	_click(p.get_global_rect().get_center())
	await process_frame
	if view.choices != ["corn_thrower"]:
		printerr("FAIL: candidate mouse click didn't add corn")
		quit(1)
		return
	_click(view.get_node("Bottom/Fill").get_global_rect().get_center())
	await process_frame
	if start.disabled or view.choices.size() != 10:
		printerr("FAIL: default fill did not make a valid crew")
		quit(1)
		return
	view.slots[0]._drop_data(Vector2.ZERO, {"plant": "corn_thrower"})
	if view.choices[0] != "corn_thrower":
		printerr("FAIL: active crew failed to move first slot")
		quit(1)
		return
	print("PASS: 候选点击、满十株解锁、编队重排")
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	quit(root.get_texture().get_image().save_png(path))

func _shop(path: String) -> void:
	var view = load("res://scenes/shop.tscn").instantiate()
	var catalog := MintCatalog.from_baseline()
	var run := MintRun.new(catalog, 629)
	run.level = 12
	run.coins = 395
	run.passives = {"supermarket": "purple", "prepared_bag": "purple", "trade_genius": "white", "thorn_nut": "purple"}
	run.add_item("mint", "blue")
	run.add_item("shopping_catalog", "purple")
	view.state = MintIntermission.new(run)
	root.add_child(view)
	await process_frame
	var row: Array = view.market_cards.items
	var offer: Dictionary = row[0][1]
	var card: MintCard = row[0][0]
	if card.caption.get_rect().end.y > card.footer.position.y or card.coin_mark.get_rect().end.x > card.footer.position.x:
		printerr("FAIL: shop listing name, coin and price overlap: ", card.caption.get_rect(), " / ", card.coin_mark.get_rect(), " / ", card.footer.get_rect())
		quit(1)
		return
	_click(card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	if not run.same_offer(offer, run.locked_shop_offer):
		printerr("FAIL: right button did not lock the offer")
		quit(1)
		return
	_click(card.get_global_rect().get_center())
	if not offer.get("sold", false) or not run.locked_shop_offer.is_empty():
		printerr("FAIL: purchasing did not mark the offer sold and clear its lock")
		quit(1)
		return
	# With PAGE_SIZE = 8, seed a second page of passives so pagination controls are exercised directly.
	while view.state.offers.passives.size() <= view.PAGE_SIZE:
		view.state.offers.passives.append(view.state.offers.passives[0].duplicate())
	view.update_market(false)
	await process_frame
	_click(view.get_node("Rack/UpperNav/Right").get_global_rect().get_center())
	if view.pages.passives != 1 or view.pages.items != 0:
		printerr("FAIL: independent shelf pagination")
		quit(1)
		return
	_click(view.get_node("Rack/UpperNav/Left").get_global_rect().get_center())
	var catalog_offer: Dictionary = view.market_cards.passives[1][1]
	var lock_card: MintCard = view.market_cards.passives[1][0]
	_click(lock_card.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	view._show_listing(catalog_offer, lock_card)
	print("PASS: 商店实际右键锁定、左键购买、售罄和独立分页")
	await create_timer(0.44).timeout
	await RenderingServer.frame_post_draw
	var saved := root.get_texture().get_image().save_png(path)
	var longest := ""
	var full_text := ""
	for id: String in catalog.passives:
		var definition: Dictionary = catalog.passives[id]
		var text := catalog.description(definition, definition.rarities.back())
		if text.length() > full_text.length():
			full_text = text
			longest = id
	view._details(lock_card, "passive", longest, catalog.passives[longest].rarities.back(), "已生效")
	await process_frame
	var label: Label = view.tip.description
	if label.text != full_text or not Rect2(Vector2.ZERO, view.size).encloses(view.tip.get_global_rect()) or not view.tip.get_global_rect().encloses(label.get_global_rect()):
		printerr("FAIL: longest tooltip description is not contained in the shop")
		quit(1)
		return
	await RenderingServer.frame_post_draw
	var detail_saved := root.get_texture().get_image().save_png(path.get_basename() + "-long.png")
	print("PASS: 商店最长说明完整，悬浮窗在画面内")
	quit(saved if saved != OK else detail_saved)

func _gold(path: String) -> void:
	var view = load("res://scenes/reward.tscn").instantiate()
	var catalog := MintCatalog.from_baseline()
	var run := MintRun.new(catalog, 148)
	run.level = 10
	view.state = MintReward.new(run, true)
	root.add_child(view)
	await create_timer(0.65).timeout
	var heading: Label = view.get_node("DetailTitle")
	var copy: Label = view.get_node("Description")
	var confirm: Button = view.get_node("Actions/Confirm")
	if not confirm.disabled or not heading.visible or not heading.text.begins_with("预览"):
		printerr("FAIL: preview must not grant a badge")
		quit(1)
		return
	for index in 3:
		var offer: Dictionary = view.state.offers[index]
		_click(view.cards[index].get_global_rect().get_center())
		view.cards[(index + 1) % 3].mouse_entered.emit()
		if not heading.text.begins_with("预览") or view.state.chosen != [index]:
			printerr("FAIL: browsing changes the selection")
			quit(1)
			return
		view.cards[(index + 1) % 3].mouse_exited.emit()
		await create_timer(0.26).timeout
		var data: Dictionary = catalog.passives[offer.id]
		if confirm.disabled or heading.text != "已选 · " + data.name or copy.text != catalog.description(data, offer.rarity) or copy.get_line_count() != copy.get_visible_line_count():
			printerr("FAIL: selected badge name and effect must remain visible")
			quit(1)
			return
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(path.get_basename() + "-%d.png" % index) != OK:
			quit(1)
			return
	_click(view.cards[2].get_global_rect().get_center())
	if not confirm.disabled or not view.state.chosen.is_empty():
		printerr("FAIL: deselect clears claim")
		quit(1)
		return
	_click(view.cards[1].get_global_rect().get_center())
	_click(confirm.get_global_rect().get_center())
	await create_timer(0.30).timeout
	if run.passives.get(view.state.offers[1].id) != "gold" or run.passives.size() != 1:
		printerr("FAIL: claim the selected gold badge once")
		quit(1)
		return
	print("PASS: gold preview, comparison, replacement, deselection and claim")
	quit()

func _reward(path: String) -> void:
	var args := OS.get_cmdline_user_args()
	var layout := args.has("reward-layout")
	var three := args.has("reward-three")
	var view = load("res://scenes/reward.tscn").instantiate()
	var catalog := MintCatalog.from_baseline()
	var run := MintRun.new(catalog, 147)
	run.passives = {"dissatisfied": "white"} if three else {"prepared_choice": "gold", "choice_problem": "gold", "dissatisfied": "white"}
	view.state = MintReward.new(run, false)
	if args.has("reward-long"):
		var orbit: Dictionary = catalog.passives.satellite_orbit
		view.state.offers[0] = {"id": "satellite_orbit", "rarity": orbit.rarities.back()}
	root.add_child(view)
	await process_frame
	if view.cards.size() != (3 if three else 7):
		printerr("FAIL: reward cards must match the original configured count")
		quit(1)
		return
	if layout:
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(path.get_basename() + "-idle.png") != OK:
			quit(1)
			return
		var description: Label = view.get_node("Description")
		var max_index := 0
		var max_length := 0
		for i: int in view.cards.size():
			var offer: Dictionary = view.state.offers[i]
			var count := catalog.description(catalog.passives[offer.id], offer.rarity).length()
			if count > max_length:
				max_length = count
				max_index = i
		view.cards[max_index].mouse_entered.emit()
		await create_timer(0.23).timeout
		var offer: Dictionary = view.state.offers[max_index]
		if description.text != catalog.description(catalog.passives[offer.id], offer.rarity) or description.get_line_count() != description.get_visible_line_count():
			printerr("FAIL: original hover rules must fit the open detail area")
			quit(1)
			return
		if not args.has("before"):
			var heading: Label = view.get_node("DetailTitle")
			var cards_right: float = view.cards.back().get_global_rect().end.x
			if not heading.text.begins_with(catalog.passives[offer.id].name) or cards_right > 980.0:
				printerr("FAIL: detail name and (up to seven) distinct cards")
				quit(1)
				return
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(path.get_basename() + "-detail.png") != OK:
			quit(1)
			return
		view.cards[max_index].mouse_exited.emit()
	_click(view.cards[0].get_global_rect().get_center())
	_click(view.cards[1].get_global_rect().get_center())
	_click(view.cards[2].get_global_rect().get_center())
	view._description(view.state.offers[2])
	if view.state.chosen.size() != (1 if three else 3):
		printerr("FAIL: bonus picks not selectable")
		quit(1)
		return
	print("PASS: 奖励页 %d 项候选、%d 项待确认" % [view.cards.size(), view.state.chosen.size()])
	await create_timer(0.32).timeout
	await RenderingServer.frame_post_draw
	var saved := root.get_texture().get_image().save_png(path)
	if layout and not args.has("before"):
		var refresh: Button = view.get_node("Actions/Refresh")
		_click(refresh.get_global_rect().get_center())
		await process_frame
		if view.state.refreshes != 0 or not view.state.chosen.is_empty() or not view.get_node("Actions/Confirm").disabled or view.get_node("DetailTitle").text != "能力效果":
			printerr("FAIL: refresh resets the detail, count and claim state")
			quit(1)
			return
		print("PASS: 刷新清空待领和说明，候选重新入场")
	quit(saved)

