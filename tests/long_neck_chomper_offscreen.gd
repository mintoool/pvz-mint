extends SceneTree
const ID := "long_neck_chomper"
var panel:SubViewport
var folder:String
var world:MintBattle
var battle
var front_hits:Array[Dictionary]=[]
var rear_hits:Array[Dictionary]=[]
func _initialize()->void:
	root.hide()
	call_deferred("_run")
func _scenario(dual:bool,pressure:bool,revive:bool)->MintPlant:
	if is_instance_valid(battle):
		battle.queue_free()
		await process_frame
	var run:=MintRun.new(MintCatalog.from_baseline(),432)
	run.passives={ID:"gold","big_chomper":"blue"}
	if dual:run.passives["double_chomper"]="purple"
	if pressure:run.passives["slow_chew"]="blue"
	if revive:run.passives["plant_immortality"]="purple"
	world=MintBattle.new(run)
	world.next_sky=100000.0
	world.waves.next_regular_ms=100000.0
	world.sun=500
	battle=load("res://scenes/battle.tscn").instantiate()
	battle.state=world
	battle.paused=true
	panel.add_child(battle)
	var p:=world.add_plant("chomper",Vector2i(4 if dual else 2,2))
	if revive:
		p.destroy_by_enemy(world.now)
		world.advance(.001)
		world.advance(.9)
	front_hits.clear()
	rear_hits.clear()
	world.chomper_bite.connect(func(_p:MintPlant,z:MintZombie):
		if z!=null:front_hits.append({"z":z,"at":world.now}))
	world.rear_chomper_bite.connect(func(_p:MintPlant,z:MintZombie):
		if z!=null:rear_hits.append({"z":z,"at":world.now}))
	if pressure:
		world.chomper_pressure.connect(func(_p:MintPlant,targets:Array[MintZombie]):
			for z in targets:front_hits.append({"z":z,"at":world.now}))
		world.rear_chomper_pressure.connect(func(_p:MintPlant,targets:Array[MintZombie]):
			for z in targets:rear_hits.append({"z":z,"at":world.now}))
	for distance in [115.0,220.0,360.0]:
		_enemy(p,distance,"buckethead" if pressure else "normal")
		if dual:_enemy(p,-distance,"buckethead" if pressure else "normal")
	battle.art.update_views(.016)
	await process_frame
	return p
func _run()->void:
	folder=OS.get_cmdline_user_args()[0]
	panel=SubViewport.new()
	panel.size=Vector2i(1200,720)
	panel.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(panel)
	var mat=load("res://scripts/ui/materials.gd")
	if mat.emblem("passive",ID).resource_path!="res://assets/ui/passive_badges/long_neck_chomper.png":return _fail("actual approved badge")
	var plant:=await _scenario(false,false,false)
	if not await _capture("00-single-idle.png"):return _fail("idle image")
	var record: Dictionary=battle.art.peeks[plant.get_instance_id()]
	var resting=record.get("double_chomper_rig")
	if resting==null or not resting.visible or resting.heads[0].extended[0].visible:return _fail("ordinary resting neck")
	world.advance(.001)
	battle.art.update_views(.016)
	var anchor:Vector2=record.node.position
	var rig=record.get("double_chomper_rig")
	if rig!=resting or rig.skeleton.get_bone_count()!=10 or rig.parts.size()!=8:return _fail("real single long-neck skeleton")
	if rig.heads[0].neck.position!=rig.leaves[0].position or absf(rig.heads[0].foot.x)>1.0:return _fail("single stem must start in the leaf heart")
	for frame in range(1,27):
		world.advance(1.0/60.0)
		battle.art.update_views(1.0/60.0)
		if record.node.position.distance_to(anchor)>0.1:return _fail("planted root moved")
		if frame in [4,8,12,14,16,20,26]:
			if not await _capture("single-%02d-%dms.png"%[frame,roundi(frame*1000.0/60.0)]):return _fail("single continuous frame")
		if frame==8 and (rig.heads[0].head.position.x<75.0 or not rig.heads[0].extended[0].visible):return _fail("real neck extension missing")
		if frame==14 and (rig.heads[0].head.position.x<240.0 or front_hits.size()<2 or front_hits.size()>3):return _fail("outbound head reaches far zone")
		if frame==26 and (not plant.front_chomp_sweep.is_empty() or front_hits.size()!=3 or not rig.visible or rig.heads[0].extended[0].visible or rig.heads[0].head.scale.y<1.08):return _fail("no return hits and normal single appears")
	if world.zombies_defeated!=3:return _fail("exact three swallowed")
	plant=await _scenario(true,false,false)
	if not await _capture("dual-00-idle.png"):return _fail("dual idle")
	world.advance(.001)
	battle.art.update_views(.016)
	record=battle.art.peeks[plant.get_instance_id()]
	rig=record.double_chomper_rig
	anchor=record.node.position
	if rig.skeleton.get_bone_count()!=14:return _fail("actual dual skeleton")
	for frame in range(1,27):
		world.advance(1.0/60.0)
		battle.art.update_views(1.0/60.0)
		if record.node.position.distance_to(anchor)>0.1 or not rig.root_bone.is_visible_in_tree():return _fail("dual root moved")
		for h in rig.heads:
			if h.neck.get_parent()!=rig.root_bone or h.neck.position!=h.foot:return _fail("extension detached from shared base")
		if frame in [6,10,14,17,23,26]:
			if not await _capture("dual-%02d-%dms.png"%[frame,roundi(frame*1000.0/60.0)]):return _fail("dual continuous frame")
		if frame==10 and (not rig.heads[0].extended[0].visible or not rig.heads[1].extended[0].visible):return _fail("two connected extended stems required")
		if frame==26 and (front_hits.size()!=3 or rear_hits.size()!=3 or world.zombies_defeated!=6):return _fail("dual 3 each outbound, no return kills")
	plant=await _scenario(true,true,true)
	# The original pressure cadence stays two seconds even when no targets
	# were present right after revival. Wait for its actual scheduled tick.
	world.advance(maxf(0.001,(maxf(plant.ready_at,plant.rear_chomp_ready_at)-world.now)/1000.0+0.001))
	world.advance(.001)
	battle.art.update_views(.016)
	for frame in range(1,27):
		world.advance(1.0/60.0)
		battle.art.update_views(1.0/60.0)
		if frame==12:
			rig=battle.art.peeks[plant.get_instance_id()].double_chomper_rig
			for part:Sprite2D in rig.parts:
				if part.material==null or part.material.get_shader_parameter("immortal_gray")!=1.0:return _fail("all art gray after revive")
			for h:Dictionary in rig.heads:
				for line:Line2D in h.extended:
					var color:=line.default_color
					if not is_equal_approx(color.r,color.g) or not is_equal_approx(color.g,color.b):return _fail("long stem gray after revive")
			if not await _capture("revived-gray-pressure-200ms.png"):return _fail("gray long stems")
		if frame==26 and (front_hits.size()!=3 or rear_hits.size()!=3 or world.zombies_defeated!=0):return _fail("true non-consumption long bite")
	print("PASS actual GPU grounded one/two head skeletons, same-frame outbound contact, connected stretching stems, 3+6 targets, gray long-neck pressure; return untouched")
	await preload("res://tests/scene_cleanup.gd").finish(self, panel)
	quit()

func _enemy(p:MintPlant,offset:float,kind:String)->void:
	var z:=world.add_zombie(p.cell.y,kind,false)
	z.x=p.bounds.get_center().x+offset-z.width*.5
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
