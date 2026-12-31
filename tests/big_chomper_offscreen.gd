extends SceneTree
const ID := "big_chomper"
const CELL := Vector2i(4,2)
var panel:SubViewport
var folder:String
var world:MintBattle
var battle
func _initialize()->void:
	root.hide()
	call_deferred("_run")
func _scenario(dual:bool,pressure:bool)->MintPlant:
	if is_instance_valid(battle):
		battle.queue_free()
		await process_frame
	var run:=MintRun.new(MintCatalog.from_baseline(),432)
	run.passives={ID:"gold"}
	if dual:run.passives["double_chomper"]="purple"
	if pressure:run.passives["slow_chew"]="blue"
	world=MintBattle.new(run)
	world.next_sky=100000.0
	world.waves.next_regular_ms=100000.0
	battle=load("res://scenes/battle.tscn").instantiate()
	battle.state=world
	battle.paused=true
	panel.add_child(battle)
	var plant:=world.add_plant("chomper",CELL)
	# Stationary actual foes already converged within the reachable lane.
	for i in 5:
		_enemy(plant,40.0+i*32.0,"buckethead" if pressure else "normal")
		if dual:_enemy(plant,-40.0-i*32.0,"buckethead" if pressure else "normal")
	battle.art.update_views(.016)
	await process_frame
	return plant
func _run()->void:
	folder=OS.get_cmdline_user_args()[0]
	panel=SubViewport.new()
	panel.size=Vector2i(1200,720)
	panel.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(panel)
	var p:=await _scenario(false,false)
	if not await _capture("01-single-five-targets.png"):return _fail("initial single fixture")
	world.advance(.001)
	world.advance(.056)
	battle.art.update_views(.016)
	if world.zombies_defeated!=5 or battle.art.swallowed.size()!=5:return _fail("all five actual swallowed sprites retained")
	var delays:Array[float]=[]
	for view:Dictionary in battle.art.swallowed:delays.append(float(view.swallow_delay))
	delays.sort()
	if delays!=[0.0,12.0,24.0,36.0,48.0]:return _fail("individual visual paths must be staggered within one action")
	if not await _capture("02-single-five-swallowed.png"):return _fail("single bite screenshot")
	world.advance(.065)
	battle.art.update_views(.016)
	if not await _capture("03-single-five-converging.png"):return _fail("single convergence screenshot")
	world.advance(.30)
	battle.art.update_views(.016)
	if not battle.art.swallowed.is_empty() or p.state!="digesting":return _fail("all sprites finish once, one digestion")
	if not await _capture("04-single-digesting.png"):return _fail("single digestion screenshot")
	p=await _scenario(true,false)
	if not await _capture("05-dual-ten-targets.png"):return _fail("dual fixture")
	world.advance(.001)
	world.advance(.056)
	battle.art.update_views(.016)
	if world.zombies_defeated!=10 or battle.art.swallowed.size()!=10:return _fail("both mouths consume five at once")
	var front_count:=0
	var back_count:=0
	for view:Dictionary in battle.art.swallowed:
		if view.swallow_facing==1.0:front_count+=1
		else:back_count+=1
	if front_count!=5 or back_count!=5:return _fail("visual victims choose appropriate mouth")
	if not await _capture("06-dual-ten-swallowed.png"):return _fail("ten victims bite screenshot")
	world.advance(.065)
	battle.art.update_views(.016)
	if not await _capture("07-dual-ten-converging.png"):return _fail("two directions convergence screenshot")
	world.advance(.30)
	battle.art.update_views(.016)
	if not battle.art.swallowed.is_empty() or p.state!="digesting" or p.rear_chomp_state!="digesting":return _fail("dual same-action digestion")
	if not await _capture("08-dual-both-digesting.png"):return _fail("dual digest screenshot")
	p=await _scenario(false,true)
	world.advance(.001)
	world.advance(.075)
	battle.art.update_views(.016)
	if battle.art.plant_strikes.pressure.size()!=1 or battle.art.plant_strikes.pressure[0].hits.size()!=5:return _fail("true 5 pressure contacts in one event")
	if not await _capture("09-slow-chew-five-damaged.png"):return _fail("chew screenshot")
	p=await _scenario(true,true)
	world.advance(.001)
	world.advance(.075)
	battle.art.update_views(.016)
	if battle.art.plant_strikes.pressure.size()!=2:return _fail("two mouth pressure events")
	if battle.art.plant_strikes.pressure[0].facing!=1.0 or battle.art.plant_strikes.pressure[1].facing != -1.0:return _fail("mirrored rear pressure arc")
	for cue in battle.art.plant_strikes.pressure:
		if cue.hits.size()!=5:return _fail("each pressure event exactly five")
	if not await _capture("10-dual-slow-chew-ten-damaged.png"):return _fail("dual pressure screenshot")
	print("PASS native GPU real swallowed sprites in own arc (5+10) and pressure events (5+10); one action each mouth, no mere simultaneous disappearance")
	await preload("res://tests/scene_cleanup.gd").finish(self, panel)
	quit()

func _enemy(plant:MintPlant,offset:float,kind:String)->void:
	var z:=world.add_zombie(plant.cell.y,kind,false)
	z.x=plant.bounds.get_center().x+offset-z.width*.5
	z.speed=0.0
func _capture(filename:String)->bool:
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	var im:=panel.get_texture().get_image()
	return not im.is_empty() and im.save_png(folder.path_join(filename))==OK
func _fail(reason:String)->void:
	printerr("FAIL: ",reason)
	quit(1)
