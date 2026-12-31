extends SceneTree
## Same ordinary bite: no cover, exact break, still shielded, overflow, just planted.
## Two real starfruit volleys, one while settling. Rotation is about soil contact.
func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var args := OS.get_cmdline_user_args()
	var baseline := args.has("baseline")
	var rate := 60 if args.has("timing") else 30
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(800,480) if args.has("small") else Vector2i(1200,720)
	var run := MintRun.new(MintCatalog.from_baseline(),603)
	var world := MintBattle.new(run)
	world.next_sky = 60000.0
	world.waves.next_regular_ms = 60000.0
	world.sun = 500
	var plants: Array[MintPlant] = []
	for row in 4:
		var nut := world.add_plant("wallnut",Vector2i(5,row))
		plants.append(nut)
		if row == 0: continue
		# Three pre-existing shields, not three immediate player inputs.
		world.active_item_until = world.now
		run.add_item("pumpkin","white")
		if not MintItems.activate_in_battle(world,"pumpkin|white",nut.bounds.get_center()): return _fail("shield")
		if row == 1 or row == 3:
			nut.damage(nut.shield - (100.0 if row==1 else 50.0),world.now,run)
	var original := world.add_plant("starfruit",Vector2i(3,3))
	var stage = load("res://scenes/battle.tscn").instantiate()
	stage.state = world
	root.add_child(stage)
	stage.set_process(false)
	stage.set_physics_process(false)
	await process_frame
	var launches := []
	var contacts := []
	world.plant_release.connect(func(p,shots): launches.append([p.cell,stage.state.now,shots.size()]))
	world.projectile_contact.connect(func(kind,_element,_at,_direction,_small): contacts.append([kind,snappedf(stage.state.now,0.1)]))
	var held := []
	var peaks := [0.0,0.0,0.0,0.0,0.0,0.0,0.0]
	var rebounds := peaks.duplicate()
	var drift := 0.0
	var onset := rate/2
	var pressed_at := 0.0
	var body := []
	var trace := PackedStringArray()
	var idle := []
	# Two cells plus the bite gap need ~934 ms of diagonal travel at 300/s.
	for frame in onset + rate*6/5:
		var step := frame-onset
		if step == 0:
			if not world.plant_seed("wallnut",Vector2i(5,4)) or not world.plant_seed("starfruit", Vector2i(3,1)):
				return _fail("place from tray")
			plants.append(world.plants[Vector2i(5,4)])
			plants.append(original)
			plants.append(world.plants[Vector2i(3,1)])
			for row in 5:
				var z := world.add_zombie(row,"normal",false)
				z.x = plants[row].bounds.end.x-1.0
				z.last_bite = world.now-z.bite_interval
		stage.paused = step >= rate/15 and step < rate/6
		var previous := world.now
		stage._physics_process(1.0/rate)
		stage._process(1.0/rate)
		if stage.paused and world.now!=previous: return _fail("clock advanced")
		if step == 0:
			pressed_at = world.now
			if launches.size()!=2 or world.plants_planted!=2: return _fail("missing release/placement")
			for release in launches:
				if release[1]!=world.now or release[2]!=5: return _fail("shot time or count")
			for row in 5:
				var p := plants[row]
				body.append([p.max_health-p.health,p.shield,p.bite_hits])
				if p.hit_until<=world.now: return _fail("missing hit flash")
			if body!=[[100.0,0.0,1],[0.0,0.0,0],[0.0,200.0,0],[50.0,0.0,1],[100.0,0.0,1]]:
				return _fail("absorption or bite "+str(body))
		for i in plants.size():
			var p := plants[i]
			var v: Dictionary = stage.art.peeks[p.get_instance_id()]
			var sprite: Sprite2D = v.sprite
			if step == -1: idle.append(sprite.rotation)
			var since := world.now-p.born
			var toe := sprite.transform * Vector2(0.0,sprite.texture.get_height()*0.5)
			var lift := 0.0
			if i in [4,6] and since<95.0: lift = 17.0*(1.0-pow(since/95.0,2))
			drift = maxf(drift,toe.distance_to(Vector2(0,-lift)))
			if step<0: continue
			if step == rate/15-1: held.append(sprite.transform)
			if stage.paused and sprite.transform!=held[i]: return _fail("pose advanced on pause")
			# The planting bounce and the reaction to a neighbour both
			# scale the sprite independently of its impact spring.
			var settle := maxf(0.0,1.0-since/230.0)
			var w := sin(settle*TAU)*settle
			var shape := Vector2(sprite.scale.x/(1.0+0.09*w),sprite.scale.y/(1.0-0.13*w))
			var gesture: Vector4 = v.get("pose", Vector4.ZERO)
			shape /= Vector2(1.0-gesture.y*0.44, 1.0+gesture.y)
			var impulse := (shape.x/shape.y-1.0) * (1.0 if i<5 else -1.0)
			peaks[i]=maxf(peaks[i],impulse)
			rebounds[i]=minf(rebounds[i],impulse)
			trace.append("%d,%d,%.5f,%.7f,%.7f,%.7f,%.7f,%.7f" % [frame,i,world.now,sprite.position.x,sprite.position.y,sprite.rotation,sprite.scale.x,sprite.scale.y])
			if step==0 and i in [0,3,4,5,6] and impulse<0.14: return _fail("missing impact or shot")
			if world.now-pressed_at>=(335.0 if i<5 else 155.0) and absf(impulse)>0.0001: return _fail("late movement")
			if i in [1,3] and world.now-pressed_at>250.0 and v.overlay.visible: return _fail("stale shell")
		await RenderingServer.frame_post_draw
		if step in [-1,0,rate/5,rate/3,rate/2]:
			if root.get_texture().get_image().save_png(args[0].path_join("spring-%d.png"%step))!=OK: return _fail("save")
	if launches.size()!=2 or contacts.is_empty() or idle.max()-idle.min()<0.01: return _fail("timing or sway "+str([launches,contacts,idle]))
	if drift>0.01 or peaks[2]>0.0001 or (not baseline and peaks[1]>0.0001): return _fail("root or shield")
	for i in [0,3,4,5,6]:
		if rebounds[i]>-0.01: return _fail("no rebound")
	var file := FileAccess.open(args[0].path_join("local.csv"),FileAccess.WRITE)
	file.store_string("\n".join(trace))
	file.close()
	print("ROOT ",root.get_texture().get_image().get_size()," @",rate," max pivot drift ",drift," idle ",idle)
	print("MOTION shape peaks ",peaks," rebound ",rebounds)
	print("MOTION damage/shield/hits ",body," releases ",launches," contacts ",contacts," RNG ",run.rng.state)
	print("PASS: real planting, shell break, overflow, star launch, pause and recovery", " (observed baseline)" if baseline else "")
	await preload("res://tests/scene_cleanup.gd").finish(self, stage)
	quit()

func _fail(reason: String) -> void:
	printerr("FAIL: ",reason)
	quit(1)
