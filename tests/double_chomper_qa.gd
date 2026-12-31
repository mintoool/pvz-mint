extends SceneTree
const ID := "double_chomper"
const CELL := Vector2i(4,2)
var c:=MintCatalog.from_baseline()
var failures:=0
var front:int=0
var rear:int=0
func _initialize()->void:
	call_deferred("_test")
func ck(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func field(passives:Dictionary={}) -> MintBattle:
	var r:=MintRun.new(c,81)
	r.passives=passives.duplicate()
	r.plant_loadout=["chomper","peashooter"]
	var b:=MintBattle.new(r)
	b.events=null
	b.waves.next_regular_ms=100000.0
	b.next_sky=100000.0
	b.next_airdrop=100000.0
	return b

func enemy(b:MintBattle,p:MintPlant,shift:float,kind:="normal",lane:=2)->MintZombie:
	var z:=b.add_zombie(lane,kind,false)
	z.x=p.bounds.get_center().x+shift-z.width*.5
	z.speed=0.0
	z.freeze_until=100000.0
	return z

func _watch(b:MintBattle)->void:
	front=0
	rear=0
	b.chomper_bite.connect(func(_p:MintPlant,_z:MintZombie):front+=1)
	b.rear_chomper_bite.connect(func(_p:MintPlant,_z:MintZombie):rear+=1)

func _test()->void:
	ck(c.passives[ID].rarities==["purple"],"purple only")
	var r:=MintRun.new(c,1)
	r.apply_wisdom({})
	r.plant_loadout=["sunflower"]
	ck(not r.can_offer_passive(ID,"purple"),"requires chomper")
	r.plant_loadout=["chomper"]
	ck(r.can_offer_passive(ID,"purple") and not r.can_offer_passive(ID,"gold"),"natural purple")
	ck(not preload("res://scripts/campaign/wisdom.gd").nodes().any(func(n:Dictionary)->bool:return n.id==ID),"not a paid leaf")
	# Without ability, the original ordinary front swallow still works.
	var b:=field()
	var p:=b.add_plant("chomper",CELL)
	var f:=enemy(b,p,100)
	var back:=enemy(b,p,-100)
	_watch(b)
	b.advance(.017)
	ck(f.life<=0 and back.life>0 and front==1 and rear==0,"ordinary only facing front")
	ck(p.state=="digesting" and p.art=="chomper_full","old state and art")
	# Native update from both sides at once; no second damage on shared boundary.
	b=field({ID:"purple","digestive_tablet":"gold","big_stomach":"gold"})
	p=b.add_plant("chomper",CELL)
	f=enemy(b,p,80)
	back=enemy(b,p,-80)
	var more:=enemy(b,p,145)
	var other_row:=enemy(b,p,-80,"normal",1)
	var outside:=enemy(b,p,-210)
	var f_dead:float=f.life
	_watch(b)
	b.advance(.017)
	ck(f_dead>0 and f.life<=0 and back.life<=0 and more.life>0 and other_row.life>0 and outside.life>0,"near in both separate directions, range and row")
	ck(b.zombies_defeated==2 and front==1 and rear==1,"exactly two kills/animations")
	ck(p.state=="digesting" and p.rear_chomp_state=="digesting","both digest")
	var duration:=float(b.t.CHOMPER_DIGEST_TIME)-float(b.run.passive_value("digestive_tablet"))*1000
	ck(is_equal_approx(p.ready_at-b.now,duration) and is_equal_approx(p.rear_chomp_ready_at-b.now,duration),"digestive tablet each mouth")
	var prior:=p.health
	p.damage(100.0,b.now,b.run)
	ck(is_equal_approx(prior-p.health,10.0),"shared HP gets big stomach once, not twice")
	# Let only the rear digest one second later; restore exact distinct timers.
	p.rear_chomp_ready_at+=1000.0
	var snap:=MintCheckpoint.pack(b)
	var copy:MintBattle=MintCheckpoint.restore(c,snap).battle
	var cp:MintPlant=copy.plants[CELL]
	ck(cp.ready_at==p.ready_at and cp.rear_chomp_ready_at==p.rear_chomp_ready_at and cp.front_chomp_bite_at==p.front_chomp_bite_at and cp.rear_chomp_bite_at==p.rear_chomp_bite_at,"independent saved clocks and cues")
	ck(cp.health==p.health and cp.state=="digesting" and cp.rear_chomp_state=="digesting","shared saved health/states")
	copy.now=cp.ready_at
	MintPlantActions.update(cp,copy,0)
	ck(cp.state=="swallowing" and cp.rear_chomp_state=="digesting","front independent swallow")
	copy.now=cp.ready_at
	MintPlantActions.update(cp,copy,0)
	ck(cp.state=="digesting" and cp.rear_chomp_state=="digesting","front already reconsumes second zombie while rear digesting")
	# Vanguards can have two different meals at once, including after a save.
	b=field({ID:"purple","vanguard_chomp":"blue"})
	p=b.add_plant("chomper",CELL)
	b.add_plant("peashooter",CELL+Vector2i.RIGHT)
	enemy(b,p,-80)
	b.advance(.017)
	copy=MintCheckpoint.restore(c,MintCheckpoint.pack(b)).battle
	cp=copy.plants[CELL]
	ck(cp.front_ate_plant and cp.state=="digesting" and cp.rear_chomp_state=="digesting","mixed meal restored")
	var rig:=preload("res://scripts/ui/double_chomper_rig.gd").new()
	root.add_child(rig)
	rig.build(Vector2(94,86))
	rig.update_pose(cp,copy.now+400.0,copy.t.CHOMPER_SWALLOW_DURATION,null,copy.t.HIT_FLASH_DURATION,0.0)
	for i in 2:
		var prey:=rig.heads[i].head.get_node_or_null("Mouthful") as Sprite2D
		ck((prey!=null and prey.visible)==(i==1),"only rear jaw shows a hand")
		if prey!=null:
			ck(prey.texture is AtlasTexture and prey.texture.region==Rect2(420,176,82,110),"only hand exposed")
		var cheek: Sprite2D = rig.heads[i].crown
		ck(cheek.visible and cheek.texture == MintPlantCombatArt.full_head(i==1) and cheek.texture.get_size() == (Vector2(1084,795) if i==0 else Vector2(427,320)),"each jaw uses its own high-resolution meal")
		ck(not rig.heads[i].lower.visible and not rig.heads[i].lining.visible,"no doubled teeth")
	ck(rig.heads[0].crown.texture != rig.heads[1].crown.texture,"separate high-resolution plant and zombie meal textures")
	copy.now=cp.ready_at
	MintPlantActions.update(cp,copy,0)
	rig.update_pose(cp,copy.now+0.5*copy.t.CHOMPER_SWALLOW_DURATION,copy.t.CHOMPER_SWALLOW_DURATION,null,copy.t.HIT_FLASH_DURATION,0.0)
	for hand in rig.find_children("Mouthful","Sprite2D",true,false):
		ck(not hand.visible,"wrist retracts before the jaws reopen")
	rig.free()
	copy.now=cp.ready_at
	enemy(copy,cp,80)
	MintPlantActions.update(cp,copy,0)
	ck(cp.state=="digesting" and not cp.front_ate_plant,"next zombie replaces plant meal")
	# Rear-only possession still receives 90 percent damage mitigation.
	b=field({ID:"purple","big_stomach":"gold"})
	p=b.add_plant("chomper",CELL)
	back=enemy(b,p,-70)
	b.advance(.017)
	ck(p.state=="" and p.rear_chomp_state=="digesting" and back.life<=0,"rear-only eating")
	prior=p.health
	p.damage(100.0,b.now,b.run)
	ck(is_equal_approx(prior-p.health,10.0),"rear-only stomach")
	# Old save omitted all new fields and should continue as an ordinary plant.
	var old:=MintCheckpoint.pack(field())
	b=field()
	p=b.add_plant("chomper",CELL)
	old=MintCheckpoint.pack(b)
	for k in ["rear_chomp_state","rear_chomp_ready_at","front_chomp_bite_at","rear_chomp_bite_at","front_chomp_pressure","rear_chomp_pressure"]:
		old.battle.plants[0].erase(k)
	copy=MintCheckpoint.restore(c,old).battle
	cp=copy.plants[CELL]
	ck(not cp.front_ate_plant and cp.rear_chomp_state=="" and cp.front_chomp_bite_at<0 and cp.rear_chomp_bite_at<0,"old save initialized defaults")
	# Slow chew must use plant damage, boss multiplier, separate rear clock.
	b=field({ID:"purple","slow_chew":"blue","boss_hunter":"gold","big_chomper":"gold"})
	p=b.add_plant("chomper",CELL)
	p.damage_multiplier=2.0
	var boss:=enemy(b,p,-140,"gargantuar")
	var wing:=enemy(b,p,130,"winged")
	f=enemy(b,p,85)
	back=enemy(b,p,-85)
	var middle:=enemy(b,p,0,"buckethead")
	var b0:=boss.life
	var w0:=wing.life
	var f0:=f.life
	var r0:=back.life
	var mid0:=middle.life
	_watch(b)
	b.advance(.017)
	ck(is_equal_approx(b0-boss.life,300.0),"rear boss damage and shared actual multiplier")
	ck(wing.life==w0,"winged immune")
	ck(is_equal_approx(f0-f.life,200.0) and is_equal_approx(r0-back.life,200.0),"front/rear chew damage")
	ck(is_equal_approx(mid0-middle.life,200.0),"center assigned once")
	ck(front==1 and rear==1 and p.front_chomp_pressure and p.rear_chomp_pressure,"separate animated pressure bites")
	ck(is_equal_approx(p.ready_at-b.now,2000) and is_equal_approx(p.rear_chomp_ready_at-b.now,2000),"separate chew timers")
	# Actual revive preserves clocks, returns shared health, no new seeds.
	b=field({ID:"purple","plant_immortality":"purple"})
	p=b.add_plant("chomper",CELL)
	back=enemy(b,p,-70)
	b.advance(.017)
	var previous_ready:=p.rear_chomp_ready_at
	var max_hp:=p.max_health
	p.destroy_by_enemy(b.now)
	b.advance(.001)
	ck(p.immortality_used and is_equal_approx(p.max_health,max_hp*.5) and p.rear_chomp_ready_at==previous_ready,"revive same plant/rear clock")
	ck(b.plants[CELL]==p,"same living plant")
	for far in [false, true]:
		for pressure in [false, true]: _test_jaws(far, pressure)
	if failures==0:print("PASS Double Chomper: native front/rear swallow, disjoint targeting, independent digestion/chew, shared HP and buffs, boss/winged, save/legacy, revival, purple pool")
	quit(1 if failures else 0)

# Probe just beyond the two ink seams in the 520 x 224 root painting.
# A swing can uncover grass here even when all five pivots stay together.
func _check_leaves(rig) -> void:
	var pins := [Vector2(222,54), Vector2(320,49), Vector2(92,95), Vector2(442,92)]
	for i in 4:
		var blade: Sprite2D = rig.leaves[i+1].get_child(0)
		var behind: Sprite2D = rig.leaves[0 if i < 2 else i-1].get_child(0)
		var edge := blade.to_global(pins[i] - rig.HEART)
		ck(behind.is_pixel_opaque(behind.to_local(edge)), "exposed leaf seam at " + str(pins[i]))

# Sample both independent chains on the live action clock. A blink-sized test
# at full extension would miss the one-frame pop when a jaw starts returning.
func _test_jaws(far: bool, pressure: bool) -> void:
	var passives := {ID:"purple"}
	if far: passives.long_neck_chomper = "gold"
	if pressure: passives.slow_chew = "blue"
	var b := field(passives)
	var p := b.add_plant("chomper", CELL)
	var rig := preload("res://scripts/ui/double_chomper_rig.gd").new()
	root.add_child(rig)
	rig.build(Vector2(94, 86))
	var initial: Array[Vector2] = []
	var previous: Array[Vector2] = []
	var maximum := Vector2.ZERO
	for h: Dictionary in rig.heads:
		initial.append(h.neck.global_position)
		previous.append(Vector2.ZERO)
		var target := enemy(b, p, (238.0 if far else 80.0) * float(h.facing))
		if pressure: target.life = 2000.0
	for frame in 104:
		if frame > 0: b.advance(1.0 / 60.0)
		if frame == 35: p.damage(1.0, b.now, b.run)
		if frame == 48 and not pressure:
			p.ready_at = b.now
			p.rear_chomp_ready_at = b.now + 100.0
		rig.update_pose(p, b.now, b.t.CHOMPER_SWALLOW_DURATION, null, b.t.HIT_FLASH_DURATION, 0.0)
		_check_leaves(rig)
		for i in 2:
			var h: Dictionary = rig.heads[i]
			ck(h.neck.global_position.distance_to(initial[i]) < 0.001, "root slid")
			ck(h.neck.position.distance_to(rig.leaves[0].position) < 1.0, "stem outside leaf heart")
			var tip := rig.anchor("neck","top") - rig.anchor("neck","foot")
			ck(h.neck_paint.to_global(tip).distance_to(h.neck.to_global(h.rest_head)) < 0.001, "painted stem missed hinge")
			ck(h.upper.global_position == h.lower.global_position, "separated jaw hinge")
			var pose := Vector2(h.lower.rotation, h.head.scale.y)
			if frame > 0: maximum = maximum.max((pose - previous[i]).abs())
			previous[i] = pose
			if frame == 0 or frame == 31:
				var open := frame == 0 or pressure
				ck(h.lining.visible == open, "mouth lining follows its own jaw")
				ck(h.lining.get_parent() == h.head and h.lining.z_index < h.lower.z_index, "lining behind teeth")
			if frame == 31:
				ck((pose.y > 1.08) != pressure, "only consumed prey should bulge")
			if h.extended[0].visible:
				var line: Line2D = h.extended[0]
				ck(line.to_global(line.points[-1]).distance_to(h.head.global_position) < 0.001, "stem lost head")
	ck(maximum.x < 0.34 and maximum.y < 0.06, "jaw or cheeks popped %s" % maximum)
	rig.free()
