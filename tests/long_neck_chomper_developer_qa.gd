extends SceneTree
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func ck(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _run()->void:
	var base:=OS.get_environment("APPDATA").replace("\\","/").simplify_path()
	if not base.get_file().begins_with("MintLongNeckDeveloper-") or not ProjectSettings.globalize_path("user://").replace("\\","/").begins_with(base+"/"):
		ck(false,"isolated APPDATA required")
		quit(2)
		return
	var catalog:=MintCatalog.from_baseline()
	var camp=load("res://scenes/campaign.tscn").instantiate()
	root.add_child(camp)
	current_scene=camp
	camp._start_campaign(catalog.tuning.DEFAULT_PLANT_LOADOUT)
	await process_frame
	await process_frame
	for pressure in [false,true]:
		if pressure:camp._new_battle(false)
		camp._developer()
		await process_frame
		var world:MintBattle=camp.battle
		world.run.passives={"long_neck_chomper":"gold","double_chomper":"purple","big_chomper":"blue"}
		if pressure:world.run.passives["slow_chew"]="white"
		world.waves.next_regular_ms=100000
		world.next_sky=100000
		world.next_airdrop=100000
		world.events=null
		var plant:=world.add_plant("chomper",Vector2i(4,2))
		for side in [-1.0,1.0]:
			for reach in [65.0,180.0,330.0]:
				var z:=world.add_zombie(2,"buckethead" if pressure else "normal",false)
				z.x=plant.bounds.get_center().x+reach*side-z.width*.5
				z.speed=0
				z.freeze_until=100000
		world.advance(.001)
		for i in 5:world.advance(1.0/60.0)
		ck(not plant.front_chomp_sweep.is_empty() and not plant.rear_chomp_sweep.is_empty(),"started mid-neck action")
		var reference:MintBattle=MintCheckpoint.restore(catalog,MintCheckpoint.pack(world)).battle
		reference.events=null
		var before:=world.now
		var button:Button=null
		for b:Button in camp.panel.find_children("*","Button",true,false):
			if b.text=="逐帧加速模拟 10 秒":
				button=b
				break
		if button==null:
			ck(false,"actual simulation button missing")
			quit(1)
			return
		button.pressed.emit()
		for tick in range(10*Engine.physics_ticks_per_second):reference.advance(1.0/Engine.physics_ticks_per_second)
		var ref:MintPlant=reference.plants[plant.cell]
		ck(absf(world.now-before-10000.0)<0.001 and is_equal_approx(reference.now,world.now),"exact 10s normal physics")
		ck(world.zombies_defeated==reference.zombies_defeated and world.run.coins==reference.run.coins,"same kill and gold counts")
		ck(is_equal_approx(plant.ready_at,ref.ready_at) and is_equal_approx(plant.rear_chomp_ready_at,ref.rear_chomp_ready_at) and plant.state==ref.state and plant.rear_chomp_state==ref.rear_chomp_state,"same mouth clocks/statements")
		ck(plant.front_chomp_sweep.is_empty()==ref.front_chomp_sweep.is_empty() and plant.rear_chomp_sweep.is_empty()==ref.rear_chomp_sweep.is_empty(),"same pending/return state")
		ck(world.zombies.size()==reference.zombies.size(),"same survivors")
		for i in mini(world.zombies.size(),reference.zombies.size()):
			ck(is_equal_approx(world.zombies[i].life,reference.zombies[i].life),"same real survivor damage")
		camp._close_overlay()
	if failures==0:print("PASS actual developer 10-second button from mid-long-neck swallow and pressure, normal 60Hz save-restore reference equal")
	await preload("res://tests/scene_cleanup.gd").finish(self, camp)
	quit(1 if failures else 0)
