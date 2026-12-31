extends Node2D
class_name MintBattleArt

const BodySize := preload("res://scripts/ui/zombie_proportions.gd")
const LawnMeter := preload("res://scripts/ui/lawn_meter.gd")
const StrideSkin := preload("res://scripts/ui/stride_skin.gd")
const GIANT_STEP := 6.5
const WildDog := preload("res://scripts/ui/wild_dog_art.gd")
const BossFinish := preload("res://scripts/ui/boss_finish.gd")
const MelonHead := preload("res://scripts/ui/watermelon_head_drop.gd")
const ACTOR_SHADER = preload("res://ui/shaders/silhouette.gdshader")
const MINE_BUTTON := preload("res://ui/shaders/mine_button.gdshader")
const MINT_WARD := preload("res://ui/shaders/mint_ward.gdshader")
const MELON_ATLAS := preload("res://assets/combat/watermelon_painted_motion.png")
const MELON_FRUIT := preload("res://assets/combat/watermelon_painted_fruit.png")
const MELON_ELEMENT := preload("res://scripts/ui/melon_element_art.gd")
const MELON_FRAME := Vector2(460, 398)
const MELON_LAUNCH := Vector2(0.280919, 0.112728)
const MELON_RELEASE_MS := 4000.0 / 60.0
const LobPath := preload("res://scripts/ui/lob_path.gd")
const MELON_BODY_SCALE := 1.24
const MELON_HELD_RATIO := 0.31
const MelonCrack := preload("res://scripts/ui/watermelon_crack_fx.gd")
const MELON_FLIGHT_SPAN := MelonCrack.FRUIT_SPAN
const EFFECTS = "res://assets/effects/"
const PLANTS = "res://assets/portraits_v2/plants/"
const ZOMBIES = "res://assets/portraits_v2/zombies/"
const SHADOW := preload("res://assets/combat/ground_shadow.svg")
const RUNNER_POP := preload("res://assets/combat/runner_soot_pop.png")
const RUNNER_POP_REGIONS := [Rect2(287, 161, 476, 409), Rect2(1183, 71, 645, 525)]
const DANCE_FLOOR := preload("res://ui/shaders/dance_floor.gdshader")
const LEAD_BEAT_DISTANCE := 26.0
const LEAD_BLEND_MS := 82.0
const GIANT_UNDER_TRAY := 0.82
const HAMMER_FALL_MS := 170.0
const HAMMER_CONTACT_MS := 108.0
const HAMMER_RECOVER_MS := StrideSkin.Mallet.RECOVERY_MS
const Elements := preload("res://scripts/ui/element_signals.gd")
const StemRig := preload("res://scripts/ui/plant_stem_rig.gd")
const ScaredyRig := preload("res://scripts/ui/scaredy_rig.gd")
const PlantSpring := preload("res://scripts/ui/plant_spring.gd")
const PlantFace := preload("res://scripts/ui/plant_expression.gd")
const Reactions := preload("res://scripts/ui/plant_reactions.gd")
const SquashRig := preload("res://scripts/ui/squash_rig.gd")
const DoubleChomper := preload("res://scripts/ui/double_chomper_rig.gd")
const PlantPigment := preload("res://scripts/ui/plant_pigment.gd")
const BracedFall := preload("res://scripts/ui/braced_fall.gd")
const GearContact := preload("res://scripts/ui/gear_contact.gd")
const AshFall := preload("res://scripts/ui/ash_fall.gd")
const OrdinaryExit := preload("res://scripts/ui/ordinary_exit.gd")
const PoleSet := preload("res://scripts/ui/pole_set.gd")
const DEFEAT_GROUND_MS := BracedFall.CONTACT
const DEFEAT_END_MS := 530.0
const HIT_PEAK_MS := 35.0
const HIT_RETURN_MS := 90.0
const HIT_TILT := deg_to_rad(2.5)
const Sunflower := preload("res://scripts/ui/sunflower_motion.gd")
const MOWER_ATLAS := preload("res://assets/combat/mower_pvz_refresh.png")
const MOWER_REGION := Rect2(0, 0, 280, 234)
const MOWER_WHEELS := preload("res://ui/shaders/mower_wheels.gdshader")
const MOWER_CLIPPINGS := preload("res://assets/combat/mower_grass_clippings.png")
const MOWER_CHIPS := [Rect2(204, 255, 296, 210), Rect2(952, 317, 293, 141), Rect2(1700, 335, 240, 126)]
const LOCAL_QUAKE_FISSURE := preload("res://assets/effects/local_quake_fissure.png")
const MINE_DEBRIS := [Vector3(-35, 26, 0.12), Vector3(-21, 17, 0.28), Vector3(18, 32, 0.14),
	Vector3(41, 21, 0.23), Vector3(29, 13, 0.38)]
var actors: Node2D
var shadows: Node2D
const BOSS_HP_FRAME := preload("res://assets/combat/boss_hp_frame.svg")
# A giant's meter sits at 10 + 110; actual hit accents are at 124.
const CROWD_BAR_Z := 113
var crowd_bars: Array[Rect2] = []
var crowd_last_frame := false
var seed_counts := PackedInt32Array()
var seed_limits := PackedFloat32Array()

var model: MintBattle
var projection: MintLawnProjection
var peeks: Dictionary = {}
var reactions := Reactions.new()
var current: Dictionary = {}
var textures: Dictionary = {}
var flash_materials: Dictionary = {}
var revival_materials: Dictionary = {}
var track_views: Array[Sprite2D] = []
var track_shadows: Array[Sprite2D] = []
var mower_frame: AtlasTexture
var mower_clippings := Node2D.new()
var mower_trails: Array[Vector3] = []
var writer_effects: MintWriterEffects
var projectile_fx: MintProjectileEffects
var plant_launch: MintPlantLaunch
var corn_ground_fx: MintProjectileEffects
var watermelon_impact := MelonCrack.new()
var watermelon_cels: Array[AtlasTexture] = []
var plant_strikes: MintPlantStrikes
var lane_payloads: MintLanePayloads
var plant_lifecycle: MintPlantLifecycle
var cut_textures := {}
var dance_cues := {}
var chomp_cues := {}
var hammer_cues := {}
var swallowed: Array[Dictionary] = []
var retired_plants: Array[Dictionary] = []
var retired_enemies: Array[Dictionary] = []
var paper_debris: Array[MintNewspaperDebris] = []
var pole_drops: Array[Dictionary] = []
var loose_canopies: Array[Dictionary] = []
var football_chips: Array[Dictionary] = []
var helmet_falls: Array[MintHelmetFall] = []
var runner_burst_art: Array[AtlasTexture] = []
var scatter_batches := {}
var landing_clips: Array[AnimationPlayer] = []
var board_tweens: Array[Dictionary] = []

func _ready() -> void:
	shadows = Node2D.new()
	shadows.z_index = 4
	add_child(shadows)
	mower_clippings.z_index = 23
	add_child(mower_clippings)
	mower_clippings.draw.connect(_draw_mower_clippings)
	actors = Node2D.new()
	actors.z_index = 10
	actors.y_sort_enabled = true
	add_child(actors)
	writer_effects = MintWriterEffects.new()
	writer_effects.z_index = 137
	writer_effects.hide()
	add_child(writer_effects)
	projectile_fx = MintProjectileEffects.new()
	projectile_fx.z_index = 126
	add_child(projectile_fx)
	plant_launch = MintPlantLaunch.new()
	# The brief rim glint stays legible through the shot cluster, below bosses and HUD.
	plant_launch.z_index = 98
	add_child(plant_launch)
	corn_ground_fx = MintProjectileEffects.new()
	# Paint the split over the struck cap, including the boss layer.
	corn_ground_fx.z_index = 126
	add_child(corn_ground_fx)
	watermelon_impact.z_index = 126
	add_child(watermelon_impact)
	plant_strikes = MintPlantStrikes.new()
	plant_strikes.z_index = 77
	add_child(plant_strikes)
	lane_payloads = MintLanePayloads.new()
	lane_payloads.z_index = 7
	add_child(lane_payloads)
	plant_lifecycle = MintPlantLifecycle.new()
	plant_lifecycle.z_index = 8
	add_child(plant_lifecycle)

func _flash_surface(strength: float) -> ShaderMaterial:
	var step := roundi(strength * 20.0)
	if step == 0: return null
	if not flash_materials.has(step):
		var shared := ShaderMaterial.new()
		shared.shader = ACTOR_SHADER
		shared.set_shader_parameter("flash", step / 20.0)
		flash_materials[step] = shared
	return flash_materials[step]

func _flash(sprite: Sprite2D, strength: float) -> void:
	var surface := _flash_surface(strength)
	if sprite.material != surface: sprite.material = surface
# Desaturate the *final* painted surface, preserving all preexisting anatomy,
# motion, hit flash and elemental shaders. Never modify a cached live material
# shared with a normal plant or zombie.
func _revival_finish(sprite: Sprite2D, view: Dictionary) -> void:
	var source := sprite.material as ShaderMaterial
	if source != null and source.get_shader_parameter("immortal_gray") == 1.0: return
	if source != null and (source == view.get("pea_body") or source == view.get("button")):
		source.set_shader_parameter("immortal_gray", 1.0)
		return
	var key := source.get_instance_id() if source != null else 0
	if not revival_materials.has(key):
		var tone := ShaderMaterial.new() if source == null else source.duplicate() as ShaderMaterial
		if source == null: tone.shader = ACTOR_SHADER
		tone.set_shader_parameter("immortal_gray", 1.0)
		revival_materials[key] = tone
	sprite.material = revival_materials[key]

func _finish_figure(sprite: Sprite2D, strength: float) -> void:
	BossFinish.ink(sprite, sprite.texture, strength, true)

const TOMBSTONE_ART := preload("res://assets/combat/tombstone_painted.png")
const COIN_DROP_ART := preload("res://assets/combat/orchard_token.tres")
var tombstone_nodes: Dictionary = {}
var rise_cues: Dictionary = {}
var coin_pops: Array[Dictionary] = []

func connect_model(battle: MintBattle, camera: MintLawnProjection) -> void:
	model = battle
	reactions.bind(model,peeks)
	projection = camera
	writer_effects.world = battle
	writer_effects.projection = camera
	plant_strikes.projection = camera
	lane_payloads.projection = camera
	plant_lifecycle.projection = camera
	lane_payloads.fire_rows = model.fire_lanes
	model.writer_cut.connect(_writer_cut)
	model.plant_revived.connect(_on_plant_revived)
	model.dance_summon.connect(_dance_summon)
	model.hammer_contact.connect(_hammer_contact)
	model.imp_thrown.connect(_imp_thrown)
	model.edge_imp_thrown.connect(_edge_imp_thrown)
	model.tombstone_spawn.connect(_tombstone_spawn)
	model.gold_drop.connect(_gold_drop)
	model.zombie_defeated.connect(_mark_defeat)
	model.effect.connect(effect)
	model.coin_credited.connect(_on_coin_credited)
	model.plant_release.connect(plant_launch.record)
	model.plant_placed.connect(_on_plant_placed)
	model.shroom_evolved.connect(_on_shroom_evolved)
	model.shroom_fume.connect(_on_shroom_fume)
	model.zombie_hypnotized.connect(_on_zombie_hypnotized)
	model.plant_dug.connect(_on_plant_dug)
	model.plant_bitten.connect(_bite_side)
	model.plant_eaten.connect(_plant_eaten)
	model.chomper_bite.connect(_chomper_bite)
	model.chomper_pressure.connect(_chomper_pressure)
	model.rear_chomper_bite.connect(_rear_chomper_bite)
	model.rear_chomper_pressure.connect(_rear_chomper_pressure)
	model.projectile_contact.connect(_projectile_contact)
	model.status_spread.connect(_status_spread)
	model.lob_launched.connect(_lob_launched)
	model.lob_contact.connect(_lob_contact)
	model.plant_impact.connect(_plant_impact)
	model.pepper_sweep.connect(_on_pepper_sweep)
	model.melon_impact.connect(_on_melon_impact)

func _on_plant_revived(p: MintPlant) -> void:
	plant_lifecycle.play("revived", p, model.now)

func _on_coin_credited(_amount: int, point: Vector2) -> void:
	_scatter("credit", projection.point(point))

func _on_plant_placed(p: MintPlant) -> void:
	plant_lifecycle.play("placed", p, model.now)

func _on_plant_dug(p: MintPlant) -> void:
	_retire_plant(p, "dug", -1)

func _on_pepper_sweep(cell: Vector2i, rows: Array[int], cold: bool) -> void:
	lane_payloads.sweep(cell, rows, cold, model.now)

func _on_melon_impact(cell: Vector2i, area: Rect2) -> void:
	lane_payloads.meteor(cell, area, model.now)

func sprite_asset(path: String) -> Texture2D:
	if path == ZOMBIES + "wild_dog": return WildDog.cel(16)
	if path == PLANTS + MintPlant.AIR_BARRIER_KIND: return TrialNut
	if path == EFFECTS + "miner_mound": return MintBossStoryArt.miner_burrow(0.0)
	if path in [ZOMBIES + "imp", ZOMBIES + "exploder", ZOMBIES + "gargantuar"]:
		var id := path.trim_prefix(ZOMBIES)
		return MintZombieVisuals.preview(id, id)
	if path == ZOMBIES + "winged": return MintZombieVisuals.preview("winged", "winged")
	if path in [ZOMBIES + "pole_vault", ZOMBIES + "pole_vault_no_pole"]:
		return MintVaulterArt.stride(path.ends_with("_no_pole"), 0.0).texture
	if path in [ZOMBIES + "football", ZOMBIES + "football_damaged"]:
		return MintZombieVisuals.preview("football", path.trim_prefix(ZOMBIES))
	if path in [ZOMBIES + "miner", ZOMBIES + "writer", ZOMBIES + "writer_writing"]:
		var portrait := path.trim_prefix(ZOMBIES)
		return MintZombieVisuals.preview(portrait.trim_suffix("_writing"), portrait)
	if path in [ZOMBIES + "dancing", ZOMBIES + "backup_dancer"]:
		return MintZombieVisuals.preview("dancer" if path.ends_with("dancing") else "backup_dancer", path.trim_prefix(ZOMBIES))
	if not textures.has(path):
		textures[path] = Library.plant_art(path.trim_prefix(PLANTS)) if path.begins_with(PLANTS) else load(path + ".png") as Texture2D
	return textures[path]

func _sprite(parent: Node, path: String, extent: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	parent.add_child(sprite)
	sprite.texture = sprite_asset(path)
	sprite.scale = Vector2.ONE * minf(extent.x / sprite.texture.get_width(), extent.y / sprite.texture.get_height())
	return sprite

func _anchor_for(actor: Object, health: bool) -> Dictionary:
	var key := actor.get_instance_id()
	current[key] = true
	if not peeks.has(key):
		var anchor := Node2D.new()
		if health: actors.add_child(anchor)
		else: add_child(anchor)
		var sprite := Sprite2D.new()
		anchor.add_child(sprite)
		var meter: ProgressBar
		if health:
			meter = LawnMeter.new()
			anchor.add_child(meter)
		var shadow: Sprite2D
		if health:
			shadow = Sprite2D.new()
			shadow.texture = SHADOW
			shadows.add_child(shadow)
		peeks[key] = {"node": anchor, "sprite": sprite, "path": "", "meter": meter,
			"overlay": null, "shadow": shadow, "rig": null,
			"enemy": false, "distance": 0.0, "last_x": NAN, "hit_mark": 0.0}
	return peeks[key]

func _view_for(actor: Object, path: String, extent: Vector2, health: bool = false, displayed: Texture2D = null) -> Dictionary:
	var view := _anchor_for(actor, health)
	# A flight atlas frame should not first load an unrelated base PNG.
	if view.path != path or (displayed != null and view.sprite.texture != displayed):
		view.path = path
		view.sprite.texture = displayed if displayed != null else sprite_asset(path)
	view.sprite.scale = Vector2.ONE * minf(extent.x / view.sprite.texture.get_width(), extent.y / view.sprite.texture.get_height())
	return view

func plant_extent(id: String, portrait: String) -> Vector2:
	var extent := Vector2(83, 82)
	if id == "starfruit": extent = Vector2(94, 84)
	elif id == "watermelon": extent = Vector2(99, 87)
	elif id == "garlic": extent = Vector2(66, 65)
	elif id == "coffee_shroom":
		match portrait:
			"coffee_scaredy": extent = Vector2(66, 86)
			"coffee_scaredy_hide": extent = Vector2(66, 50)
			"coffee_fume": extent = Vector2(86, 78)
			"coffee_gloom": extent = Vector2(90, 82)
			_: extent = Vector2(58, 54)
	elif id == "spikeweed": extent = Vector2(95, 34)
	elif id == MintPlant.AIR_BARRIER_KIND: extent = Vector2(76, 128)
	elif portrait.begins_with("wallnut_tall"): extent = Vector2(81, 120)
	elif portrait.begins_with("peashooter_threepeater"): extent.x = 92
	elif portrait == "chomper_double": extent = Vector2(94,86)
	elif portrait == "sunflower_twin_barrage": extent = Vector2(88, 84)
	elif portrait == "sunflower_barrage": extent = Vector2(84, 85)
	extent.x = minf(extent.x, projection.cell_size().x - 4.0)
	return extent

func update_views(delta: float) -> void:
	current.clear()
	for id: int in dance_cues.keys():
		if model.now >= dance_cues[id]: dance_cues.erase(id)
	for id: int in chomp_cues.keys():
		if model.now - float(chomp_cues[id].at) >= 245.0: chomp_cues.erase(id)
	for id: int in hammer_cues.keys():
		if model.now - float(hammer_cues[id].at) >= HAMMER_RECOVER_MS: hammer_cues.erase(id)
	_update_mower_views()
	_sync_dropped_poles()
	for index in range(loose_canopies.size()-1,-1,-1):
		var cloth := loose_canopies[index]
		_fold_canopy(cloth,Vector2.ZERO)
		if not cloth.canopy.visible:
			cloth.canopy.queue_free()
			loose_canopies.remove_at(index)
	_sync_football_chips()
	for index in range(helmet_falls.size() - 1, -1, -1):
		if not helmet_falls[index].sync(model.now):
			helmet_falls[index].queue_free()
			helmet_falls.remove_at(index)
	_sync_board_fx()
	writer_effects.sync()
	projectile_fx.sync(model.now)
	corn_ground_fx.sync(model.now)
	watermelon_impact.sync(model.now)
	plant_launch.begin_frame(model.now)
	plant_strikes.sync(model.now)
	lane_payloads.sync(model.now)
	plant_lifecycle.sync(model.now)
	for index in range(paper_debris.size() - 1, -1, -1):
		if not paper_debris[index].sync(model.now):
			paper_debris[index].queue_free()
			paper_debris.remove_at(index)
	reactions.scan()
	var crowns: Array[Rect2] = []
	for p: MintPlant in model.plants.values():
		var base := Vector2(p.bounds.get_center().x, p.bounds.end.y + 3)
		var portrait := _plant_look(p)
		if portrait == "coffee_scaredy_hide": portrait = "coffee_scaredy"
		var p_size := plant_extent(p.id, portrait)
		var view := _view_for(p, PLANTS + portrait, p_size, true)
		var gesture := reactions.sample(p,view)
		var node: Node2D = view.node
		var sprite: Sprite2D = view.sprite
		var stem := MintPeaMotion.profile(p)
		if portrait == "coffee_scaredy": stem = MintPeaMotion.STEMS.coffee_scaredy
		if p.id == "sunflower" and portrait.begins_with("sunflower_twin"): stem = MintPeaMotion.STEMS.sunflower_twin
		var rooted_stem := not stem.is_empty()
		var sway := 0.0 if rooted_stem else sin((model.now + p.cell.x * 156 + p.cell.y * 217) * 0.003) * 0.035
		node.position = projection.point(base)
		var fire_age := model.now - p.last_shot if (p.id == "sunflower" and p.last_shot >= 0.0 and portrait.ends_with("_barrage")) else -1.0
		var spitting := fire_age >= 0.0 and fire_age < 138.0 and ResourceLoader.exists(PLANTS + portrait + "_fire.png")
		var base_tex: Texture2D = _watermelon_pose(p) if p.id == "watermelon" else (
			sprite_asset(PLANTS + portrait) if portrait.begins_with("wallnut_tall") else _trimmed(PLANTS + portrait))
		sprite.texture = _trimmed(PLANTS + portrait + "_fire") if spitting else base_tex
		if p.id == "wallnut":
			var wear := MintPlantCombatArt.stage(p.health / p.max_health)
			var thorn := portrait == "wallnut_thorn"
			if wear > 0:
				if portrait.begins_with("wallnut_tall"): sprite.texture = _tall_wallnut_wear(portrait, wear)
				else: sprite.texture = MintPlantCombatArt.guard_pose(1 if thorn else 0, wear)
			# Both shells lose a piece at the upper-right ridge. First sight
			# (including restore) seeds the current stage without a new hit.
			if wear > int(view.get("shell_wear", wear)):
				plant_strikes.shell_crack(node.position + Vector2(p_size.x * 0.34, -p_size.y * 0.72), node.position.y, model.now, wear)
			view["shell_wear"] = wear
		var fit_tex := base_tex if spitting else sprite.texture
		sprite.scale = Vector2.ONE * minf(p_size.x / fit_tex.get_width(), p_size.y / fit_tex.get_height())
		if p.id == "watermelon": sprite.scale *= MELON_BODY_SCALE
		var since := maxf(0.0, model.now - p.born)
		var settle := maxf(0.0, 1.0 - since / 230.0)
		sprite.scale *= Vector2(1 + sin(settle * TAU) * 0.09 * settle, 1 - sin(settle * TAU) * 0.13 * settle)
		if p.id == "coffee_shroom":
			var ev_at := float(view.get("shroom_evolve_at", -INF))
			var ev_age := model.now - ev_at
			if ev_age >= 0.0 and ev_age < 260.0:
				var eu := 1.0 - ev_age / 260.0
				sprite.scale *= Vector2(1.0 + sin(eu * TAU) * 0.16 * eu, 1.0 - sin(eu * TAU) * 0.18 * eu)
		var stem_roll := Vector4.ZERO
		var stem_flex := Vector4.ZERO
		var swell := 1.0
		if p.id == "coffee_shroom" and p.shroom_stage >= 4:
			var puff := clampf((model.now - p.last_shot) / 220.0, 0.0, 1.0)
			swell += 0.078 * sin(puff * PI)
		elif fire_age >= 0.0 and fire_age < 185.0:
			swell += 0.043 * sin(PI * minf(1.0, fire_age / 70.0))
			swell -= 0.024 * sin(PI * maxf(0.0, (fire_age - 70.0) / 115.0))
		var stem_bend := Vector4.ZERO
		var stem_limb := Vector4.ZERO
		if p.id in ["wallnut", "chomper", "starfruit", "potato_mine", "squash"]:
			var breath := PlantSpring.rest(p, view, model.now, float(model.t.HIT_FLASH_DURATION))
			sway = breath.x
			sprite.scale *= breath.y
		var spring := Vector3.ZERO
		if p.id == "wallnut" and p.hit_until > 0.0:
			var elapsed := PlantSpring.body_age(p,view,model.now,float(model.t.HIT_FLASH_DURATION))
			spring = PlantSpring.sample(PlantSpring.BRACE,elapsed)
		elif p.id == "starfruit" and p.last_shot >= 0.0:
			spring = PlantSpring.sample(PlantSpring.VOLLEY,model.now-p.last_shot)
		if spring != Vector3.ZERO:
			sprite.scale *= Vector2(1.0+spring.x,1.0+spring.y)
			sway += spring.z
		if not rooted_stem and p.id != "chomper":
			sway += gesture.x
			sprite.scale *= Vector2(1.0-gesture.y*0.44,1.0+gesture.y)
		sprite.rotation = sway
		sprite.position = Vector2(0.0, -sprite.texture.get_height() * sprite.scale.y * 0.5)
		# Rotate about the soil contact, not the image center. Bloom and bite
		# cels supply their own painted root below and still take precedence.
		if p.id == "watermelon":
			# Art was authored on a common canvas; leave leaf roots pinned
			# while the ladle pivots, rather than shifting the full sprite.
			sprite.rotation = 0.0
			sprite.position.x = -4.0
		sprite.position = sprite.position.rotated(sprite.rotation)
		var jump := 0.0
		if p.id == "squash":
			jump = _squash_pose(p, base, p_size, view)
		elif p.id == "chomper":
			var dual := portrait == "chomper_double"
			# Keep the same jaw joints and leaf root through idle, sweeps,
			# chewing and recovery. Swapping to a full portrait moved the hinge.
			if DoubleChomper.available():
				if not view.has("double_chomper_rig") or view.get("chomper_rig_dual",false)!=dual:
					if view.has("double_chomper_rig"):
						view.double_chomper_rig.queue_free()
						for key in view.keys():
							if str(key).begins_with("double_rim_"): view.erase(key)
					var rig := DoubleChomper.new()
					node.add_child(rig)
					# Rebuilding a pair under an existing pumpkin must keep
					# the new leaf fan behind the front of the shell.
					node.move_child(rig, sprite.get_index() + 1)
					rig.build(p_size,dual)
					view["double_chomper_rig"] = rig
					view["chomper_rig_dual"] = dual
				view.double_chomper_rig.show()
				sprite.hide()
			else:
				if view.has("double_chomper_rig"): view.double_chomper_rig.hide()
				sprite.show()
				_chomper_pose(p, sprite, p_size)
		elif p.id == "cherry_bomb" and p.state == "second_blast":
			var remaining := p.ready_at - model.now
			var emerge := 1.0 - smoothstep(490.0, 680.0, remaining)
			var brace := 1.0 - smoothstep(65.0, 245.0, remaining)
			sprite.modulate.a = emerge
			sprite.scale *= (0.53 + 0.47 * emerge - 0.14 * brace + 0.24 * (1.0 - smoothstep(0.0, 65.0, remaining)))
			sprite.rotation += sin(remaining * 0.056) * 0.09 * brace
			sprite.position = Vector2(0.0, -sprite.texture.get_height() * sprite.scale.y * 0.5).rotated(sprite.rotation)
		var cue: Dictionary = plant_lifecycle.active.get(p.cell, {})
		if cue.get("kind") == "placed" and float(cue.at) == p.born:
			var arrival := clampf(since / 95.0, 0.0, 1.0)
			var lift := 17.0 * (1.0 - arrival * arrival)
			sprite.position.y -= lift
			jump = maxf(jump, lift)
		if p.id == "sunflower":
			var silhouette := (actors.transform * node.transform * sprite.transform) * sprite.get_rect()
			silhouette.size.y *= 0.70
			crowns.append(silhouette)
		_shadow_at(view.shadow, node.position, Vector2(58 if p.id == "wallnut" else 51, 17), jump)
		if p.id == "squash": view.shadow.visible = sprite.visible
		var glow := 0.30 if model.now < p.hit_until else 0.0
		var color_kind := MintSeedLooks.element(p.id, model.run)
		if p.id == "peashooter":
			if "ice_fire" in p.bonus_passives: color_kind = "ice_fire"
			elif "fire_pea" in p.bonus_passives: color_kind = "fire"
			elif "ice_pea" in p.bonus_passives: color_kind = "ice"
		var split_stem := bool(stem.get("forked",false)) or (p.id == "peashooter" and portrait.ends_with("_split"))
		var amount := 1.0
		var stem_rig: StemRig = view.get("stem_rig")
		if stem_rig != null: stem_rig.active = rooted_stem
		if rooted_stem:
			if stem_rig == null:
				stem_rig = ScaredyRig.new() if p.id == "coffee_shroom" else StemRig.new()
				stem_rig.build(sprite, p.id == "corn_thrower")
				view["stem_rig"] = stem_rig
			var motion := MintPeaMotion.sample(p, stem, view, model.now, float(model.t.HIT_FLASH_DURATION))
			var nod := MintPeaMotion.nod(p, stem, motion, model.now)
			nod += gesture.x
			motion.w += gesture.x*0.24
			motion.z -= gesture.y*0.38
			var flex := MintPeaMotion.follow(p, stem, view, model.now)
			# The melon has an authored throwing arm. The flower stays on
			# its living stalk through anticipation, opening and recovery.
			if p.id == "watermelon" and p.last_shot >= 0.0:
				var age := model.now - p.last_shot
				amount = 1.0 - smoothstep(0.0, 65.0, age) + smoothstep(230.0, 444.0, age)
			elif p.id == "sunflower":
				if not stem_rig.bloom: stem_rig.bloom = Sunflower.new()
				var bloom := stem_rig.bloom
				bloom.sample(_bloom_age(p,view),split_stem)
				nod += bloom.tilt
				motion = bloom.lift(motion)
				flex = bloom.follow(flex,split_stem)
			stem_rig.pose(sprite, stem, motion * amount, split_stem, nod * amount,
				MintPeaMotion.limb_profile(stem, model.now - p.last_shot), swell, Vector4(0,0,1,1).lerp(flex,amount))
			stem_bend = stem_rig.bend
			stem_limb = stem_rig.limb
			stem_roll = stem_rig.roll
			stem_flex = stem_rig.flex
			MintPeaMotion.paint(sprite, view, stem_bend, split_stem, glow,
				PlantPigment.profile(portrait), PlantPigment.details(portrait), stem_limb, MintSeedLooks.pea_color_index(color_kind) if p.id == "peashooter" else 0, stem_roll, model.now, stem_flex)
			if p.id == "coffee_shroom":
				var sunny := model.run.has_passive("sun_shroom")
				if view.get("sun_cap", false) != sunny:
					view.pea_body.set_shader_parameter("sun_cap", sunny)
					view["sun_cap"] = sunny
			if p.id == "watermelon" and view.get("melon_style") != color_kind:
				# Each live plant has its own bone uniforms. Only share the
				# palette with the tray, never another plant's motion.
				var palette := MintSeedLooks.finish(color_kind, 0.0, true)
				var paint: ShaderMaterial = view.pea_body
				paint.set_shader_parameter("melon", palette != null)
				paint.set_shader_parameter("alloy", color_kind == "alloy")
				if palette:
					for tone in ["dark_tone","light_tone"]:
						paint.set_shader_parameter(tone, palette.get_shader_parameter(tone))
				view.melon_style = color_kind
		elif p.id == "potato_mine" and p.ready_at - model.now < 600.0:
			_mine_rise(view, sprite, p.ready_at - model.now, glow)
		elif color_kind.is_empty(): _flash(sprite, glow)
		else:
			var finish := MintSeedLooks.finish(color_kind, glow, p.id == "watermelon", p.id == "starfruit")
			if sprite.material != finish: sprite.material = finish
		if p.immortality_used: _revival_finish(sprite, view)
		if view.has("double_chomper_rig") and view.double_chomper_rig.visible:
			view.double_chomper_rig.response(view.get("display_mood",""),view.get("feeling",0.0),view.get("attention",Vector2.ZERO))
			view.double_chomper_rig.update_pose(p, model.now, float(model.t.CHOMPER_SWALLOW_DURATION), sprite.material, float(model.t.HIT_FLASH_DURATION), jump, projection.stretch.x)
		view.meter.visible = (p.health < p.max_health or p.shield > 0.0) and p.state != "second_blast"
		view.meter.value = clampf(p.health / p.max_health, 0.0, 1.0)
		_pumpkin(view, p)
		_shield_bar(view, p)
		_hypno_plant_aura(view, p)
		_sync_latte_heal_fx(view, p)
		var protected_for := p.mint_until - model.now
		_mint_rim(view, "mint_rim", sprite, 0.0 if not sprite.visible else protected_for, stem_bend, split_stem, stem_limb, p.immortality_used, stem_roll, stem_flex)
		if view.has("squash_rig"): view.squash_rig.ward(view.get("mint_rim"))
		if view.has("double_chomper_rig"):
			var dual = view.double_chomper_rig
			for part_index in dual.parts.size():
				_mint_rim(view, "double_rim_%d" % part_index, dual.parts[part_index], protected_for if dual.visible else 0.0, Vector4.ZERO, false, Vector4.ZERO, p.immortality_used)
		if view.overlay != null:
			_mint_rim(view, "mint_shell_rim", view.overlay, protected_for if (p.has_pumpkin_shell and p.shield > 0.0) else 0.0, Vector4.ZERO, false, Vector4.ZERO, p.immortality_used)
		if rooted_stem: stem_rig.pose_leaves(p,view,model.now,amount)
		if stem_rig is ScaredyRig: stem_rig.crouch(p,view,model.now)
		PlantFace.sync(model,p,view,portrait,color_kind)
		plant_launch.follow(p, portrait, sprite, stem_rig)
	plant_launch.end_frame()
	_sync_tombstones()
	_sync_coin_pops(delta)
	crowd_bars.clear()
	var heads := {}
	var wounded: Array[MintZombie] = []
	for z in model.zombies:
		_zombie(z)
		if z.worker and z.life <= 0.0: continue
		var actor: Dictionary = peeks[z.get_instance_id()]
		if not actor.node.visible: continue
		if actor.meter.visible: wounded.append(z)
		# Fixed face bounds prevent a walk-cycle bob from moving a bar.
		if z.row > 0 and actor.visual_height > 87.0 and z.airdrop_until < 0.0 and z.id != "winged":
			if not heads.has(z.row): heads[z.row] = []
			var x: float = actor.node.position.x + 13.0*z.direction()
			var width := 26.0 if z.boss else 19.0
			heads[z.row].append(Rect2(x-width,actor.node.position.y-actor.visual_height,2*width,62))
	for z in wounded:
		var view: Dictionary = peeks[z.get_instance_id()]
		if heads.has(z.row+1) and z.id != "backup_dancer":
			_clear_faces(view,heads[z.row+1])
		if z.id == "gargantuar": crowd_bars.append(view.meter.get_global_rect())
	if crowd_last_frame or not crowd_bars.is_empty(): _separate_foot_meters()
	var barrage := _measure_barrage()
	var star_density := 0.0
	if model.projectiles.size() > 12:
		var flying_stars := 0
		for shot: MintProjectile in model.projectiles:
			if shot.type == "star" and shot.orbit_owner == null: flying_stars += 1
		star_density = smoothstep(12.0, 44.0, flying_stars)
	var clustered := model.run.has_passive("threepeater") and model.run.has_passive("gatling_pea")
	for p in model.projectiles:
		if p.type == "pea":
			_pea_flight(p,clustered)
			continue
		var span := MELON_FLIGHT_SPAN if p.type == "watermelon" else (34.0 if p.type == "spore_long" else (28.0 if p.type == "spore_small" else (26.0 if p.type == "thorn_burst" else (25.0 if p.type == "sunflower_seed" else (17.0 if p.small_star else 29.0)))))
		var path := EFFECTS + p.art()
		var tex := MintProjectileEffects.star_texture(p.element) if p.type == "star" else (
			MintCornArt.flight(p.corn_variant) if p.type == "corn" else (MELON_ELEMENT.fruit(p.melon_color()) if p.type == "watermelon" else _trimmed(path)))
		var view := _view_for(p, path, Vector2.ONE * span, false, tex)
		view.node.position = projection.point(p.position)
		view.node.z_index = 80
		view.sprite.flip_h = p.heading < 0
		if p.type in ["spore_small", "spore_long", "sunflower_seed"]:
			var port: Vector3 = plant_launch.muzzles.get(p.get_instance_id(), Vector3.ZERO)
			if port.z > 0.0:
				view.node.position = MintPlantLaunch.depart(view.node.position, port, p.heading)
				view.sprite.scale *= 1.0 - 0.45 * port.z
			if p.type == "sunflower_seed":
				var veil := _seed_cover(p) * (1.0 - port.z) if barrage else 0.0
				view.sprite.scale *= 1.0 - 0.30 * veil
				view.sprite.modulate.a = 1.0 - 0.80 * veil
		if p.type == "star":
			view.sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			var tip: Vector3 = plant_launch.star_tips.get(p.get_instance_id(), Vector3.ZERO)
			if tip.z > 0.0:
				view.node.position = view.node.position.lerp(Vector2(tip.x, tip.y), tip.z)
				view.sprite.scale *= 1.0 - 0.60 * tip.z
			# Keep dense crossfire legible without blanketing friendly faces.
			# Do not fade the owner's orbit or the initial tip flash.
			view.sprite.modulate.a = 1.0
			if star_density > 0.0 and p.orbit_owner == null:
				var weight := star_density * (1.0 - tip.z)
				var plant: MintPlant = model.plants.get(model.lawn.cell_at(p.position))
				if plant != null:
					var distance := p.position.distance_to(plant.bounds.get_center())
					view.sprite.modulate.a -= weight * 0.60 * (1.0 - smoothstep(16.0, 45.0, distance))
				if not p.small_star: view.sprite.scale *= 1.0 - weight * 0.20
			var spin := model.now * 0.0046
			var angle := p.velocity.angle() if p.orbit_owner == null else p.orbit_angle + PI * 0.5
			view.sprite.rotation = angle + sin(spin) * 0.10 if p.element == "fire" else spin + angle
			if p.element == "fire": view.sprite.offset.x = -tex.get_width() * 0.09
			# While the star remains anchored to its owner, it belongs to the
			# owner's visible aura. A free projectile keeps its normal palette.
			var orbit_gray := p.orbit_owner != null and p.orbit_owner.immortality_used
			if orbit_gray: _revival_finish(view.sprite, view)
			elif view.get("orbit_gray", false): view.sprite.material = null
			view["orbit_gray"] = orbit_gray
		elif p.type == "thorn_burst":
			view.sprite.rotation = p.velocity.angle()
		elif p.type in ["spore_small", "spore_long"]:
			var puff_pulse := 1.0 + 0.08 * sin(model.now * 0.018 + float(p.get_instance_id() % 13))
			view.sprite.scale *= puff_pulse
			view.sprite.rotation = sin(model.now * 0.013 + float(p.get_instance_id() % 7)) * 0.16
			var last_wisp := float(view.get("spore_wisp_at", -INF))
			if model.now - last_wisp >= 55.0:
				view["spore_wisp_at"] = model.now
				var cloud := _trimmed(EFFECTS + "fume_cloud")
				var wisp := Sprite2D.new()
				wisp.texture = cloud
				wisp.z_index = 79
				wisp.position = view.node.position + Vector2(-5.0 * float(p.heading), sin(model.now * 0.025) * 3.0)
				wisp.rotation = fposmod(model.now * 0.01, TAU)
				var cw := maxf(1.0, cloud.get_width())
				var base_w := 24.0 if p.type == "spore_long" else 19.0
				wisp.scale = Vector2.ONE * (base_w / cw)
				wisp.modulate = Color(0.84, 0.50, 1.0, 0.56)
				add_child(wisp)
				var tw := _board_tween(wisp).set_parallel()
				tw.tween_property(wisp, "position", wisp.position + Vector2(-12.0 * float(p.heading), -4.0), 0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(wisp, "scale", Vector2.ONE * ((base_w * 1.45) / cw), 0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(wisp, "modulate:a", 0.0, 0.19)
				tw.chain().tween_callback(wisp.queue_free)
		elif p.type == "corn":
			_corn_flight(view, p)
		elif p.type == "watermelon":
			_watermelon_flight(view, p)
	for drop in model.suns:
		var span := 76.0 if model.run.has_passive("sun_inflation") else 61.0
		if drop.small: span *= 0.68
		var view := _view_for(drop, EFFECTS + "sunshine", Vector2.ONE * span)
		view.node.position = _sun_position(drop, view)
		view.node.z_index = 100
		view.node.modulate.a = 1.0
		# A falling sun passes behind a crown. At rest it must be visible
		# in the same spot that the player can collect it.
		if drop.state != "collecting":
			for crown in crowns:
				if crown.grow(span * 0.42).has_point(view.node.position):
					if drop.state == "waiting":
						view.node.z_index = actors.z_index + 1
						view.node.modulate.a = 0.85
					else:
						view.node.z_index = actors.z_index - 1
					break
		view.sprite.rotation = sin(model.now * 0.003) * 0.055
	for key in peeks.keys():
		if not current.has(key):
			var old: Dictionary = peeks[key]
			if old.enemy and old.node.visible:
				if old.has("canopy") and old.canopy.visible: _release_canopy(old)
				if old.has("swallow_to"):
					_hide_live_readouts(old)
					old["swallow_scale"] = old.node.scale
					old.node.z_index = 15
					swallowed.append(old)
				elif old.has("instant_exit"):
					old.node.queue_free()
					old.shadow.queue_free()
				elif old.has("defeat_kind"): _begin_defeat(old)
				else: _death(old)
			elif old.has("retire_kind"):
				old.meter.hide()
				var shield_meter: ProgressBar = old.get("shield_meter")
				if shield_meter != null: shield_meter.hide()
				old["retire_origin"] = old.node.position
				retired_plants.append(old)
			else:
				old.node.queue_free()
				if old.shadow != null: old.shadow.queue_free()
			peeks.erase(key)
			rise_cues.erase(key)
	if not projectile_fx.relays.is_empty(): projectile_fx.follow_relays(peeks)
	_update_swallowed()
	_update_retired_plants()
	_update_retired_enemies()

# Twin barrages can put more than 40 seeds in one lane. Keep the muzzle
# and the final approach legible, and let the faces show through between.
func _measure_barrage() -> bool:
	if model.projectiles.size() <= 8 or not model.run.has_passive("sunflower_seed_barrage"): return false
	var rows := model.lawn.shape.y
	if seed_counts.size() != rows:
		seed_counts.resize(rows)
		seed_limits.resize(rows)
	seed_counts.fill(0)
	seed_limits.fill(INF)
	for shot: MintProjectile in model.projectiles:
		if shot.type == "sunflower_seed": seed_counts[shot.row] += 1
	for z: MintZombie in model.zombies:
		if z.targetable(): seed_limits[z.row] = minf(seed_limits[z.row], z.x)
	return true

func _seed_cover(shot: MintProjectile) -> float:
	if seed_counts[shot.row] <= 8: return 0.0
	var cell := model.lawn.cell_at(shot.position)
	if not model.plants.has(cell): return 0.0
	var tile := model.lawn.cell_rect(cell)
	var offset := absf(shot.position.x - tile.get_center().x) / tile.size.x
	var face := 1.0 - smoothstep(0.25, 0.50, offset)
	var flight := smoothstep(18.0, 48.0, seed_limits[shot.row] - shot.position.x)
	return face * flight * smoothstep(8.0, 22.0, seed_counts[shot.row])

# A pea has one fixed facing, element and texture for its entire flight. The
# Sprite2D is the anchor: no parent, meter, health state or per-tick atlas lookup.
func _pea_flight(p: MintProjectile, clustered: bool) -> void:
	var key := p.get_instance_id()
	var packed := clustered and p.heading > 0
	current[key] = true
	if not peeks.has(key):
		var body := Sprite2D.new()
		body.texture = _trimmed(EFFECTS + p.art())
		body.flip_h = p.heading < 0
		body.z_index = 80
		add_child(body)
		peeks[key] = {"node":body, "sprite":body, "enemy":false, "shadow":null, "packed":not packed}
	var view: Dictionary = peeks[key]
	var sprite: Sprite2D = view.sprite
	if view.packed != packed:
		# Only the forward four-shot lanes stay compact beyond the port.
		var span := 29.0
		if packed: span = 17.0 if p.element == "fire" else (15.0 if p.element == "ice" else 14.0)
		view.packed = packed
		view["base"] = Vector2.ONE * minf(span/sprite.texture.get_width(),span/sprite.texture.get_height())
		view["inset"] = Vector2(-p.heading * span * 0.13,0) if p.element == "fire" else Vector2.ZERO
		view["opening"] = packed or (p.heading > 0 and plant_launch.packed_peas.has(key))
		sprite.scale = view.base
		sprite.modulate.a = 1.0
	sprite.position = projection.point(p.position) + Vector2(view.inset) + Vector2(plant_launch.double_pea_offsets.get(key, 0.0), 0.0)
	var port: Vector3 = plant_launch.muzzles.get(key, Vector3.ZERO)
	if view.opening or port.z > 0.0:
		var size := plant_launch.pea_departure(p, 0.56 if packed else 0.42)
		var alpha := plant_launch.pea_opacity(p) if packed else 1.0
		if port.z > 0.0:
			var gap := (sprite.position.x - port.x) * p.heading
			sprite.position = MintPlantLaunch.depart(sprite.position, port, p.heading)
			size = minf(size, 1.0 - 0.53 * port.z)
			alpha *= 1.0 - port.z * (1.0 - smoothstep(-14.0, 1.0, gap))
		sprite.scale = Vector2(view.base) * size
		sprite.modulate.a = alpha
		view.opening = size < 1.0 or alpha < 1.0

func _bloom_age(p: MintPlant, view: Dictionary) -> float:
	var previous := float(view.get("sun_deadline",p.ready_at))
	view.sun_deadline = p.ready_at
	# A suspended clock advances the deadline every tick. Firing helmets
	# keep their own muzzle pose. Neither should announce a false bloom.
	if model.run.has_passive("sunflower_seed_barrage") or (model.sunflower_rate() <= 0.0 and model.now >= p.fertilizer_until):
		view.erase("sun_bloom_at")
		return INF
	if p.ready_at > previous + 0.001 and previous <= model.now + 0.001:
		view.sun_bloom_at = previous
		reactions.neighbors(p.cell,"bloom")
	var age := model.now - float(view.get("sun_bloom_at",-INF))
	if age <= Sunflower.TAIL: return age
	var until := p.ready_at - model.now
	return -until if until >= 0.0 and until <= Sunflower.LEAD else INF

func _set_flower_cel(sprite: Sprite2D, twin: bool, phase: int, extent: Vector2) -> void:
	var cel := MintPlantCombatArt.flower_pose(twin, phase)
	sprite.texture = cel.texture
	sprite.scale = Vector2.ONE * (extent.x / 691.0 if twin else extent.y / 688.0)
	sprite.offset = sprite.texture.get_size() * 0.5 - Vector2(cel.root)
	sprite.position = Vector2.ZERO

func _mint_rim(view: Dictionary, key: String, figure: Sprite2D, remaining: float,
		bend := Vector4.ZERO, split := false, limb := Vector4.ZERO, gray := false, roll := Vector4.ZERO, flex := Vector4.ZERO) -> void:
	var rim: Sprite2D = view.get(key)
	if remaining <= 0.0:
		if rim != null: rim.hide()
		return
	if rim == null:
		rim = Sprite2D.new()
		var surface := ShaderMaterial.new()
		surface.shader = MINT_WARD
		rim.material = surface
		figure.add_child(rim)
		view[key] = rim
	var finish := rim.material as ShaderMaterial
	finish.set_shader_parameter("immortal_gray", 1.0 if gray else 0.0)
	if rim.texture != figure.texture:
		rim.texture = figure.texture
		finish.set_shader_parameter("tile", MintPeaMotion.tile(rim.texture))
	rim.flip_h = figure.flip_h
	rim.offset = figure.offset
	rim.centered = figure.centered
	finish.set_shader_parameter("clock_ms", model.now)
	finish.set_shader_parameter("strength", lerpf(0.48, 1.0, smoothstep(0.0, 310.0, remaining)))
	var shaped := bend != Vector4.ZERO or limb != Vector4.ZERO or roll != Vector4.ZERO
	finish.set_shader_parameter("shaped", shaped)
	if shaped:
		if view.get(key + "_limb") != limb:
			finish.set_shader_parameter("stem_limb", limb)
			view[key + "_limb"] = limb
		finish.set_shader_parameter("bend", bend)
		finish.set_shader_parameter("crown_pose", roll)
		finish.set_shader_parameter("crown_flex", flex)
		finish.set_shader_parameter("forked", split)
	rim.show()

func _retire_plant(p: MintPlant, kind: String, side: int) -> void:
	plant_lifecycle.play(kind, p, model.now, side)
	var view: Dictionary = peeks.get(p.get_instance_id(), {})
	if view.is_empty(): return
	PlantFace.hide_all(view)
	view["retire_kind"] = kind
	view["retire_side"] = side
	view["retire_at"] = model.now
	view["retire_cell"] = p.cell
	if view.get("pea_limb", Vector4.ZERO) != Vector4.ZERO:
		view["retire_limb"] = view.pea_limb
	if kind == "eaten" and p.id == "wallnut":
		view["retire_shell"] = true
		var shell: Sprite2D = view.sprite
		var portrait := _plant_look(p)
		shell.texture = _tall_wallnut_wear(portrait, 2) if portrait.begins_with("wallnut_tall") else MintPlantCombatArt.guard_pose(int(portrait == "wallnut_thorn"), 2)
		shell.material = null
		var foot: Vector2 = view.node.position
		plant_strikes.shell_crack(foot + Vector2(-12 * side, -46), foot.y, model.now, 2)
	if kind == "eaten" and p.id == "sunflower" and not model.run.has_passive("sunflower_seed_barrage"):
		var flower: Sprite2D = view.sprite
		flower.material = null
		_set_flower_cel(flower, p.art == "sunflower_twin", 2, plant_extent(p.id, p.art))
		flower.rotation = 0.0
		view["retire_flower"] = true
	if kind == "eaten" and p.id == "peashooter":
		view["retire_pea_split"] = p.art.ends_with("_split")
	for key in ["mint_rim", "mint_shell_rim"]:
		if view.has(key): view[key].hide()
	# A spent shield must not be carried away intact by the shovel.
	if p.shield <= 0.0 and view.overlay != null: view.overlay.hide()
	if p.immortality_used: _revival_finish(view.sprite, view)

func _bite_side(p: MintPlant, eater: MintZombie) -> void:
	if p == null or eater == null: return
	var view: Dictionary = peeks.get(p.get_instance_id(), {})
	if not view.is_empty():
		view.bitten_from = -float(eater.direction())

func _plant_eaten(plant: MintPlant, eater: MintZombie) -> void:
	if model.can_revive(plant):
		plant_lifecycle.play("eaten", plant, model.now, -eater.direction())
	else: _retire_plant(plant, "eaten", -eater.direction())
	var view: Dictionary = peeks.get(eater.get_instance_id(), {})
	if not view.is_empty(): view["final_bite_at"] = model.now

func _update_retired_plants() -> void:
	for index in range(retired_plants.size() - 1, -1, -1):
		var view := retired_plants[index]
		var dug: bool = view.retire_kind == "dug"
		var age := clampf((model.now - float(view.retire_at)) / (300.0 if dug else MintPlantLifecycle.EATEN_BODY_MS), 0.0, 1.0)
		var actor: Node2D = view.node
		var shadow: Sprite2D = view.shadow
		if age >= 1.0 or model.plants.has(view.retire_cell):
			actor.queue_free()
			if shadow != null: shadow.queue_free()
			retired_plants.remove_at(index)
			continue
		var ease := smoothstep(0.0, 1.0, age)
		if view.has("retire_limb"):
			var limb: Vector4 = view.retire_limb
			limb.z *= 1.0 - smoothstep(0.0, 0.42, age)
			view.sprite.material.set_shader_parameter("stem_limb", limb)
		var side := float(view.retire_side)
		var root: Vector2 = view.retire_origin
		if dug:
			actor.position = root + Vector2(side * 29.0 * ease, -42.0 * ease)
			actor.rotation = side * (0.19 * sin(age * PI) + 0.28 * ease)
			actor.scale = Vector2.ONE * lerpf(1.0, 0.68, ease)
			actor.modulate.a = 1.0 - smoothstep(0.34, 0.95, age)
		elif view.get("retire_shell", false):
			var collapse := smoothstep(0.08, 0.91, age)
			actor.rotation = -side * 0.24 * collapse
			actor.scale = Vector2(1.0 + 0.08 * sin(age * PI) - 0.29 * collapse, 1.0 - 0.79 * collapse)
			actor.modulate.a = 1.0 - smoothstep(0.54, 1.0, age)
		elif view.get("retire_flower", false):
			var sink := smoothstep(0.0, 0.82, age)
			actor.rotation = side * sink * 0.18
			actor.scale = Vector2(1.0, 1.0 - sink * 0.25)
			actor.modulate = Color(1.0, 1.0 - sink * 0.16, 1.0 - sink * 0.29, 1.0 - smoothstep(0.43, 1.0, age))
		elif view.has("retire_pea_split"):
			var droop := smoothstep(0.02, 0.80, age)
			var flinch := sin(clampf(age / 0.34, 0.0, 1.0) * PI) * 0.07
			MintPeaMotion.paint(view.sprite, view, Vector4(0.0, 0.0, 0.176 * droop,
				side * (flinch + 0.15 * droop)), view.retire_pea_split, 0.0,
				float(view.get("pea_leaf_grade", 0.0)), view.get("pea_painted_details", Vector3.ZERO), Vector4.ZERO, view.get("pea_element", 0), Vector4.ZERO, model.now)
			actor.modulate = Color(1.0, 1.0 - droop * 0.14, 1.0 - droop * 0.24, 1.0 - smoothstep(0.49, 1.0, age))
		else:
			var fold := smoothstep(0.03, 0.56, age)
			var settle := smoothstep(0.44, 0.76, age)
			actor.position = root + Vector2(side * (16.0 * fold + 3.0 * settle), 8.0 * settle - 6.0 * sin(fold * PI))
			actor.rotation = side * (0.79 * fold - 0.08 * settle)
			actor.scale = Vector2(lerpf(1.0, 0.68, settle), lerpf(1.0, 0.57, fold))
			actor.modulate = Color(1.0, lerpf(1.0, 0.86, settle), lerpf(1.0, 0.61, settle), 1.0 - smoothstep(0.53, 1.0, age))
		if shadow != null: shadow.modulate.a = 1.0 - smoothstep(0.06, 0.74, age)

func _rear_chomper_bite(p: MintPlant, prey: MintZombie) -> void:
	_chomper_swallow_pretty(p, prey, -1.0)

func _chomper_bite(p: MintPlant, prey: MintZombie) -> void:
	chomp_cues[p.get_instance_id()] = {"at": model.now, "pressure": prey == null}
	_chomper_swallow_pretty(p, prey, 1.0)

func _chomper_swallow_pretty(p: MintPlant, prey: MintZombie, facing: float) -> void:
	if prey == null: return
	var view: Dictionary = peeks.get(prey.get_instance_id(), {})
	if view.is_empty(): return
	var base := projection.point(Vector2(p.bounds.get_center().x, p.bounds.end.y + 3.0))
	var victim := prey.bounds(model.lawn)
	# Each victim retains its own live sprite and converges on the same
	# mouth. A bounded 12ms offset and slightly varied arc keep a group
	# visibly separate until the bite closes, without staggering damage.
	var ordinal := 0
	for other: Dictionary in peeks.values():
		if other.get("swallow_owner", -1) == p.get_instance_id() and other.get("swallow_facing", 0.0) == facing and other.get("swallow_at", -INF) == model.now:
			ordinal += 1
	view["swallow_from"] = projection.point(Vector2(victim.get_center().x, victim.end.y))
	view["swallow_to"] = base + Vector2(37 * facing, -48 - float(ordinal % 2) * 2.0)
	view["swallow_owner"] = p.get_instance_id()
	view["swallow_facing"] = facing
	view["swallow_delay"] = minf(48.0, float(ordinal) * 12.0)
	view["swallow_arc"] = 19.0 + float(ordinal) * 3.0
	view["swallow_at"] = model.now
	var sweep: Dictionary = p.rear_chomp_sweep if facing < 0.0 else p.front_chomp_sweep
	if not sweep.is_empty():
		# A hit during the outbound neck action is swallowed into the
		# actual travelling mouth, not teleported to the plant's origin.
		view["long_swallow_plant"] = p
		view["swallow_to"] = projection.point(Vector2(float(sweep.mouth_x),p.bounds.end.y+3.0)) + Vector2(0,-48)
		view["swallow_delay"] = 0.0
		view["swallow_arc"] = 6.0
		view["swallow_duration"] = 62.0

func _rear_chomper_pressure(p: MintPlant, targets: Array[MintZombie]) -> void:
	_chomper_pressure_side(p, targets, -1.0)

func _chomper_pressure(p: MintPlant, targets: Array[MintZombie]) -> void:
	_chomper_pressure_side(p, targets, 1.0)

func _chomper_pressure_side(p: MintPlant, targets: Array[MintZombie], facing: float) -> void:
	var root := projection.point(Vector2(p.bounds.get_center().x, p.bounds.end.y + 3.0))
	var impacts: Array[Vector2] = []
	for target: MintZombie in targets:
		var bounds := target.bounds(model.lawn)
		var ground := projection.point(Vector2(bounds.get_center().x, bounds.end.y))
		impacts.append(ground - Vector2(minf(bounds.size.x * 0.25, 20) * facing, 0))
	var sweep: Dictionary = p.rear_chomp_sweep if facing<0.0 else p.front_chomp_sweep
	if not sweep.is_empty():
		root = projection.point(Vector2(float(sweep.mouth_x)-facing*24.0,p.bounds.end.y+3.0))
	plant_strikes.chew(root, impacts, model.now, facing)

func _chomper_pose(p: MintPlant, sprite: Sprite2D, extent: Vector2) -> void:
	var cue: Dictionary = chomp_cues.get(p.get_instance_id(), {})
	var elapsed := model.now - float(cue.get("at", -INF))
	var step := -1
	var push := 0.0
	var tilt := 0.0
	var pulse := 0.0
	if elapsed < 225.0:
		if cue.pressure:
			# Pass through the existing half jaw in both directions. Pivot at the painted root.
			step = 0 if elapsed < 51.0 else (4 if elapsed < 98.0 or elapsed >= 172.0 else 1)
			var strike := smoothstep(0.0, 83.0, elapsed) * (1.0 - smoothstep(85.0, 225.0, elapsed))
			tilt = 0.17 * strike - 0.055 * sin(clampf((elapsed - 115.0) / 110.0, 0.0, 1.0) * PI)
			pulse = 0.08 * strike - 0.12 * sin(clampf((elapsed - 79.0) / 97.0, 0.0, 1.0) * PI)
		else:
			step = 0 if elapsed < 81.0 else (4 if elapsed < 151.0 else 1)
			var lunge := sin(clampf(elapsed / 225.0, 0.0, 1.0) * PI)
			var draw_back := smoothstep(48.0, 112.0, elapsed) * (1.0 - smoothstep(145.0, 212.0, elapsed))
			push = 11.0 * lunge - 4.5 * draw_back
			tilt = 0.15 * lunge - 0.16 * draw_back
			pulse = -0.08 * sin(clampf((elapsed - 108.0) / 117.0, 0.0, 1.0) * PI)
	elif p.state == "digesting":
		step = MintPlantCombatArt.PLANT_MEAL if p.front_ate_plant else 2
		var cycle := fposmod(model.now + p.cell.x * 91.0, 1110.0)
		pulse = 0.065 * sin(clampf(cycle / 340.0, 0.0, 1.0) * TAU)
		tilt = pulse * 0.78
	elif p.state == "swallowing":
		step = 3
		var progress := clampf(1.0 - (p.ready_at - model.now) / float(model.t.CHOMPER_SWALLOW_DURATION), 0, 1)
		tilt = -0.14 * sin(progress * PI)
		pulse = 0.06 * sin(progress * TAU)
	if step < 0: return
	sprite.texture = MintPlantCombatArt.chomp_pose(step)
	var fit := minf(extent.x / 478.0, (extent.y + 5.0) / 538.0)
	if step == 2 or step == MintPlantCombatArt.PLANT_MEAL: fit *= 532.0 / MintPlantCombatArt.ROOTS[step].y
	if step == 4: fit *= MintPlantCombatArt.CLOSE_ART_SCALE
	sprite.scale = Vector2(1.0 + pulse, 1.0 - pulse) * fit
	if step == 4 and cue.pressure:
		# The half-open cel is taller. Ease its crown to the shut cel's painted height
		# and back towards idle, rather than popping up when the lips part.
		var shut := smoothstep(51.0, 98.0, elapsed) * (1.0 - smoothstep(172.0, 245.0, elapsed))
		var ratio: float = MintPlantCombatArt.ROOTS[1].y / (MintPlantCombatArt.ROOTS[4].y * MintPlantCombatArt.CLOSE_ART_SCALE)
		sprite.scale.y *= lerpf(1.0, ratio, shut)
	sprite.rotation = tilt
	var anchor: Vector2 = MintPlantCombatArt.ROOTS[step]
	sprite.position = ((sprite.texture.get_size() * 0.5 - anchor) * sprite.scale).rotated(tilt) + Vector2(push, 0)

func _update_swallowed() -> void:
	for index in range(swallowed.size() - 1, -1, -1):
		var view := swallowed[index]
		var phase := clampf((model.now - float(view.swallow_at) - float(view.get("swallow_delay",0.0))) / float(view.get("swallow_duration",177.0)), 0.0, 1.0)
		var actor: Node2D = view.node
		if phase >= 1.0:
			actor.queue_free()
			if view.shadow != null: view.shadow.queue_free()
			swallowed.remove_at(index)
			continue
		var flight := smoothstep(0.01, 0.96, phase)
		var origin: Vector2 = view.swallow_from
		if view.has("long_swallow_plant"):
			var plant: MintPlant = view.long_swallow_plant
			if model.plants.get(plant.cell) == plant:
				var sweep: Dictionary = plant.rear_chomp_sweep if float(view.swallow_facing)<0.0 else plant.front_chomp_sweep
				if not sweep.is_empty():
					view.swallow_to = projection.point(Vector2(float(sweep.mouth_x),plant.bounds.end.y+3.0)) + Vector2(0,-48)
		actor.position = origin.lerp(view.swallow_to, flight) - Vector2(0, sin(phase * PI) * float(view.get("swallow_arc",19.0)))
		actor.scale = view.swallow_scale * lerpf(1.0, 0.12, flight)
		actor.rotation = -0.27 * float(view.get("swallow_facing",1.0)) * sin(phase * PI)
		actor.modulate.a = 1.0 - smoothstep(0.59, 1.0, phase)
		if view.shadow != null: view.shadow.modulate.a = 1.0 - smoothstep(0.03, 0.48, phase)

func _squash_pose(p: MintPlant, base: Vector2, extent: Vector2, view: Dictionary) -> float:
	var age := model.now - float(view.get("squash_landed_at", -INF))
	var sprite: Sprite2D = view.sprite
	var rig: SquashRig = view.get("squash_rig")
	if p.state_at < 0.0 and age >= SquashRig.RECOVERY_MS:
		if rig: rig.hide()
		sprite.self_modulate.a = 1.0
		sprite.z_index = 0
		return 0.0
	if not rig:
		rig = SquashRig.new()
		sprite.add_child(rig)
		view.squash_rig = rig
	rig.show()
	sprite.self_modulate.a = 0.0
	sprite.z_index = 18
	var home := projection.point(base)
	var jump := 0.0
	var weight := 1.0
	if p.state_at >= 0.0:
		var t := clampf((model.now-p.state_at)/float(model.t.SQUASH_ATTACK_DELAY),0,1)
		var targets := MintPlantActions.squash_candidates(p,model)
		var x := rig.tracking(model.now,targets[0].center_x() if targets else p.attack_x)
		var phase := rig.takeoff(t,clampf((x-base.x)/40.0,-1.0,1.0))
		view.node.position = projection.point(Vector2(lerpf(base.x,x,smoothstep(0.0,1.0,phase)),base.y))
		var height := clampf(home.y-85.0-extent.y*1.08,0,54)
		jump = 4.0*phase*(1.0-phase)*height
		weight = smoothstep(0,0.2,t)
	else:
		var phase := rig.land(age,view.squash_side,true)
		var contact := lerpf(view.squash_from,view.squash_landed_x,SquashRig.contact(view.squash_landed_x-view.squash_from,age))
		view.node.position = projection.point(Vector2(lerpf(contact,base.x,smoothstep(0,1,phase)),base.y))
		jump = 4.0*phase*(1.0-phase)*clampf(home.y-85.0-extent.y*1.08,0,32)
		weight = 1.0-smoothstep(360,SquashRig.RECOVERY_MS,age)
	var size := sprite.texture.get_size()
	sprite.scale = sprite.scale.lerp(Vector2.ONE*minf(extent.x/size.x,extent.y/size.y),weight)
	sprite.rotation *= 1.0-weight
	sprite.position = Vector2(0,-0.5*size.y*sprite.scale.y).rotated(sprite.rotation)-Vector2(0,jump)
	return jump

func _mine_rise(view: Dictionary, sprite: Sprite2D, remaining: float, glow: float) -> void:
	var stretch := 0.0
	if remaining > 0.0:
		if not view.has("button"):
			var button := ShaderMaterial.new()
			button.shader = MINE_BUTTON
			view["button"] = button
		var blink := sin(PI * smoothstep(265.0, 600.0, remaining))
		var spring := 1.0 - smoothstep(0.0, 220.0, remaining)
		view.button.set_shader_parameter("charge", 0.81 * blink + spring)
		view.button.set_shader_parameter("flash", glow)
		sprite.material = view.button
		stretch = 0.10 * blink - 0.08 * sin(PI * spring) + 0.31 * spring
	else:
		_flash(sprite, glow)
		# Match the last buried silhouette before the button springs up.
		stretch = -0.087 * (1.0-smoothstep(0.0,83.0,-remaining))
		stretch += 0.12 * sin(PI * smoothstep(0.0, 175.0, -remaining)) - 0.04 * sin(PI * smoothstep(175.0, 315.0, -remaining))
		sprite.scale.x *= 1.0-0.085*(1.0-smoothstep(0.0,119.0,-remaining))
	sprite.scale *= Vector2(1.0 - stretch * 0.22, 1.0 + stretch)
	sprite.position = Vector2(0.0, -sprite.texture.get_height() * sprite.scale.y * 0.5)
	sprite.rotation = 0.0

func _plant_impact(kind: String, p: MintPlant, ground: Vector2, areas: Array[Rect2], duration: float) -> void:
	var spent := {}
	if kind == "squash":
		var view: Dictionary = peeks.get(p.get_instance_id(),{})
		var rig: SquashRig = view.get("squash_rig")
		var side := rig.facing if rig else clampf((ground.x-p.bounds.get_center().x)/40.0,-1.0,1.0)
		var from := rig.target_x if rig and not is_nan(rig.target_x) else ground.x
		if model.run.has_passive("homing_squash"):
			if view.is_empty(): view = _anchor_for(p,true)
			view.squash_landed_at = model.now
			view.squash_side = side
			view.squash_landed_x = ground.x
			view.squash_from = from
		else:
			spent = {"side":side,"from":projection.point(Vector2(from,ground.y)), "height":plant_extent(p.id,p.art).y}
		if model.run.has_passive("local_quake"): _play_local_quake_fx(ground, duration)
	plant_strikes.play(kind, ground, areas, model.now, duration, p.state == "second_blast", ground.x < p.bounds.get_center().x, spent)

func _sun_position(drop: MintSun, view: Dictionary) -> Vector2:
	if not view.has("sun_start") or drop.state != "collecting":
		view.sun_start = drop.position
	var start: Vector2 = view.sun_start
	if drop.state != "collecting": return projection.point(start)
	var target := Vector2(model.t.SUN_COUNTER_POSITION[0], model.t.SUN_COUNTER_POSITION[1])
	var travel := 1.0 - clampf(drop.position.distance_to(target) / maxf(1.0, start.distance_to(target)), 0.0, 1.0)
	var from := projection.point(start)
	var dock := MintBattleHud.SUN_CENTER + Vector2(projection.shift_x, 0.0)
	var lift := minf(64.0, maxf(0.0, from.y - 100.0) * 0.20)
	var sweep := clampf((dock.x - from.x) * 0.2, -85.0, 85.0)
	view.sprite.scale *= lerpf(1.0, 0.32, smoothstep(0.10, 0.94, travel))
	view.sprite.modulate.a = 1.0 - smoothstep(0.74, 0.98, travel)
	return from.bezier_interpolate(from + Vector2(sweep, -lift), dock + Vector2(-24, 81), dock, travel)

func _shadow_at(shadow: Sprite2D, feet: Vector2, extent: Vector2, lift: float) -> void:
	shadow.position = feet + Vector2(4, 2)
	var height_factor := clampf(lift / 110, 0, 1)
	var radius := extent * lerpf(1.0, 0.66, height_factor)
	shadow.scale = radius / SHADOW.get_size()
	shadow.modulate.a = lerpf(1.0, 0.29, height_factor)

# Slide the gauge (including its frame) into the nearest clear space.
# Clamp the correction so the bar stays associated with its own actor.
func _clear_faces(view: Dictionary, heads: Array) -> void:
	var bar: ProgressBar = view.meter
	var frame: Sprite2D = view.get("boss_hp_frame")
	var slot := Rect2(view.node.position + bar.position, bar.size)
	if frame != null: slot = Rect2(view.node.position + frame.position, frame.texture.get_size()*frame.scale)
	var left := 0.0
	var right := 0.0
	for face: Rect2 in heads:
		if slot.intersects(face):
			left = minf(left,face.position.x-slot.end.x-1)
			right = maxf(right,face.end.x-slot.position.x+1)
	if right == 0.0:
		view.erase("meter_side")
		return
	var edge := MintLawnProjection.SCREEN_RECT
	# Keep the same side as the actors pass the centre of one another.
	var side := float(view.get("meter_side",1.0 if right <= absf(left) else -1.0))
	if absf(left) + 18.0 < right: side = -1.0
	if right + 18.0 < absf(left): side = 1.0
	var dx := right if side > 0.0 else left
	if slot.end.x+dx > edge.end.x: dx = left
	if slot.position.x+dx < edge.position.x: dx = right
	if slot.end.x+dx > edge.end.x: return
	view.meter_home = bar.position.x
	view.meter_side = signf(dx)
	dx = clampf(dx,-slot.size.x*0.72,slot.size.x*0.72)
	bar.position.x += dx
	if frame != null: frame.position.x += dx


# Preserve the boss's foot, actor depth and true HP values. Only nudge an existing
# visible bar when its painted area would merge with the giant's. Keep the first
# two overlaps legible without letting a whole horde climb into another lane.
func _separate_foot_meters() -> void:
	crowd_last_frame = false
	for z in model.zombies:
		if z.boss or z.id == "backup_dancer": continue
		var view: Dictionary = peeks[z.get_instance_id()]
		var bar: ProgressBar = view.meter
		var raised := bar.z_index == CROWD_BAR_Z
		var tier := 0
		var gap := bar.size.y + 2.0
		if bar.visible and view.node.visible and view.node.z_index == 0:
			var base: Vector2 = view.node.to_global(Vector2(bar.position.x, 2.0))
			var slot := Rect2(base, bar.size)
			# A little hysteresis prevents a hit lean from toggling the readout.
			var margin := 5.0 if raised else 1.0
			for occupied in crowd_bars:
				if slot.grow_individual(margin, 0, margin, 0).intersects(occupied):
					tier += 1
					slot.position.y -= gap
					if tier == 2: break
			if tier > 0:
				crowd_bars.append(slot)
				crowd_last_frame = true
		if tier > 0 or raised:
			bar.position.y = 2.0 - gap * tier
			bar.z_index = CROWD_BAR_Z if tier > 0 else LawnMeter.NORMAL_Z

func _zombie(z: MintZombie) -> void:
	if z.worker and z.life<=0.0:
		# Physics retires this body on its next step. Keep the last real
		# outfit in the render gap instead of exposing a bare head for one frame.
		var key := z.get_instance_id()
		if peeks.has(key): current[key] = true
		return
	var bounds := z.bounds(model.lawn)
	var foot := projection.point(Vector2(bounds.get_center().x, bounds.end.y))
	# Collision uses floor(x). Even a slow plantigrade step needs fractional travel.
	foot.x += (z.x - bounds.position.x) * projection.stretch.x
	var underground := z.mining in ["burrowing", "emerging"]
	var rail := EFFECTS + "miner_mound" if underground else ZOMBIES + z.portrait()
	var extent := Vector2(82, 35) if underground else MintZombieVisuals.zone(z)
	if z.id == "wild_dog":
		extent = Vector2(98, 51)
		foot.x += 4.0
		foot.y += 1.3 * projection.stretch.y
	if not underground: extent.y = _worker_span(z, foot) if z.worker else BodySize.lawn_span(z, extent.y)
	var street_walker := not z.worker and MintWalkerVisual.Profiles.BODIES.has(z.id)
	# These full cels have hands painted into their silhouettes. Their
	# feet must sort a hair in front of a same-lane plant, not behind it.
	# Keep row depth; a high global z-index would cover the next lane.
	if z.id in ["newspaper", "football", "imp", "pole_vault", "exploder", "backup_dancer"]:
		foot.y += 2.0 * projection.stretch.y
	match z.id:
		"newspaper": foot.x += 31.0
		"dancer": foot.x += 16.0
		"backup_dancer": foot.x += 13.0
		"pole_vault": foot.x += 5.0
		"exploder": foot.x += 13.0
	if street_walker:
		# Align the hunched torso with the hitbox. The shoe midpoint trails the chest.
		# Collision uses floor(x); the distance-driven walk and reach need subpixel travel.
		foot.x += 16.0
		extent.y = minf(extent.y, BodySize.STREET)
	if z.id == "football":
		# Preserve the planted feet while leaving room for the crown's high point.
		extent.y = minf(extent.y, maxf(96.0, foot.y - 82.0))
	var dancer := z.id in ["dancer", "backup_dancer"] and not underground
	if z.id == "dancer": extent.y = 133.0
	# A live rig paints every visible part. Keep its empty Sprite2D for the
	# underground/defeat cels, not a second copy of the old full-body portrait.
	var rigged := not underground and MintZombieVisuals.rigged(z)
	var view := _anchor_for(z, true) if rigged else _view_for(z, rail, extent, true)
	view.enemy = true
	view["visual_height"] = extent.y
	var node: Node2D = view.node
	var sprite: Sprite2D = view.sprite
	if view.has("meter_home"):
		view.meter.position.x = view.meter_home
		view.erase("meter_home")
	node.position = foot
	var zid := z.get_instance_id()
	if rise_cues.has(zid):
		var rise_t := (model.now - float(rise_cues[zid])) / 680.0
		if rise_t >= 1.0:
			rise_cues.erase(zid)
			node.modulate.a = 1.0
		else:
			var eased := 1.0 - pow(1.0 - maxf(0.0, rise_t), 2.5)
			node.position.y += (1.0 - eased) * 52.0
			node.position.x += sin(rise_t * PI * 6.0) * (1.0 - eased) * 3.0
			node.modulate.a = clampf(rise_t * 2.2, 0.25, 1.0)
	# Resolve the current body angle before sampling world-space gear sockets.
	var posed_hit := street_walker or (rigged and z.worker) or z.id in ["football", "writer", "dancer", "miner", "wild_dog"]
	if not posed_hit: _hit_reaction(view, node, z.hit_until)
	node.z_index = 110 if z.boss and z.id != "backup_dancer" else 0
	node.visible = z.mining != "returning"
	var freeze := model.now < z.freeze_until and not _writer_invincible(z)
	var dt := maxf(0.0, model.now - float(view.get("motion_time", model.now)))
	var lane := z.ground_lane()
	var dy := 90.0 * (lane - float(view.get("motion_lane",lane))) if z.migration_to_row >= 0 else 0.0
	var travel := 0.0 if freeze or is_nan(view.last_x) else Vector2(z.x - float(view.last_x),dy).length()
	# A checkpoint relocation or a lane teleport is not a sprint.
	if travel > maxf(32.0, z.speed*dt*0.002): travel = 0.0
	view.last_x = z.x
	view.motion_time = model.now
	view.motion_lane = lane
	view.distance += travel
	var skin: StrideSkin = view.get("stride_skin")
	var held := freeze and skin != null and skin.visible
	# Restore only the source tint while selecting a cel. Keeping the skin
	# visible avoids invalidating the full skeleton twice per render tick.
	if skin != null and skin.visible: skin.body.self_modulate = skin.ink
	view.walk_pitch = 0.0
	var bite_age := model.now - float(view.get("final_bite_at", -INF))
	var finishing_bite := bite_age < 145.0 and not freeze
	var bite_now := not freeze and z.visual_bite_at == model.now
	var life_bite := BiteClock.happened(z, model.now) and not freeze and (z.attacking or finishing_bite or bite_now)
	var lean := float(z.direction()) * 6.0 * (1.0 - smoothstep(0.0, 145.0, bite_age)) if finishing_bite else 0.0
	var phase := model.now * 0.006 + z.row * 1.3
	var stroke := fposmod(model.now / 1050.0 + z.row * 0.21, 1.0)
	var height := 0.0
	var falling := 0.0
	if z.airdrop_until >= 0.0:
		var duration: float = model.t.WINGED_AIRDROP_FALL_TIME
		falling = clampf((z.airdrop_until - model.now) / duration, 0.0, 1.0)
		var headroom := foot.y - 82.0
		height = minf(duration * 0.24, maxf(25.0, headroom * 0.35)) * falling
	var wing := Vector2.ZERO
	if z.id == "winged":
		if view.has("wing_stroke"):
			stroke = view.wing_stroke
			if not freeze:
				# Wings still need lift when blocked. Only propulsion follows travel.
				stroke = fposmod(stroke + 0.70*dt/1050.0 + 0.30*travel/23.1, 1.0)
		view.wing_stroke = stroke
		wing = BodySize.wing_flight(foot.y, stroke)
		height += wing.y
		view["wing_lift"] = height
	var vault_progress := -1.0
	if z.id == "pole_vault" and z.action_at >= 0.0:
		if z.jump_barred:
			var vault_clock: float = z.jump_pause_at if z.jump_pause_at >= 0.0 else model.now
			vault_progress = clampf((vault_clock - z.action_at) / float(model.t.POLE_VAULT_JUMP_TIME), 0.0, 1.0)
		else:
			vault_progress = clampf(inverse_lerp(z.jump_origin, z.jump_target, z.x), 0.0, 1.0)
		var lift := sin(vault_progress * PI) * 70.0 * smoothstep(0.08, 0.32, vault_progress)
		if z.row == 0:
			# Keep the athlete's scale steady near the seed tray; compress the arc instead.
			var air := MintVaulterArt.vault(vault_progress)
			var height_at_scale := Vector2(air.origin).y * extent.y / float(air.span)
			lift = minf(lift, maxf(0.0, foot.y - 81.0 - height_at_scale - height))
		height += lift
		node.z_index = 2
	var shadow_span := Vector2(88, 25) if z.boss else (Vector2(72, 20) if z.id == "football" else Vector2(56, 17))
	match z.id:
		"writer": shadow_span = Vector2(59, 19)
		"imp": shadow_span = Vector2(43, 14)
		"wild_dog": shadow_span = Vector2(70, 16)
	if view.has("throw_at"):
		var t := (model.now - float(view.throw_at)) / 390.0
		# The original landing cell is live immediately. Contact takes priority over flight.
		if t >= 1.0 or freeze or z.attacking or model.now < z.hit_until:
			view.erase("throw_at")
		else:
			var room := maxf(0.0, foot.y - 84.0)
			var arc := 4.0 * t * (1.0 - t)
			node.position.x = lerpf(view.throw_x, foot.x, t)
			node.z_index = 111
			var clearance := maxf(0.0, room - extent.y * 0.85)
			height = minf(clearance * 0.58, 79.0) * (1.0 - t) + minf(105.0, clearance * 0.64) * arc
			shadow_span = Vector2(36, 11) if z.id == "imp" else Vector2(43, 13)
	# A ready runner plants its feet for the final reach. Keep the model's hitbox moving.
	var field := (z.id in ["football","imp"] or (z.id == "pole_vault" and z.upgraded)) and z.targetable()
	var fracture_mark := Vector2.INF
	# Freezing clears the model's attack flag. Only keep a grip already on screen;
	# never make a walking actor begin a bite or switch cels while frozen.
	var held_grip: bool = field and freeze and (view.has("vaulter_hold") or view.get("source_pose", {}).get("eat", false))
	# Keep the predicted stance while ice stops the hitbox short of the plant.
	# Cache lawn units, not a screen coordinate or a reference to a removable target.
	var reach_gap := float(view.get("reach_gap", 0.0)) if held_grip else 0.0
	var lead := INF
	if field and not freeze and not z.attacking and not finishing_bite and not view.has("throw_at") and z.targetable() and z.released_until <= model.now:
		var pace := z.speed * (1.0 - z.slow if model.now < z.slow_until else 1.0)
		if pace > 0.0 and model.now - z.last_bite > z.bite_interval - 360.0:
			for plant in model.plants_in_row(z.row):
				if not plant.blocks: continue
				var gap := bounds.position.x - plant.bounds.end.x + 1.0
				if gap < 0.0 or gap > minf(18.0, pace * 0.36): continue
				var wait := maxf(z.last_bite + z.bite_interval - model.now, 1000.0 * gap / pace)
				if wait < lead:
					lead = wait
					reach_gap = gap
	if reach_gap > 0.0 and z.id != "football":
		node.position.x = foot.x - reach_gap * projection.stretch.x
		view["reach_gap"] = reach_gap
	elif field and view.has("reach_gap"):
		view.erase("reach_gap")
	var contact_pose := finishing_bite or is_finite(lead) or held_grip or bite_now
	_shadow_at(view.shadow, node.position, shadow_span, height)
	view.shadow.visible = node.visible and not underground
	var glow := 0.30 if model.now < z.hit_until else 0.0
	if rigged:
		if view.rig == null:
			view.path = ""
			sprite.texture = null
			view.rig = MintWalkerVisual.new()
			node.add_child(view.rig)
			if view.has("worker_mouth"): view.rig.last_x = z.x
		var walker: MintWalkerVisual = view.rig
		if z.worker and walker.get_parent()!=node:
			walker.reparent(node,false)
			view.worker_gate.hide()
		walker.show()
		walker.position = Vector2(0.0 if street_walker or z.worker else lean, -height)
		if z.worker and view.has("worker_mouth"): _worker_exit(view, walker, foot)
		# Use only an on-screen blocker to anticipate an immediately due bite after a long walk.
		# This is visual lead time; movement and the first hit remain simulation events.
		var lower_tool := 0.0
		var pending := _approach_to_bite(z, bounds, 720.0) if z.id == "newspaper" and not finishing_bite else INF
		var food := z.blocked if z.attacking else null
		if z.worker and (z.attacking or finishing_bite or freeze):
			lower_tool = walker.tool_blend if freeze else 1.0
		elif (street_walker or z.worker) and not (freeze or z.attacking or finishing_bite) and z.targetable() and z.released_until <= model.now:
			var cooldown := z.last_bite + z.bite_interval - model.now
			var pace := z.speed * (1.0 - z.slow if model.now < z.slow_until else 1.0)
			if z.worker or cooldown < MintWalkerVisual.StreetRig.Meal.LEAD_MS:
				for plant in model.plants_in_row(z.row):
					if not plant.blocks: continue
					var gap := plant.bounds.position.x - z.x - bounds.size.x if z.worker else z.x - plant.bounds.end.x
					# _walk stops one pixel inside; touching is evaluated on the next tick.
					if gap < -1.0: continue
					gap = maxf(0.0, gap)
					# Start stowing before the near hand would pass across a tall plant.
					if z.worker: lower_tool = maxf(lower_tool, 1.0 - smoothstep(0.0, 44.0, gap))
					var eta := maxf(cooldown, 1000.0 * gap / pace) if pace > 0.0 else INF
					if eta < minf(pending, MintWalkerVisual.StreetRig.Meal.LEAD_MS):
						pending = eta
						food = plant
		if z.worker:
			# Release the brace gradually on the final bite or an interrupted pickup.
			if walker.street != null and not freeze:
				lower_tool = maxf(lower_tool, walker.tool_blend - (model.now - walker.street.last_time) / 350.0)
			if not MintWalkerVisual.Profiles.BODIES.has(z.id):
				walker.position.x -= (18.0 if z.row == 0 else 25.0) * lower_tool
		var previous_helmet := walker.active_gear
		walker.set_outfit(z)
		var pulse := smoothstep(0.0, float(model.t.HIT_FLASH_DURATION), z.hit_until - model.now)
		if street_walker: glow *= 0.64 * pulse
		if street_walker or z.worker:
			# Flash on impact, then let the spine absorb it over two frames.
			var recoil_age := model.now + float(model.t.HIT_FLASH_DURATION) - z.hit_until
			pulse *= smoothstep(0.0, HIT_PEAK_MS, recoil_age + 8.0)
		var target := Vector2(-44, -55)
		if (street_walker or z.worker) and food != null:
			var plant_view: Dictionary = peeks[food.get_instance_id()]
			var plant_sprite: Sprite2D = plant_view.sprite
			var surface: Rect2 = (plant_view.node.transform * plant_sprite.transform) * plant_sprite.get_rect()
			var grab := Vector2(0.78, 0.73) if surface.size.y < 51.0 else Vector2(0.94, 0.54)
			if z.worker: grab.x = 1.0 - grab.x
			target = surface.position + surface.size * grab - foot - walker.position
			if z.worker: target.x *= -1.0
		walker.prepare_contact(target, pending, lower_tool)
		walker.animate(z, model.now, extent.y, freeze, _flash_surface(glow),
			finishing_bite or (bite_now and z.id != "normal"), pulse, projection.stretch.x, falling)
		if bite_now and walker.paper_bite_at == model.now: view["bite_pose_at"] = model.now
		if walker.street != null and walker.street.ordinary != null:
			var whole := walker.street.family
			if bite_now and whole != null and whole.bite_cue_at == model.now: view["bite_pose_at"] = model.now
			if bite_now and whole == null and walker.street.ordinary is MintWalkerVisual.StreetRig.OrdinaryBite:
				if (walker.street.ordinary as MintWalkerVisual.StreetRig.OrdinaryBite).bite_cue_at == model.now:
					view["bite_pose_at"] = model.now
			# The soft ambient shadow is still on the tile; the visible soles
			# now have their own small, darker contact points.
			if walker.street.ordinary.ground_marks[0].visible: view.shadow.modulate.a *= 0.47
		if z.id == "newspaper" and walker.figure.visible:
			_finish_figure(walker.figure, glow)
		if z.id == "newspaper" and z.action_at < 0.0 and not z.attacking and not finishing_bite and not walker.paper_feeding:
			view.walk_pitch = MintWalkerVisual.PAPER_RAGE_STEP if z.upgraded else MintWalkerVisual.PAPER_STEP
		sprite.hide()
		if walker.gear_changed != null:
			var release := to_local(walker.gear_dropped_at)
			if z.id == "newspaper":
				_release_paper(release, foot.y, float(z.direction()))
			elif not previous_helmet.is_empty():
				_drop_helmet(walker.gear_changed, previous_helmet, not walker.active_gear.is_empty(),
					release, foot, float(z.direction()), z.life <= 0.0, walker.gear_dropped_span)
			walker.gear_changed = null
	elif dancer:
		var cue_in := _approach_to_bite(z, bounds, 690.0) if not finishing_bite else INF
		_dancer(view, z, extent.y, height, freeze, glow, cue_in, life_bite)
	elif z.id == "winged":
		var beat := MintWingedArt.battle_beat(stroke)
		var brake := float(view.get("wing_brake", 0.0))
		var last_motion := float(view.get("wing_last", model.now))
		view["wing_last"] = model.now
		if not freeze:
			var barred := (z.blocked != null and z.blocked.blocks_flight()) or finishing_bite or bite_now
			brake = move_toward(brake, float(barred), (model.now - last_motion) / (220.0 if barred else 290.0))
			view["wing_brake"] = brake
		var pose: Dictionary
		if freeze and view.has("wing_pose"):
			pose = view.wing_pose
		else:
			pose = WingedGlide.pose(beat, brake, BiteClock.phase(z, model.now), BiteClock.first(z), life_bite)
			view["wing_pose"] = pose
			if bite_now: view["bite_pose_at"] = model.now
		if brake <= 0.0 and not life_bite: view.walk_pitch = 0.5
		sprite.texture = pose.texture
		var zoom := wing.x * 372.0 / float(pose.span)
		view.visual_height = zoom * float(pose.span)
		sprite.scale = Vector2.ONE * zoom
		sprite.rotation = sin(stroke * TAU) * 0.026
		# Pivot the enlarged cel around the loaded foot attached to this flight beat.
		var center := (sprite.texture.get_size() * 0.5 - Vector2(pose.origin)) * zoom
		sprite.position = center.rotated(sprite.rotation) + Vector2(-5.0 * brake, -height + 5.0 * brake)
		sprite.modulate = Color.WHITE
		if beat == 4: sprite.modulate *= Color(0.86, 0.86, 0.84)
		_finish_figure(sprite, glow)
	elif z.id == "wild_dog":
		_wild_dog(view, z, bounds, height, freeze, glow, finishing_bite, bite_now)
	elif z.id == "pole_vault":
		_vaulter(view, z, extent.y, height, vault_progress, freeze, glow, contact_pose, lead)
	elif z.id in ["football","imp"]:
		fracture_mark = _reel_actor(view, z, extent.y, height, freeze, glow, contact_pose, lead)
	elif z.id == "miner":
		var cue_in := _approach_to_bite(z, bounds, 490.0) if not finishing_bite else INF
		_miner(view, z, freeze, glow, cue_in, life_bite)
	elif z.worker and underground:
		_worker_rise(view, z, foot)
	elif z.id == "writer":
		_writer(view, z, extent, freeze, glow)
	elif z.id == "gargantuar":
		_giant(view, z, freeze, glow)
	else:
		if view.rig != null: view.rig.hide()
		sprite.show()
		var frames := MintZombieVisuals.frames(z.portrait()) if not underground else []
		var runner_pose := {}
		if z.id == "exploder":
			view.walk_pitch = 15.0
			var gait := MintZombieVisuals.EXPLODER_STEPS
			var step: int = gait[posmod(floori(float(view.distance) / float(view.walk_pitch)), gait.size())]
			runner_pose = MintZombieVisuals.exploder_walk()[step]
			sprite.texture = runner_pose.texture
		elif not frames.is_empty():
			var frame := posmod(floori(float(view.distance) / 20.0), frames.size())
			if z.attacking and not freeze:
				frame = posmod(floori(model.now / 210), frames.size())
			sprite.texture = frames[frame]
		else:
			sprite.texture = _trimmed(rail)
		sprite.scale = Vector2.ONE * minf(extent.x / sprite.texture.get_width(), extent.y / sprite.texture.get_height())
		sprite.flip_h = z.direction() > 0
		sprite.position = Vector2(-4.0 if z.attacking else 0.0, -sprite.texture.get_height() * sprite.scale.y * 0.5 - height)
		if not runner_pose.is_empty():
			var zoom := extent.y / float(runner_pose.span)
			var planted_side := -1.0 if sprite.flip_h else 1.0
			var offset := (sprite.texture.get_size() * 0.5 - Vector2(runner_pose.origin)) * zoom
			sprite.scale = Vector2.ONE * zoom
			sprite.position = Vector2(offset.x * planted_side, offset.y - height)
		sprite.rotation = (-0.08 * sin(phase) if z.attacking and not freeze else 0.0) if not underground else 0.0
		if not runner_pose.is_empty():
			sprite.rotation = 0.0
		sprite.modulate = Color.WHITE
		_finish_figure(sprite, glow)
	if fracture_mark.is_finite():
		# Resolve after fit/pose: a butter hit can freeze and crack the same helmet.
		var release := sprite.to_global(fracture_mark)
		view["helmet_chip"] = _release_football_chip(to_local(release), node.position.y)
	if view.has("shaft") and vault_progress < 0.0: view.shaft.hide()
	if finishing_bite and sprite.visible and z.id not in ["imp", "pole_vault", "football", "winged", "wild_dog"]:
		sprite.position.x += lean
		sprite.rotation += lean * 0.008
	if falling > 0.0 or view.has("canopy"): _drop_canopy(view, z, falling, 1.0)
	if z.boss and z.id != "backup_dancer":
		_sync_boss_foot_meter(view, z, not underground and z.airdrop_until < 0.0)
	else:
		view.meter.visible = z.life < z.max_life and not underground and z.airdrop_until < 0.0
		view.meter.value = clampf(z.life / z.max_life, 0.0, 1.0)
		view.meter.set_kind(LawnMeter.Kind.ALLY if z.hypnotized else LawnMeter.Kind.ENEMY)
	_zombie_status(view, z, height, node.visible and z.airdrop_until < 0.0 and not underground)
	if (held or view.walk_pitch > 0.0) and z.airdrop_until < 0.0 and not underground:
		var body: Sprite2D = view.rig.figure if z.id == "newspaper" else sprite
		var costume := z.portrait() if z.id in ["pole_vault","newspaper","dancer"] else z.id
		if skin != null and skin.key != costume and not held:
			skin.hide()
			skin.queue_free()
			skin = null
		if skin == null:
			skin = StrideSkin.new()
			skin.bind(body, costume, view.visual_height)
			view.stride_skin = skin
		var anchor := Vector2(0,-height)
		match z.id:
			"gargantuar": anchor.x = view.giant_center
			"miner": anchor.x = view.get("miner_inset",0.0)
			"imp": anchor.x = float(view.source_pose.offset) * -z.direction()
			"backup_dancer": anchor.x = -16.0 if view.upper_dancer else 0.0
			"newspaper": anchor.x = 2.0 * z.direction()
		skin.advance(node, z.direction(), anchor, travel*projection.stretch.x, dt, freeze, stroke)
		if z.id == "gargantuar":
			_swing_giant(view,z,skin,freeze)
	elif skin != null and skin.visible:
		skin.hide()

func _sync_boss_foot_meter(view: Dictionary, z: MintZombie, shown: bool) -> void:
	var ratio := clampf(z.life / maxf(1.0, z.max_life), 0.0, 1.0)
	var meter: ProgressBar = view.meter
	var frame: Sprite2D = view.get("boss_hp_frame")
	if frame == null:
		meter.set_kind(LawnMeter.Kind.BOSS)
		frame = Sprite2D.new()
		frame.texture = BOSS_HP_FRAME
		frame.centered = false
		frame.z_index = 0
		view.node.add_child(frame)
		view.node.move_child(meter, frame.get_index())
		meter.z_index = 0
		view["boss_hp_frame"] = frame
	var span := 108.0 if z.id == "gargantuar" else 90.0
	var s := span / 260.0
	var h := 64.0 * s
	var lift := -22.0 if z.id == "winged" else 0.0
	# Anchor the bar center directly underneath the Boss's own foot/body center
	# (ignoring hammer, pole, or wing span). Compensate slightly right for the wider
	# left skull medallion so the full silhouette sits visually dead-center.
	var foot_cx: float = (view.shadow.position.x - view.node.position.x) if view.shadow != null else 0.0
	var boss_nudge := 12.0 if z.id == "gargantuar" else (4.0 if z.id == "winged" else 5.0)
	var origin := Vector2(foot_cx + boss_nudge - 137.0 * s, -h * 0.14 + lift)
	frame.position = origin
	frame.scale = Vector2.ONE * s
	frame.visible = shown
	meter.position = origin + Vector2(44.0 * s, 25.5 * s)
	meter.size = Vector2(186.0 * s, 13.0 * s)
	meter.value = ratio
	meter.visible = shown

func _wild_dog(view: Dictionary, z: MintZombie, bounds: Rect2, lift: float, frozen: bool, glow: float, finishing: bool, biting_now: bool) -> void:
	var sprite: Sprite2D = view.sprite
	var cel := int(view.get("dog_cel", 16))
	if not frozen:
		var lead := _approach_to_bite(z, bounds, WildDog.WINDUP_MS)
		if z.attacking and model.now >= z.released_until:
			lead = BiteClock.remaining(z, model.now)
		var age := BiteClock.since(z, model.now) if z.attacking or finishing or biting_now else INF
		cel = WildDog.CONTACT_INDEX if biting_now else WildDog.index(float(view.distance), lead, age, z.attacking)
		view["dog_cel"] = cel
		if biting_now: view["bite_pose_at"] = model.now
	sprite.show()
	if cel < 16: view.walk_pitch = WildDog.STRIDE_DISTANCE * 0.5
	sprite.texture = WildDog.cel(cel)
	sprite.flip_h = z.direction() > 0
	sprite.scale = Vector2.ONE * WildDog.ZOOM
	var dog_off := (sprite.texture.get_size() * 0.5 - WildDog.ORIGIN) * WildDog.ZOOM
	if sprite.flip_h: dog_off.x = -dog_off.x
	sprite.position = dog_off - Vector2(0, lift)
	sprite.rotation = 0.0
	sprite.modulate = Color("#b2cdef") if frozen else Color.WHITE
	_finish_figure(sprite, glow)

# Called for live bodies only. A captured pose (ash, swallow, fall) then owns
# its transform outright. Pause and campaign overlays stop the same board clock.
func _hit_reaction(view: Dictionary, actor: Node2D, until: float) -> void:
	if until > view.hit_mark and model.now < until:
		view.hit_mark = until
		view["hit_from"] = actor.rotation
	elif not view.has("hit_from"):
		return
	# The battle advances its clock before processing this tick's contacts.
	var age := model.now - float(view.hit_mark) + float(model.t.HIT_FLASH_DURATION) + 1000.0 / Engine.physics_ticks_per_second
	if age < HIT_PEAK_MS:
		actor.rotation = lerpf(view.hit_from, HIT_TILT, clampf(age / HIT_PEAK_MS, 0.0, 1.0))
	elif age < HIT_PEAK_MS + HIT_RETURN_MS:
		actor.rotation = HIT_TILT * (1.0 - (age - HIT_PEAK_MS) / HIT_RETURN_MS)
	else:
		actor.rotation = 0.0
		view.erase("hit_from")

const SourceCels := preload("res://scripts/ui/source_cels.gd")
const FootballBareRig := preload("res://scripts/ui/football_bare_rig.gd")
const VaulterFeed := preload("res://scripts/ui/vaulter_feed.gd")
const BiteClock := preload("res://scripts/ui/zombie_bite_clock.gd")
const DanceMeal := preload("res://scripts/ui/dance_meal_art.gd")
const GiantSwing := preload("res://scripts/ui/giant_swing_art.gd")
const WriterSignature := preload("res://scripts/ui/writer_signature_art.gd")
const TrialNut := preload("res://assets/combat/test_tallnut.svg")
const WingedGlide := preload("res://scripts/ui/winged_glide_art.gd")

# Purely visual. A frozen/airborne/special-action enemy cannot start the
# windup just because a plant happens to be within its collision box.
func _approach_to_bite(z: MintZombie, body: Rect2, horizon: float) -> float:
	if z.attacking or not z.targetable() or model.now < maxf(z.freeze_until, z.released_until):
		return INF
	if z.id == "newspaper" and z.action_at >= 0.0: return INF
	var pace := z.speed * (1.0 - (z.slow if model.now < z.slow_until else 0.0))
	if pace <= 0.0: return INF
	var waiting := BiteClock.remaining(z, model.now)
	if waiting >= horizon: return INF
	var lead := INF
	for plant in model.plants_in_row(z.row):
		if not plant.blocks: continue
		var gap := plant.bounds.position.x - body.end.x if z.direction() > 0 else body.position.x - plant.bounds.end.x
		if gap < -1.0: continue
		var eta := maxf(waiting, 1000.0 * maxf(gap, 0.0) / pace)
		if eta < horizon: lead = minf(lead, eta)
	return lead

func _imp_thrown(giant: MintZombie, imp: MintZombie) -> void:
	var view := _view_for(imp, ZOMBIES + "imp", MintZombieVisuals.zone(imp), true)
	view["throw_at"] = model.now
	view["throw_x"] = projection.point(giant.bounds(model.lawn).get_center()).x - 28.0

func _edge_imp_thrown(imp: MintZombie, origin: Vector2) -> void:
	var view := _view_for(imp, ZOMBIES + "imp", MintZombieVisuals.zone(imp), true)
	view["throw_at"] = model.now
	view["throw_x"] = projection.point(origin).x

func _tombstone_spawn(cell: Vector2i, z: MintZombie) -> void:
	rise_cues[z.get_instance_id()] = model.now
	var rect := model.lawn.cell_rect(cell)
	var ground := Vector2(rect.get_center().x, rect.end.y - 17.0)
	effect("airdrop_dust", ground, Vector2(92, 26), 0.55)

func _gold_drop(at: Vector2, _amount: int) -> void:
	var coin := Sprite2D.new()
	coin.texture = COIN_DROP_ART
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin.scale = Vector2.ONE * (30.0 / maxf(1.0, COIN_DROP_ART.get_height()))
	coin.position = projection.point(at)
	coin.z_index = 120
	add_child(coin)
	coin_pops.append({"node": coin, "age": 0.0, "origin": coin.position})

func _sync_tombstones() -> void:
	var alive := {}
	for cell: Vector2i in model.tombstones:
		alive[cell] = true
		if not tombstone_nodes.has(cell):
			var sp := Sprite2D.new()
			sp.texture = TOMBSTONE_ART
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			sp.scale = Vector2.ONE * 0.215
			sp.z_index = 0
			actors.add_child(sp)
			tombstone_nodes[cell] = sp
		# The sprite survives a resize, but the board's screen origin moves.
		var stone: Sprite2D = tombstone_nodes[cell]
		var rect := model.lawn.cell_rect(cell)
		var base := projection.point(Vector2(rect.get_center().x, rect.end.y - 15.0))
		stone.position = base - Vector2(0.0, TOMBSTONE_ART.get_height() * stone.scale.y * 0.44)
	for cell in tombstone_nodes.keys():
		if not alive.has(cell):
			tombstone_nodes[cell].queue_free()
			tombstone_nodes.erase(cell)

func _sync_coin_pops(delta: float) -> void:
	var keep: Array[Dictionary] = []
	for item: Dictionary in coin_pops:
		item.age = float(item.age) + delta
		var t := float(item.age) / 0.85
		var sp: Sprite2D = item.node
		if t >= 1.0:
			sp.queue_free()
			continue
		var lift := 44.0 * sin(minf(1.0, t * 1.25) * PI * 0.5)
		sp.position = item.origin + Vector2(0.0, -lift)
		sp.modulate.a = 1.0 - smoothstep(0.55, 1.0, t)
		keep.append(item)
	coin_pops = keep

func _reel_actor(view: Dictionary, z: MintZombie, span: float, lift: float, frozen: bool, glow: float, finishing: bool, lead: float) -> Vector2:
	var sprite: Sprite2D = view.sprite
	var pose := SourceCels.sample(view, z, model.now, z.attacking or finishing, lead, frozen)
	if z.id == "imp" and not pose.eat and not view.has("throw_at"):
		view.walk_pitch = SourceCels.IMP_CYCLE * 0.5
	var zoom := span / float(pose.span)
	var side := -float(z.direction())
	sprite.show()
	sprite.flip_h = side < 0.0
	sprite.texture = pose.texture
	sprite.scale = Vector2.ONE * zoom
	var offset := (sprite.texture.get_size() * 0.5 - Vector2(pose.origin)) * zoom
	sprite.position = Vector2((offset.x + float(pose.offset)) * side, offset.y - lift)
	sprite.rotation = 0.0
	if view.has("throw_at"):
		var t := (model.now - float(view.throw_at)) / 390.0
		sprite.rotation = -0.56 * sin(t * TAU) * (1.0 - t)
	view.meter.position.x = float(pose.offset) * side - LawnMeter.HALF_WIDTH
	view.shadow.position.x += float(pose.offset) * side
	sprite.modulate = Color("#b2cdef") if frozen else Color.WHITE
	_finish_figure(sprite, glow)
	if z.id != "football": return Vector2.INF
	var worn := int(pose.wear) == 2
	var skin: FootballBareRig = view.get("football_skin")
	if skin == null:
		skin = FootballBareRig.new()
		skin.start_phase = fposmod(z.row * 0.37 + z.x / 79.0, 1.0)
		view.node.add_child(skin)
		view["football_skin"] = skin
	skin.set_helmeted(not worn)
	skin.show()
	skin.position = Vector2(float(pose.offset) * side, -lift)
	skin.scale = Vector2(side, 1.0) * span / FootballBareRig.ART_HEIGHT
	var close := not frozen and BiteClock.happened(z, model.now)
	var impact_age := model.now + float(model.t.HIT_FLASH_DURATION) - z.hit_until
	var pulse := smoothstep(0.0, HIT_PEAK_MS, impact_age + 8.0) * smoothstep(0.0, float(model.t.HIT_FLASH_DURATION), z.hit_until - model.now)
	var reach := BiteClock.phase(z, model.now) if z.attacking or finishing else -1.0
	if is_finite(lead): reach = 1.0 - lead / 810.0
	skin.draw_pose(float(view.distance) * projection.stretch.x, reach, close, BiteClock.hand(z), frozen,
		model.now, pulse, BiteClock.since(z, model.now), is_finite(lead))
	skin.mesh.material = BossFinish.cel(glow)
	sprite.hide()
	var cracked: bool = worn and view.get("helmet_intact", false)
	view["helmet_intact"] = not worn
	return sprite.to_local(skin.helmet_world()) if cracked else Vector2.INF

func _hammer_contact(giant: MintZombie, target: MintPlant, destroyed: bool) -> void:
	var center := projection.point(Vector2(target.bounds.get_center().x, target.bounds.end.y + 3.0))
	var toe := center.x + 33.0
	var at := Vector2(toe - 40.0, center.y)
	hammer_cues[giant.get_instance_id()] = {"at": model.now, "ground": at, "toe": toe}
	plant_strikes.hammer_dust(at, model.now, destroyed)

# The painted toe, not the hammer shaft or the center of each differently
# cropped canvas, stays on the grass. Contact's steel face is 40 px left
# of that toe. One socket for all lanes, including the top lane.
const STRIDE_TOE := [126.0,185.0,188.0]
const SWING_TOE := [203.0,208.0,296.0,254.0,296.0,220.0]

func _giant(view: Dictionary, z: MintZombie, frozen: bool, glow: float) -> void:
	var sprite: Sprite2D = view.sprite
	var root: Node2D = view.node
	var cue: Dictionary = hammer_cues.get(z.get_instance_id(), {})
	var windup := z.action_at >= 0.0 and z.blocked != null
	var left := float(model.t.GARGANTUAR_HAMMER_TIME) - (model.now - z.action_at) if windup else INF
	var toe := 33.0 - (z.width * 0.5 + 25.0) * projection.stretch.x
	var anchor: Vector2
	var zoom: float
	var stage := -1
	if windup:
		toe = projection.point(z.blocked.bounds.get_center()).x + 33.0 - root.position.x
	if not cue.is_empty():
		var age := model.now - float(cue.at)
		var recovery := clampf((age - HAMMER_CONTACT_MS) / (HAMMER_RECOVER_MS - HAMMER_CONTACT_MS), 0.0, 1.0)
		stage = GiantSwing.Cue.CONTACT if age < HAMMER_CONTACT_MS else GiantSwing.recover(recovery)
		toe = lerpf(float(cue.toe) - root.position.x, toe, smoothstep(0.0, 1.0, recovery))
	elif left <= HAMMER_FALL_MS:
		stage = GiantSwing.falling(1.0 - clampf(left / HAMMER_FALL_MS, 0.0, 1.0))
	sprite.show()
	sprite.flip_h = false
	sprite.modulate = Color("#b2cdef") if frozen else Color.WHITE
	sprite.rotation = 0.0
	if stage >= 0:
		var swung := GiantSwing.pose(stage)
		sprite.texture = swung.texture
		zoom = BodySize.giant_zoom(z.row, root.position.y, 0.283 * float(swung.scale), float(swung.crown))
		anchor = Vector2(SWING_TOE[stage], Vector2(swung.root).y)
	elif windup or view.distance <= 0.0:
		sprite.texture = MintZombieVisuals.giant(windup)
		zoom = BodySize.giant_zoom(z.row, root.position.y, 0.235, 642.0)
		anchor = Vector2(71.0 if windup else 292.0, sprite.texture.get_height() - 4.0)
		if windup: sprite.rotation = sin(left * 0.004) * 0.016
	else:
		var stride := float(view.distance) / GIANT_STEP
		var step := posmod(floori(stride) + 2, 3)
		zoom = BodySize.giant_zoom(z.row, root.position.y, 0.274, BodySize.GIANT_STRIDE_CROWN[step])
		sprite.texture = MintZombieVisuals.giant_step(step)
		anchor = Vector2(STRIDE_TOE[step], MintZombieVisuals.GIANT_ROOTS[step].y)
	sprite.scale = Vector2.ONE * zoom
	sprite.position = ((sprite.texture.get_size() * 0.5 - anchor) * zoom).rotated(sprite.rotation) + Vector2(toe,0)
	view["giant_toe"] = root.position.x + toe
	# Leave the eyes below the first-row seed tray. Scale about the
	# contact point, so the hand need not stretch to reach a compact hit.
	var lane_scale := GIANT_UNDER_TRAY if z.row == 0 else 1.0
	view.visual_height *= lane_scale
	view["giant_center"] = toe - 40.0 + 87.0*lane_scale
	view.shadow.position.x += view.giant_center
	view.meter.position.x = view.giant_center - LawnMeter.HALF_WIDTH
	_finish_figure(sprite, glow)
	# Retain the full cels as source poses for defeat and status layers.
	# The same live skeleton paints the entire gait, lift and blow.
	view.walk_pitch = GIANT_STEP
	_sync_giant_rider(view, z, sprite, frozen, glow)

func _swing_giant(view: Dictionary, z: MintZombie, skin: StrideSkin, frozen: bool) -> void:
	var cue: Dictionary = hammer_cues.get(z.get_instance_id(), {})
	var age := model.now - float(cue.get("at",-INF))
	var duration := float(model.t.GARGANTUAR_HAMMER_TIME)
	var charging := z.action_at >= 0.0 and z.blocked != null
	var left := duration - (model.now - z.action_at) if charging else INF
	if not frozen or skin.hammer.last_pose.is_empty():
		var ground := Vector2(view.giant_toe - view.node.position.x - 40.0 - view.giant_center,2)/skin.fit
		if not cue.is_empty():
			ground = skin.to_local(to_global(cue.ground))
		var pose := skin.hammer.sample(model.now,left,duration,age,ground,z.row == 0)
		skin.hammer.pose(skin,pose)
	if view.has("giant_rider") and view.giant_rider.visible:
		var rider: Sprite2D = view.giant_rider
		var back := skin.joints[1]
		var seat := back.to_global(Vector2(62,-57))
		rider.scale = Vector2.ONE * 0.40 * (GIANT_UNDER_TRAY if z.row == 0 else 1.0)
		rider.rotation = 0.06 + back.rotation*0.74
		rider.position = view.node.to_local(seat) - rider.transform.basis_xform(Vector2(92,196) - rider.texture.get_size()*0.5)

func _sync_giant_rider(view: Dictionary, z: MintZombie, body: Sprite2D, frozen: bool, glow: float) -> void:
	# Reuse the EXACT live Imp artwork walking on the lawn (SourceCels "imp" / mint_imp_walk.png)
	# anchored by its feet (92, 196) onto the Gargantuar's upper back until thrown (z.upgraded).
	var rider: Sprite2D = view.get("giant_rider")
	var carrying := not z.upgraded and z.life > 0.0
	if not carrying:
		if rider != null: rider.hide()
		return
	if rider == null:
		rider = Sprite2D.new()
		rider.texture = SourceCels.preview("imp", 0)
		rider.z_index = 0
		view.node.add_child(rider)
		view.node.move_child(rider, body.get_index())
		view["giant_rider"] = rider
	rider.show()
	rider.flip_h = false
	rider.modulate = Color("#b2cdef") if frozen else Color.WHITE
	_finish_figure(rider, glow)

static func _writer_invincible(z: MintZombie) -> bool:
	return z.id == "writer" and z.action_at >= 0.0

func _zombie_cold(z: MintZombie) -> bool:
	if _writer_invincible(z): return false
	# Old checkpoints have only the aggregate freeze deadline. Butter and stun are not ice.
	return z.cold_freeze_until > model.now or (z.freeze_until > model.now and z.freeze_until > maxf(z.butter_until, z.stun_until))

func _zombie_status_tint(z: MintZombie) -> Color:
	if z.hypnotized:
		var pulse := 0.5 + 0.5 * sin(model.now * 0.008)
		return Color(lerpf(0.74, 0.88, pulse), lerpf(0.30, 0.40, pulse), lerpf(1.12, 1.26, pulse), 1.0)
	if _writer_invincible(z): return Color.WHITE
	if _zombie_cold(z) or z.slow_until > model.now: return Color("#689ff9")
	if z.burn_until > model.now: return Color("#ff923c")
	return Color.WHITE

func _zombie_status(view: Dictionary, z: MintZombie, lift: float, exposed: bool) -> void:
	if _writer_invincible(z): exposed = false
	var hypno := exposed and z.hypnotized
	var corroded := exposed and not hypno and z.corrosion_until > model.now
	var stunned := exposed and not hypno and z.stun_until > model.now
	var butter := exposed and not hypno and z.butter_until > model.now
	var frost := exposed and not hypno and _zombie_cold(z)
	var slow := exposed and not hypno and z.slow_until > model.now
	var flame := exposed and not hypno and not (frost or slow) and z.burn_until > model.now
	var tint := _zombie_status_tint(z) if exposed else Color.WHITE
	var body_sprite: Sprite2D = view.sprite
	var body_alpha := body_sprite.self_modulate.a if (view.has("pole_set") and view.pole_set.visible) else tint.a
	body_sprite.self_modulate = Color(tint.r, tint.g, tint.b, body_alpha)
	# The passenger follows the back joint in world space as a sibling.
	# Until thrown it should freeze, burn and thaw with its carrier.
	if z.id == "gargantuar" and view.has("giant_rider"): view.giant_rider.self_modulate = tint
	if view.has("football_skin"): view.football_skin.modulate = tint
	var walker: MintWalkerVisual = view.rig
	if walker != null: walker.modulate = tint
	if view.has("lead_previous"): view.lead_previous.self_modulate = tint
	if view.has("statuses"):
		var previous: Dictionary = view.statuses
		if not butter and previous.has("butter"): previous.butter.hide()
		if not frost and previous.has("frost"): previous.frost.hide()
		if not flame and previous.has("flame"): previous.flame.hide()
		if not slow and previous.has("slow"): previous.slow.hide()
	var body := _status_body(view) if (butter or frost or flame or slow or corroded or hypno or stunned) else Rect2()
	_sync_corrosion_mist(view, z, body, corroded)
	_sync_stun_halo(view, z, body, stunned, butter)
	_sync_hypno_eyes(view, z, body, hypno)
	if not (butter or frost or flame or slow): return
	if not view.has("element_phase"):
		view["element_phase"] = fposmod(float(z.get_instance_id() % 997) * 2.399963, TAU)
	var back := -float(z.direction())
	var width := clampf(body.size.x, 54.0, 120.0)
	var size := clampf(body.size.y, 53.0, 157.0)
	var flank := body.get_center().x + back * width * 0.35
	if frost:
		var foot: Vector2 = view.shadow.position - view.node.position
		_status_icon(view, "frost", MintCornArt.tile("frost"), clampf(width * 0.79, 49.0, 76.0), Vector2(foot.x - 4.0, -8.0 - lift))
	if flame:
		var base := Vector2(flank, -size * 0.31 - lift)
		_status_icon(view, "flame", _trimmed(EFFECTS + "status_flame"), 24.0, base)
	if slow:
		_status_icon(view, "slow", _trimmed(EFFECTS + "status_snowflake"), 17.0, Vector2(flank + back * 6.0, -size * 0.64 - lift))
	if butter:
		var crown := _status_crown(view, z, body)
		_status_icon(view, "butter", MintCornArt.tile("butter"), clampf(width * 0.40, 27.0, 39.0), crown)

func _status_body(view: Dictionary) -> Rect2:
	var walker: MintWalkerVisual = view.rig
	if walker != null and walker.visible:
		if walker.street != null and walker.street.visible:
			var rect := (walker.transform * walker.street.transform) * Rect2(-245, -1000, 455, 1000)
			if walker.gear.visible: rect = rect.merge((walker.transform * walker.gear.transform) * walker.gear.get_rect())
			return rect
		return (walker.transform * walker.figure.transform) * walker.figure.get_rect()
	var sprite: Sprite2D = view.sprite
	return sprite.transform * sprite.get_rect()

func _status_crown(view: Dictionary, z: MintZombie, body: Rect2) -> Vector2:
	var walker: MintWalkerVisual = view.rig
	var spot := body.position + body.size * Vector2(0.68 if z.direction() > 0 else 0.34, 0.08)
	if walker != null and walker.visible and walker.street != null and walker.street.visible and walker.street.puppet != null:
		spot = view.node.to_local(walker.street.puppet.crown_world())
	elif walker != null and walker.visible and not walker.active_gear.is_empty():
		spot.x = (walker.transform * walker.gear.position).x
		spot.y = body.position.y + 5.0
	elif z.id in ["gargantuar", "winged"]:
		spot = body.position + body.size * (Vector2(0.52, 0.29) if z.id == "gargantuar" else Vector2(0.43, 0.20))
	spot.y = maxf(spot.y, 90.0 - float(view.node.position.y))
	return spot

func _status_icon(view: Dictionary, key: String, texture: Texture2D, width: float, at: Vector2) -> void:
	if not view.has("statuses"): view["statuses"] = {}
	var tags: Dictionary = view.statuses
	if not tags.has(key):
		var piece := Sprite2D.new()
		piece.texture = texture
		# A street crown draws at +7 relative to its actor. Keep the pat on top.
		if key == "butter": piece.z_index = 8
		if Elements.TAGS.has(key): piece.material = Elements.surface(key)
		view.node.add_child(piece)
		tags[key] = piece
	var sprite: Sprite2D = tags[key]
	sprite.scale = Vector2.ONE * width / texture.get_width()
	sprite.position = at
	if Elements.TAGS.has(key): Elements.animate(sprite, key, model.now, view.element_phase)
	sprite.show()

# Simulation owns damage, landing cell and flight time. The artist's origin
# lives on the cup, and the visual ground plane runs through the actors' soles.
func _lane_floor(row: int) -> float:
	return model.lawn.cell_rect(Vector2i(0, row)).end.y - 9.0


# Sample the crown relative to the body once. The simulation has already
# predicted the body's future x; neither the head nor another actor steers it.
func _lob_launched(shot: MintProjectile, target: MintZombie) -> void:
	var body := target.bounds(model.lawn)
	var center := projection.point(body.get_center())
	var view: Dictionary = peeks.get(target.get_instance_id(), {})
	var crown: Vector2
	if view.is_empty():
		# A zombie can spawn and be fired on before its first rendered frame.
		var rise := BodySize.lawn_span(target, MintZombieVisuals.zone(target).y)
		if MintWalkerVisual.Profiles.BODIES.has(target.id):
			rise = BodySize.STREET + (18.0 if not MintWalkerVisual.helmet_key(target).is_empty() else -4.0)
		crown = Vector2(center.x, maxf(98.0, projection.point(body.end).y - rise))
	else:
		crown = _lob_crown(target, center)
	shot.crown_offset = (crown - center) / projection.stretch

func _lob_ground(shot: MintProjectile, target: MintZombie) -> Vector2:
	if target != null:
		var actor: Dictionary = peeks.get(target.get_instance_id(), {})
		if not actor.is_empty() and actor.shadow.visible:
			# Contact is signalled during physics, before this frame's redraw.
			var foot: Vector2 = actor.shadow.position
			foot.x += (target.x - float(actor.last_x)) * projection.stretch.x
			return foot
		var box := target.bounds(model.lawn)
		return projection.point(Vector2(target.center_x(), box.end.y))
	return projection.point(Vector2(shot.landing.x, _lane_floor(shot.row)))


# Track the visible cap in stage coordinates. Physics can report a hit one
# tick before the walk pose catches up. Only misses land on the lawn.
func _lob_crown(z: MintZombie, ground: Vector2) -> Vector2:
	if z == null: return ground
	var view: Dictionary = peeks.get(z.get_instance_id(), {})
	if view.is_empty(): return ground + Vector2.UP * z.bounds(model.lawn).size.y * projection.stretch.y
	var point: Vector2 = view.node.position + _status_crown(view, z, _status_body(view))
	if view.has("stride_skin") and view.stride_skin.visible and z.id != "winged":
		point = to_local(view.stride_skin.crown_world())
	elif z.id == "football" and view.has("football_skin"):
		point = to_local(view.football_skin.helmet_world()) + Vector2.UP * 12.0
	point.x += (z.x - float(view.last_x)) * projection.stretch.x
	if point.y < 98.0: point += Vector2(15.0 * z.direction(), 98.0 - point.y)
	return point


# A fruit that cannot fit above the top lane meets the hat from the side.
static func _lob_center(contact: Vector2, radius: float, ceiling: float) -> Vector2:
	var rise := clampf(contact.y - ceiling, 0.0, radius)
	return Vector2(contact.x - sqrt(maxf(0.0, radius * radius - rise * rise)), maxf(ceiling, contact.y - radius))


# Resolve the painted socket only once per flight. Keep the offset in
# world space so resizing and restoring a checkpoint keep the same arc.
func _lob_launch(shot: MintProjectile) -> Vector2:
	if shot.release_offset == Vector2.ZERO and shot.melon_hop_index == 0:
		var owner := shot.source_plant
		var offset := Vector2(-49, -9) if shot.type == "corn" else Vector2(-50, -22)
		if owner != null and shot.elapsed < 0.16 and peeks.has(owner.get_instance_id()):
			var actor: Dictionary = peeks[owner.get_instance_id()]
			var body: Sprite2D = actor.sprite
			var socket := Vector2(0.16, 0.14) if shot.type == "corn" else MELON_LAUNCH
			if actor.has("stem_rig"): socket = actor.stem_rig.skin(socket)
			var painted := body.get_rect().position + body.texture.get_size() * socket
			offset = to_local(body.to_global(painted)) - projection.point(shot.origin)
		shot.release_offset = offset / projection.stretch
	return projection.point(shot.origin + shot.release_offset)


func _lob_path(view: Dictionary, shot: MintProjectile, start: Vector2, radius: float, ceiling: float, height: float, delay := 0.0) -> LobPath:
	if not view.has("lob") or view.lob_shift != projection.shift_x:
		if shot.melon_hop_index > 0 and shot.crown_offset == Vector2.ZERO:
			var target := model.lob_target(shot, model.zombies)
			if target != null:
				var contact := _lob_crown(target, _lob_ground(shot, target))
				shot.crown_offset = projection.world_at(contact) - shot.landing
		var end := projection.point(shot.landing + shot.crown_offset)
		if shot.crown_offset != Vector2.ZERO:
			end = _lob_center(end, radius, ceiling)
		else:
			end.y = projection.point(Vector2(shot.landing.x, _lane_floor(shot.row))).y - radius
		# Short throws need a shallower arc, not the same lift in half the time.
		var lift := height if shot.type == "watermelon" else minf(height, 12.0 + absf(end.x - start.x) * 0.12 + absf(end.y - start.y) * 0.13)
		view.lob = LobPath.new(start, end, lift, ceiling, shot.flight - delay)
		view.lob_shift = projection.shift_x
	return view.lob

func _corn_flight(view: Dictionary, p: MintProjectile) -> void:
	var source_row := model.lawn.cell_at(p.origin).y
	var natural_arc := float(model.t.CORN_KERNEL_ARC_HEIGHT) + absf(p.landing.y - p.origin.y) * 0.7
	var folded_lane := p.row == source_row and p.arc > natural_arc + 4.0
	# Stagger the folded double at the cup instead of curving one sideways.
	var delay := minf(0.095, p.flight * 0.18) if folded_lane else 0.0
	var phase := clampf((p.elapsed - delay) / (p.flight - delay), 0.0, 1.0)
	var sprite: Sprite2D = view.sprite
	var texture_size := sprite.texture.get_size()
	var span := MintCornArt.span(p.corn_variant, model.run.has_passive("plump_corn"))
	sprite.scale = Vector2.ONE * (span / maxf(texture_size.x, texture_size.y))
	sprite.rotation = MintCornArt.rotation_at(p.corn_variant, phase) + (0.40 * sin(phase * PI) if folded_lane else 0.0)
	var ceiling := 82.0 + texture_size.length() * sprite.scale.x * 0.5
	var start := _lob_launch(p)
	var height := p.arc * projection.stretch.y
	if folded_lane:
		# Give the doubled edge throw its own lower arc from the same cup.
		height *= 0.52
	var path := _lob_path(view, p, start, span * 0.35, ceiling, height, delay)
	view.node.position = path.point(phase)
	var release := 1.0 - smoothstep(0.0, minf(0.23, p.flight * 0.48), p.elapsed)
	sprite.scale *= 1.0 - 0.32 * release
	if view.shadow == null:
		var mark := Sprite2D.new()
		mark.texture = SHADOW
		shadows.add_child(mark)
		view.shadow = mark
	var floor_y := lerpf(_lane_floor(source_row), _lane_floor(p.row), phase)
	var mark: Sprite2D = view.shadow
	mark.position = Vector2(view.node.position.x, projection.point(Vector2(p.position.x, floor_y)).y)
	var lift := clampf((mark.position.y - view.node.position.y - sprite.position.y - 18.0) / 104.0, 0.0, 1.0)
	var width := 27.0 if p.corn_variant == "popcorn" else (24.0 if p.corn_variant == "butter" else span * 0.79)
	mark.scale = Vector2(width, width * 0.26) * (1.0 - lift * 0.29) / SHADOW.get_size()
	mark.modulate.a = 0.43 - 0.19 * lift

func _watermelon_pose(p: MintPlant) -> Texture2D:
	var age := model.now - p.last_shot
	var cel := mini(20, maxi(0, floori(age * 0.06 + 0.0001))) if p.last_shot >= 0.0 else 0
	if watermelon_cels.is_empty():
		for i in 21:
			var tile := AtlasTexture.new()
			tile.atlas = MELON_ATLAS
			tile.region = Rect2(Vector2(i % 6, i / 6) * MELON_FRAME, MELON_FRAME)
			tile.filter_clip = true
			watermelon_cels.append(tile)
	return watermelon_cels[cel]

func _melon_shadow(view: Dictionary, shot: MintProjectile, u: float, radius: float) -> void:
	var feet := _lob_ground(shot, null)
	const WIDTH := 37.0
	if view.shadow == null:
		var mark := Sprite2D.new()
		mark.texture = SHADOW
		shadows.add_child(mark)
		view.shadow = mark
	var shade: Sprite2D = view.shadow
	var row := clampi(model.lawn.cell_at(shot.origin).y, 0, model.lawn.shape.y - 1)
	var turf := projection.point(Vector2(shot.origin.x, _lane_floor(row))).y
	if shot.melon_hop_index > 0: turf = view.get("hop_floor", turf)
	shade.position = Vector2(view.node.position.x, lerpf(turf, feet.y, u))
	var lift := clampf((shade.position.y - view.node.position.y - radius) / 136.0, 0.0, 1.0)
	shade.scale = Vector2(WIDTH, WIDTH * 0.27) * (1.0 - lift * 0.35) / SHADOW.get_size()
	shade.modulate.a = 0.52 - 0.34 * lift
	shade.visible = view.sprite.visible


func _watermelon_flight(view: Dictionary, shot: MintProjectile) -> void:
	var owner := shot.source_plant
	var first := shot.melon_hop_index == 0
	var actor: Dictionary = peeks.get(owner.get_instance_id(), {}) if first and owner != null and owner.health > 0.0 else {}
	var elapsed_ms := shot.elapsed * 1000.0
	var release_age := model.now - owner.last_shot if not actor.is_empty() and elapsed_ms < 165.0 else elapsed_ms
	var sprite: Sprite2D = view.sprite
	sprite.visible = release_age + 0.0001 >= MELON_RELEASE_MS or actor.is_empty()
	var lag := MELON_RELEASE_MS * 0.001 if first else 0.0
	var phase := clampf((shot.elapsed - lag) / maxf(0.001, shot.flight - lag), 0.0, 1.0)
	var arc := shot.arc * projection.stretch.y
	if first: arc += 35.0 + minf(44.0, absf(shot.landing.x - shot.origin.x) * 0.11)
	if sprite.visible:
		var radius := MELON_FLIGHT_SPAN * 0.42
		var path := _lob_path(view, shot, _lob_launch(shot), radius, 106.0, arc, lag)
		view.node.position = path.point(phase)
		sprite.position = Vector2.ZERO
		_melon_shadow(view, shot, phase, radius)
	sprite.rotation = -1.7 * (float(shot.melon_hop_index) + phase)
	if shot.element == "fire":
		if not view.has("fruit_flame"):
			var flame_layer := Node2D.new()
			view.node.add_child(flame_layer)
			flame_layer.z_index = -1
			flame_layer.draw.connect(_draw_melon_flame.bind(flame_layer, shot))
			view["fruit_flame"] = flame_layer
		view.fruit_flame.position = sprite.position
		view.fruit_flame.visible = sprite.visible
		view.fruit_flame.queue_redraw()
	if not actor.is_empty() and release_age < 160.0:
		var plant_sprite: Sprite2D = actor.sprite
		var held_span := MELON_FRAME.x * plant_sprite.scale.x * MELON_HELD_RATIO
		sprite.scale *= lerpf(held_span / MELON_FLIGHT_SPAN, 1.0, smoothstep(MELON_RELEASE_MS, 160.0, release_age))

func _draw_melon_flame(layer: Node2D, shot: MintProjectile) -> void:
	var flicker := sin(shot.elapsed * 32.0)
	MELON_ELEMENT.flame(layer, Vector2(-13.0, -1.0), 0.85 + flicker * 0.12, -1.06, 0.90)
	MELON_ELEMENT.flame(layer, Vector2(-18.0, 7.0), 0.66 - flicker * 0.08, -1.28, 0.74)
	layer.draw_circle(Vector2(-23.0 - flicker * 3.0, 7.0), 1.3, Color(1.0, 0.63, 0.17, 0.82), true, -1.0, true)

func _lob_contact(shot: MintProjectile, target: MintZombie) -> void:
	var at := shot.landing
	var view: Dictionary = peeks.get(shot.get_instance_id(), {})
	var path: LobPath = view.get("lob")
	var foot := _lob_ground(shot, target)
	var point := _lob_crown(target, foot)
	if shot.type == "watermelon":
		var cell := model.lawn.cell_at(at).clamp(Vector2i.ZERO, model.lawn.shape - Vector2i.ONE)
		var ground := foot
		if shot.melon_hops_left > 0:
			# Keep both sides of a bounce on the same painted point. The head
			# may have swayed since the launch bearing was locked.
			if path != null and shot.crown_offset != Vector2.ZERO:
				point = projection.point(at + shot.crown_offset)
			view.hop_floor = ground.y
			var origin := path.finish if path != null else _lob_center(point, MELON_FLIGHT_SPAN * 0.42, 106.0)
			shot.release_offset = projection.world_at(origin) - at
			shot.crown_offset = Vector2.ZERO
			view.erase("lob")
			watermelon_impact.thud(point, ground, model.now, shot.melon_color())
		else:
			var miss := path if target == null and shot.crown_offset != Vector2.ZERO else null
			if shot.alloy_melon:
				watermelon_impact.thud(point, ground, model.now, shot.melon_color(), miss)
			else:
				var footprint := projection.area(model.lawn.clipped_area(cell, Vector2i.ONE))
				watermelon_impact.burst(point, ground, footprint, projection.cell_size(), model.now, shot.element, miss)
		return
	var variant := shot.corn_variant
	var ground := projection.point(Vector2(at.x, _lane_floor(shot.row)))
	if target == null or variant == "popcorn": point = ground
	var layer := corn_ground_fx if variant == "popcorn" else projectile_fx
	var miss := path if target == null and variant != "popcorn" else null
	var facing := float(target.direction()) if target != null and variant == "butter" else -1.0
	layer.corn_contact(variant, point, model.now, target != null, miss, facing, model.run.has_passive("plump_corn"))

func _empty_miner_lane(z: MintZombie) -> bool:
	# The old framing inset keeps an empty lane's entry readable. A real
	# rear plant, including one in column one, instead fixes the tunnel mouth.
	var empty_exit := model.lawn.origin.x + 6.0 - floorf(z.width * 0.5)
	return z.x >= empty_exit - 0.01 and model.plants_in_row(z.row).is_empty()

func _miner(view: Dictionary, z: MintZombie, frozen: bool, glow: float, approach: float, contact: bool) -> void:
	var sprite: Sprite2D = view.sprite
	var foot: Vector2 = view.node.position
	var turf := MintLawnProjection.SCREEN_RECT.position.x
	var empty_lane := _empty_miner_lane(z)
	var mouth := turf + 61.0 if empty_lane else foot.x
	if z.mining == "emerging":
		var progress := clampf(1.0 - (z.mining_until - model.now) / float(model.t.MINER_EMERGE_TIME), 0.0, 1.0)
		var late := progress >= 0.50
		var pose := MintBossStoryArt.miner_rise(late)
		var zoom := _miner_zoom(foot, pose)
		# Base the reveal on the cropped pose so the first-row lamp rises at the same beat.
		var sink := zoom * (395.0 * (1.0 - smoothstep(0.0, 0.69, progress)))
		if late: sink += 151.0 * zoom * (1.0 - smoothstep(0.50, 0.84, progress))
		var source: AtlasTexture = pose.texture
		var origin: Vector2 = pose.origin
		var clipped: AtlasTexture = view.get("miner_clip")
		if clipped == null:
			clipped = AtlasTexture.new()
			clipped.filter_clip = true
			view["miner_clip"] = clipped
		var reveal := origin.y - (sink - 5.0) / zoom
		clipped.atlas = source.atlas
		clipped.region = Rect2(source.region.position, Vector2(source.region.size.x, clampf(reveal, 1.0, source.region.size.y)))
		var inset := maxf(0.0, mouth - foot.x)
		sprite.visible = reveal > 8.0
		sprite.texture = clipped
		sprite.scale = Vector2.ONE * zoom
		sprite.position = (clipped.get_size() * 0.5 - origin) * zoom + Vector2(inset, sink)
		sprite.rotation = 0.0
		view["dirt_anchor"] = foot + Vector2(inset, -5.0)
		view["dirt_min_x"] = turf if empty_lane else 0.0
		view["miner_exit_x"] = foot.x
		view["miner_exit_inset"] = inset
		view["dirt_until"] = z.mining_until + 270.0
		_miner_dirt(view, sin(smoothstep(0.17, 0.87, progress) * PI) * 0.70, 1.0, progress)
		view.miner_mound.z_index = -1 if progress >= 0.82 else 0
	elif z.mining == "surface":
		# The true miner attacks with his pick. Its planted impact drawing
		# belongs on the actual damage tick, not on emergence/cooldown resets.
		var recovery := not frozen and (z.attacking or contact) and BiteClock.happened(z, model.now, 200.0)
		var windup := not frozen and (is_finite(approach) or (z.attacking and BiteClock.remaining(z, model.now) <= 470.0))
		var strike := recovery or windup
		var pose := MintBossStoryArt.miner_swing(recovery) if strike else MintBossStoryArt.miner_stride(view.distance)
		var recoil := 0.0 if frozen else smoothstep(0.0, float(model.t.HIT_FLASH_DURATION), z.hit_until - model.now)
		if frozen and view.has("miner_still"):
			pose = view.miner_still
		elif recoil > 0.04 and not recovery:
			pose = MintBossStoryArt.miner_rest(0)
			glow *= 0.52 * recoil
		if not frozen: view["miner_still"] = pose
		if contact and z.visual_bite_at == model.now: view["bite_pose_at"] = model.now
		var origin: Vector2 = pose.origin
		var zoom := _miner_zoom(foot, pose)
		if not strike and recoil <= 0.04 and not z.attacking: view.walk_pitch = MintBossStoryArt.MINER_STEP
		var base_exit := projection.point(Vector2(model.lawn.origin.x + 6.0, 0)).x
		var exit_x := float(view.get("miner_exit_x", base_exit))
		var exit_inset := float(view.get("miner_exit_inset", mouth - base_exit if empty_lane else 0.0))
		var inset := exit_inset * (1.0 - smoothstep(0.0, 150.0, foot.x - exit_x))
		view["miner_inset"] = inset
		sprite.show()
		sprite.texture = pose.texture
		sprite.scale = Vector2.ONE * zoom
		sprite.rotation = -0.074 * recoil
		sprite.position = ((sprite.texture.get_size() * 0.5 - origin) * zoom).rotated(sprite.rotation) + Vector2(inset, 0)
		view.shadow.position.x += inset
		view.meter.position.x = -LawnMeter.HALF_WIDTH + inset
		if view.has("miner_mound"):
			var remaining := clampf((float(view.dirt_until) - model.now) / 270.0, 0.0, 1.0)
			_miner_dirt(view, 0.0, remaining)
	else:
		sprite.show()
		sprite.texture = MintBossStoryArt.miner_burrow(float(view.distance))
		sprite.scale = Vector2.ONE * 98.0 / sprite.texture.get_width()
		sprite.position = Vector2(maxf(0.0, mouth - foot.x), 3.0 - sprite.texture.get_height() * sprite.scale.y * 0.5)
		sprite.rotation = 0.0
		if view.has("miner_mound"):
			_miner_dirt(view, 0.0, 0.0)
	sprite.modulate = Color("#b2cdef") if frozen else Color.WHITE
	if z.mining in ["surface", "emerging"]: _finish_figure(sprite, glow)
	else: _flash(sprite, glow)

func _worker_span(_z: MintZombie, _foot: Vector2) -> float:
	return BodySize.STREET

func _worker_rise(view: Dictionary, z: MintZombie, foot: Vector2) -> void:
	var sprite: Sprite2D = view.sprite
	var turf := MintLawnProjection.SCREEN_RECT.position.x
	var empty_lane := _empty_miner_lane(z)
	var mouth := turf + 61.0 if empty_lane else foot.x
	if z.mining == "burrowing":
		if view.rig != null: view.rig.hide()
		sprite.show()
		sprite.texture = MintBossStoryArt.miner_burrow(view.distance)
		BossFinish.clear(sprite)
		sprite.scale = Vector2.ONE * 72.0 / sprite.texture.get_width()
		sprite.position = Vector2(maxf(0.0,mouth-foot.x),2.0-sprite.texture.get_height()*sprite.scale.y*0.5)
		return

	sprite.hide()
	var gate: Control = view.get("worker_gate")
	if gate == null:
		gate = Control.new()
		gate.name = "WorkerSoilClip"
		gate.position = Vector2(-172,-169)
		gate.size = Vector2(344,171)
		gate.clip_contents = true
		gate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.node.add_child(gate)
		view["worker_gate"] = gate
	var walker: MintWalkerVisual = view.rig
	if walker == null:
		walker = MintWalkerVisual.new()
		gate.add_child(walker)
		view["rig"] = walker
	elif walker.get_parent() != gate:
		walker.reparent(gate,false)
	gate.show()
	walker.show()
	var span := _worker_span(z,foot)
	view["visual_height"] = span
	var progress := clampf(1.0 - (z.mining_until - model.now) / float(model.t.MINER_EMERGE_TIME),0.0,1.0)
	var inset := maxf(0.0,mouth-foot.x)
	var sink := (span * 1.17 + 2.0) * (1.0 - smoothstep(0.01,0.94,progress))
	walker.position = Vector2(inset,sink)-gate.position
	walker.set_outfit(z)
	walker.prepare_contact(Vector2(-44,-55),INF,0.0)
	walker.animate(z,model.now,span,false,_flash_surface(0.0))
	walker.scale.x = -1.0
	view["worker_mouth"] = foot.x + inset
	view["worker_exit_x"] = foot.x
	view["dirt_anchor"] = Vector2(view.worker_mouth,foot.y-3.0)
	view["dirt_min_x"] = turf if empty_lane else 0.0
	view["dirt_until"] = z.mining_until + 300.0
	var cover := lerpf(1.0,0.70,smoothstep(0.72,1.0,progress))
	_miner_dirt(view,sin(smoothstep(0.12,0.8,progress)*PI)*0.62,cover,progress)

func _worker_exit(view: Dictionary, walker: MintWalkerVisual, foot: Vector2) -> void:
	var exit_x: float = view.worker_exit_x
	var step := smoothstep(0.0, 110.0, foot.x - exit_x)
	var inset := (float(view.worker_mouth) - exit_x) * (1.0 - step)
	walker.position.x += inset
	view.shadow.position.x += inset
	view.meter.position.x = -LawnMeter.HALF_WIDTH + inset
	var soil := clampf((float(view.dirt_until) - model.now) / 300.0, 0.0, 1.0)
	_miner_dirt(view, 0.0, soil * 0.70)
	if step >= 1.0 and soil <= 0.0: view.erase("worker_mouth")

func _miner_zoom(foot: Vector2, pose: Dictionary) -> float:
	# Reserve standing height even while crouched so the first row keeps a stable scale.
	return 134.0 / float(pose.span)

func _miner_dirt(view: Dictionary, dust_opacity: float, mound_opacity: float, rise := -1.0) -> void:
	if not view.has("miner_mound"):
		view["miner_dust"] = _miner_soil_sprite(view.node, 3, 61.0)
		view["miner_mound"] = _miner_soil_sprite(view.node, 0, 78.0)
		var chips: Array[Sprite2D] = []
		for i in MINE_DEBRIS.size():
			chips.append(_miner_soil_sprite(view.node, 1 + i % 2, 9.3 - 0.62 * i))
		view["miner_chips"] = chips
	var local: Vector2 = view.dirt_anchor - view.node.position
	var dust: Sprite2D = view.miner_dust
	var dust_drift := smoothstep(0.15, 0.89, rise)
	dust.position = local + Vector2(3.0 + 10.0 * dust_drift, -4.0 - 12.0 * dust_drift)
	dust.scale = Vector2.ONE * lerpf(49.0, 69.0, dust_drift) / dust.texture.get_width()
	dust.modulate.a = dust_opacity
	dust.visible = dust_opacity > 0.01
	var mound: Sprite2D = view.miner_mound
	mound.position = local
	mound.modulate.a = mound_opacity
	mound.visible = mound_opacity > 0.01
	var chips: Array[Sprite2D] = view.miner_chips
	var edge := float(view.get("dirt_min_x", MintLawnProjection.SCREEN_RECT.position.x))
	for i in chips.size():
		var fragment := chips[i]
		var arc: Vector3 = MINE_DEBRIS[i]
		var step := (rise - arc.z) / (0.48 + 0.024 * (i % 3))
		fragment.visible = step > 0.0 and step < 1.15
		if not fragment.visible: continue
		var flight := minf(step, 1.0)
		var dx := arc.x * (0.12 + 0.88 * flight)
		var lift := 4.0 * flight * (1.0 - flight) * arc.y
		fragment.position = local + Vector2(maxf(dx, edge - float(view.dirt_anchor.x) + 7.0), -1.5 - lift + 4.0 * flight)
		fragment.rotation = (0.32 + 2.15 * flight) * signf(arc.x)
		fragment.modulate.a = (1.0 - smoothstep(0.82, 1.15, step)) * mound_opacity

func _miner_soil_sprite(parent: Node, kind: int, width: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = MintBossStoryArt.miner_soil(kind)
	sprite.scale = Vector2.ONE * width / sprite.texture.get_width()
	parent.add_child(sprite)
	return sprite

func _writer(view: Dictionary, z: MintZombie, extent: Vector2, frozen: bool, glow: float) -> void:
	var sprite: Sprite2D = view.sprite
	var pose := MintBossStoryArt.writer_stride(view.distance)
	var tilt := 0.0
	var sink := 0.0
	if z.action_at >= 0.0:
		var elapsed := model.now - z.action_at
		var writing := float(model.t.WRITER_WRITE_TIME)
		var ink := float(model.t.WRITER_INK_TIME)
		var ink_at := elapsed - writing
		var lift := ink_at - ink
		if elapsed < 92.0 or lift >= 570.0:
			pose = MintBossStoryArt.writer_reaction(0)
			sink = 3.0 * (1.0 - smoothstep(0.0, 92.0, elapsed))
		elif ink_at < 0.0 or z.action_row < 0:
			# Shoulder, elbow and pen are in each frame; no independent pen
			# sprite is dragged over the paper.
			var setup := smoothstep(92.0, writing, elapsed)
			pose = WriterSignature.pose(setup, false)
			tilt = 0.019 * sin(PI * setup)
		else:
			# Halfway into the drawn stroke is the real in-game erasure.
			var stroke := 0.5 * smoothstep(0.0, ink, ink_at) if lift < 0.0 else 0.5 + 0.5 * smoothstep(0.0, 440.0, lift)
			pose = WriterSignature.pose(stroke, true)
			tilt = -0.025 * sin(PI * stroke)
			sink = 2.0 * sin(PI * stroke)
	elif not frozen:
		if z.hit_until <= model.now: view.walk_pitch = MintBossStoryArt.WRITER_STEP
		if z.hit_until > view.hit_mark:
			view.hit_mark = z.hit_until
			view["writer_braced"] = float(view.get("writer_hp", z.life)) - z.life >= float(model.t.BULLET_DAMAGE) * 2.0
		var hurt := z.hit_until - model.now
		if hurt > 0.0:
			var recoil := smoothstep(0.0, float(model.t.HIT_FLASH_DURATION), hurt)
			if view.get("writer_braced", false): pose = MintBossStoryArt.writer_reaction(1)
			tilt += 0.071 * recoil
			sink += 3.0 * recoil
	view["writer_hp"] = z.life
	var foot: Vector2 = view.node.position
	var origin: Vector2 = pose.origin
	var span := extent.y
	view["visual_height"] = span
	var zoom := span / float(pose.span)
	sprite.texture = pose.texture
	sprite.scale = Vector2.ONE * zoom
	sprite.rotation = tilt
	sprite.position = ((sprite.texture.get_size() * 0.5 - origin) * zoom).rotated(tilt) + Vector2(0, sink)
	sprite.modulate = Color("#b2cdef") if frozen else Color.WHITE
	_finish_figure(sprite, glow)

func _vaulter(view: Dictionary, z: MintZombie, span: float, lift: float, progress: float, frozen: bool, glow: float, finishing: bool, lead: float) -> void:
	var sprite: Sprite2D = view.sprite
	var foot: Vector2 = view.node.position
	var braced := z.upgraded and (z.attacking or finishing or (frozen and view.has("vaulter_hold"))) and progress < 0.0
	if not braced: view.erase("vaulter_hold")
	var setting := PoleSet.sample(view,z,model,frozen) if progress < 0.0 and not z.upgraded else 0.0
	var pose: Dictionary
	if braced:
		pose = VaulterFeed.sample(view, z, model.now, lead, frozen)
	elif progress >= 0.0:
		pose = MintVaulterArt.vault(progress)
	else:
		pose = MintVaulterArt.stride(z.upgraded or setting > 0.0, view.distance)
		if setting <= 0.0: view.walk_pitch = MintVaulterArt.STEP
	var zoom := span / float(pose.span)
	if braced:
		var stance := span * (176.0 / 785.0)
		view.shadow.position.x += stance
		view.meter.position.x = -LawnMeter.HALF_WIDTH + stance
	else:
		view.meter.position.x = -LawnMeter.HALF_WIDTH
	sprite.rotation = 0.0
	var planted := progress >= 0.0 and progress < MintVaulterArt.RELEASE
	var top := z.row == 0
	var start_angle := -0.77 if top else -0.95
	var shaft_length := 170.0 * BodySize.VAULT_INK_RATIO
	if planted:
		var shaft := MintVaulterArt.shaft(progress)
		var cap: Vector2 = shaft[0]
		var axis: Vector2 = shaft[1] - cap
		# The lifted knee crop uses 75.5% of the shaft length above the planted
		# cap at the top-row angle. Fit the whole rotation, not just the apex.
		if progress >= 0.18: zoom = shaft_length / axis.length()
		var swing := smoothstep(0.0, 0.42, progress) - smoothstep(0.42, MintVaulterArt.RELEASE, progress)
		var angle := start_angle - (0.025 if top else 0.12) * swing
		sprite.rotation = angle - axis.angle()
		var base := projection.point(Vector2(z.jump_origin + z.width * 0.5, 0)).x - 82.0
		var tip := Vector2(base, foot.y - 4.0)
		var free := smoothstep(0.295, 0.59, progress)
		var end := foot + (cap - Vector2(pose.origin)) * zoom - Vector2(0,lift)
		end.y = minf(end.y, foot.y - 4.0)
		tip = tip.lerp(end,free)
		if top and progress >= 0.33:
			var top_offset: float = (pose.texture.get_size() * 0.5 - cap).rotated(sprite.rotation).y - pose.texture.get_height() * 0.5
			tip.y = maxf(tip.y, 81.0 - top_offset * zoom)
		# In the first cel the pole ends at the collar. Continue it behind the body.
		if progress < 0.18:
			if not view.has("shaft"):
				var extension := Sprite2D.new()
				extension.texture = MintVaulterArt.dropped_pole()
				extension.show_behind_parent = true
				view.node.add_child(extension)
				view["shaft"] = extension
			var tail: Sprite2D = view.shaft
			tail.position = tip - foot + Vector2.from_angle(angle) * shaft_length * 0.68
			tail.scale = Vector2.ONE * shaft_length * 0.64 / (tail.texture.get_size().length() * 0.94)
			tail.rotation = angle + 0.82
		elif view.has("shaft"):
			view.shaft.hide()
		sprite.position = tip - foot + (pose.texture.get_size() * 0.5 - cap).rotated(sprite.rotation) * zoom
		var center := tip + Vector2.from_angle(angle) * shaft_length * 0.5
		view["held_pole_at"] = center
		view["held_pole_zoom"] = shaft_length / (0.94 * MintVaulterArt.dropped_pole().get_size().length())
	elif view.has("held_pole_at"):
		var center: Vector2 = view.held_pole_at
		view.erase("held_pole_at")
		if z.jumps_left <= 1 or z.jump_barred or z.upgraded:
			view["released_pole"] = _let_go_of_pole(center, foot.y, view.held_pole_zoom)
	sprite.texture = pose.texture
	sprite.flip_h = z.direction() > 0
	sprite.scale = Vector2.ONE * zoom
	if not planted:
		var v_off := (sprite.texture.get_size() * 0.5 - Vector2(pose.origin)) * zoom
		if sprite.flip_h: v_off.x = -v_off.x
		sprite.position = v_off - Vector2(0, lift)
	if setting > 0.0:
		if not view.has("pole_set"):
			var grip := PoleSet.new()
			grip.use_parent_material = true
			sprite.add_child(grip)
			view["pole_set"] = grip
		var first := MintVaulterArt.vault(0.0)
		var planted_zoom := span / float(first.span)
		sprite.self_modulate.a = 0.0
		view.pole_set.show()
		BossFinish.ink(view.pole_set, MintVaulterArt.RUN)
		view.pole_set.pose(pose,setting,zoom,foot.y-85.0,top,planted_zoom,start_angle,shaft_length)
	elif view.has("pole_set") and view.pole_set.visible:
		view.pole_set.hide()
		sprite.self_modulate.a = 1.0
	sprite.modulate = Color("#b2cdef") if frozen else Color.WHITE
	_finish_figure(sprite, glow)

func _let_go_of_pole(from: Vector2, ground_y: float, zoom: float) -> Sprite2D:
	var pole := Sprite2D.new()
	pole.texture = MintVaulterArt.dropped_pole()
	pole.scale = Vector2.ONE * zoom
	pole.position = from
	pole.rotation = -0.13
	actors.add_child(pole)
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW
	shadow.hide()
	shadows.add_child(shadow)
	var extent := pole.texture.get_size().length() * zoom * 0.47
	pole_drops.append({"sprite": pole, "shadow": shadow, "from": from, "ground_y": ground_y,
		"started": model.now, "half_length": extent})
	return pole

func _sync_dropped_poles() -> void:
	for index in range(pole_drops.size() - 1, -1, -1):
		var drop := pole_drops[index]
		var age := model.now - float(drop.started)
		var pole: Sprite2D = drop.sprite
		var shadow: Sprite2D = drop.shadow
		if age >= 910.0:
			pole.queue_free()
			shadow.queue_free()
			pole_drops.remove_at(index)
			continue
		var fall := clampf(age / 320.0, 0.0, 1.0)
		var skip := clampf((age - 320.0) / 185.0, 0.0, 1.0)
		var swing := lerpf(-0.13, 0.68, smoothstep(0.0, 1.0, fall)) + 0.14 * skip
		var from: Vector2 = drop.from
		var ground := float(drop.ground_y)
		var half_length := float(drop.half_length)
		var tip_height := absf(sin(swing - 0.82)) * half_length
		var rebound := 18.0 * 4.0 * skip * (1.0 - skip)
		var hang := (1.0 - fall * fall) * maxf(0.0, ground - from.y - tip_height - 4.0)
		var fade := 1.0 - smoothstep(645.0, 910.0, age)
		pole.position = Vector2(from.x + 27.0 * fall + 15.0 * (1.0 - pow(1.0 - skip, 2.0)),
			ground - tip_height - rebound - hang - 4.0)
		pole.rotation = swing
		pole.modulate.a = fade
		var flat_span := 2.0 * half_length * cos(swing - 0.82)
		_shadow_at(shadow, Vector2(pole.position.x - 4.0, ground), Vector2(flat_span + 10.0, 13.0), hang + rebound)
		shadow.show()
		shadow.modulate.a *= fade * lerpf(0.27, 0.82, fall)

func _drop_canopy(view: Dictionary, rider: MintZombie, falling: float, size_factor: float) -> void:
	var canopy: Sprite2D = view.get("canopy")
	var compact_chute := rider.row == 0
	var walker: MintWalkerVisual = view.rig
	var harness := walker != null and walker.street != null and walker.street.visible
	if canopy == null:
		canopy = Sprite2D.new()
		view.node.add_child(canopy)
		view.node.move_child(canopy, 0)
		view["canopy"] = canopy
		view["chute_compact"] = compact_chute
	if falling > 0.0:
		var body := _status_body(view)
		var shoulder := body.position.y + body.size.y * 0.24
		var trail := -float(rider.direction())
		var hook_x := trail * 6.0 * size_factor
		if harness:
			var joint := walker.transform * (walker.street.transform * walker.street.shoulder_socket())
			shoulder = minf(shoulder, joint.y)
			hook_x = joint.x + trail * 4.0 * size_factor
		var cloth := lerpf(0.74, 1.0, smoothstep(0.0, 0.42, falling))
		var span := minf(51.0 * size_factor * cloth, maxf(1.0, view.node.position.y + shoulder - 82.0))
		canopy.texture = MintWingedArt.display_chute(0, compact_chute)
		canopy.scale = Vector2.ONE * span / canopy.texture.get_height()
		canopy.position = Vector2(hook_x + 2.5 * sin(falling * TAU), shoulder - span * 0.5)
		canopy.rotation = sin(falling * TAU) * 0.085
		canopy.modulate.a = 1.0
		canopy.show()
		if harness: walker.street.tether(canopy, compact_chute)
		view["canopy_end"] = rider.airdrop_until
		view["chute_anchor"] = view.node.position + canopy.position + Vector2(0, span * 0.5)
		view["chute_ground"] = view.node.position + Vector2(trail * 32.0, -3.0)
		view["chute_span"] = span
	elif canopy.visible:
		if harness: walker.street.tether(null, compact_chute)
		_fold_canopy(view,view.node.position)

# A legal hit can remove the rider on the touchdown tick itself, before the
# live view sees a single grounded frame. Keep only the cloth and its anchors.
func _release_canopy(view: Dictionary) -> void:
	var walker: MintWalkerVisual = view.rig
	if walker != null and walker.street != null: walker.street.tether(null,view.chute_compact)
	var canopy: Sprite2D = view.canopy
	canopy.reparent(actors)
	canopy.z_index = -1
	var cloth := {"canopy":canopy, "canopy_end":view.canopy_end, "chute_compact":view.chute_compact,
		"chute_anchor":view.chute_anchor, "chute_ground":view.chute_ground, "chute_span":view.chute_span}
	view.erase("canopy")
	_fold_canopy(cloth,Vector2.ZERO)
	if canopy.visible: loose_canopies.append(cloth)
	else: canopy.queue_free()

func _fold_canopy(view: Dictionary, origin: Vector2) -> void:
	var canopy: Sprite2D = view.canopy
	var compact_chute: bool = view.chute_compact
	var fold := clampf((model.now - float(view.canopy_end)) / 425.0, 0.0, 1.0)
	var slack := smoothstep(0.04, 0.66, fold)
	var stage := 0 if fold < 0.10 else (1 if fold < 0.57 else 2)
	canopy.texture = MintWingedArt.display_chute(stage, compact_chute)
	var deployed_height := MintWingedArt.display_chute(0, compact_chute and stage == 0).get_height()
	canopy.scale = Vector2.ONE * (float(view.chute_span) / deployed_height) * lerpf(1.0, 0.85, slack)
	var anchor := Vector2(view.chute_anchor).lerp(Vector2(view.chute_ground), slack)
	canopy.position = anchor - origin - Vector2(0, canopy.texture.get_height() * canopy.scale.y * 0.5)
	canopy.rotation = 0.18 * sin(slack * PI)
	canopy.modulate.a = 1.0 - smoothstep(0.72, 1.0, fold)
	if fold >= 1.0: canopy.hide()

func _release_football_chip(fracture: Vector2, ground: float) -> Sprite2D:
	var fragment := Sprite2D.new()
	fragment.texture = preload("res://assets/combat/mint_football_loose_helmet.svg")
	fragment.scale = Vector2.ONE * 35.0 / fragment.texture.get_width()
	fragment.position = fracture
	fragment.z_index = 20
	actors.add_child(fragment)
	var contact := Sprite2D.new()
	contact.texture = SHADOW
	contact.hide()
	shadows.add_child(contact)
	# Compress the travel, not the clock. Leave room for the shadow on the last tile.
	var end_x := GearContact.on_grass(fracture.x+47.0,GearContact.FIELD,16.0)
	football_chips.append({"chip": fragment, "shadow": contact, "started": model.now,
		"from": fracture, "ground": ground, "travel": end_x-fracture.x})
	return fragment

func _sync_football_chips() -> void:
	for index in range(football_chips.size() - 1, -1, -1):
		var piece := football_chips[index]
		var age := model.now - float(piece.started)
		var fragment: Sprite2D = piece.chip
		var contact: Sprite2D = piece.shadow
		if age >= 850.0:
			fragment.queue_free()
			contact.queue_free()
			football_chips.remove_at(index)
			continue
		var drop := clampf(age / 330.0, 0.0, 1.0)
		var bounce := clampf((age - 330.0) / 150.0, 0.0, 1.0)
		var initial: Vector2 = piece.from
		var ground := float(piece.ground)
		var sole := GearContact.sole(GearContact.FIELD,bounce)
		var lift := (ground - initial.y - sole) * (1.0 - drop * drop) + 26.0 * drop * (1.0 - drop)
		lift += 31.0 * bounce * (1.0 - bounce)
		var travel := (37.0 * drop + 10.0 * (1.0 - pow(1.0 - bounce, 2.0))) / 47.0
		var x := initial.x + float(piece.travel) * travel
		var fade := 1.0 - smoothstep(590.0, 850.0, age)
		fragment.position = Vector2(x, ground - sole - lift)
		fragment.rotation = lerpf(0.0, 2.6, drop) + 0.52 * bounce
		fragment.modulate.a = fade
		if drop >= 1.0: fragment.z_index = 0
		contact.visible = lift < 70.0
		if contact.visible:
			_shadow_at(contact, Vector2(x - 4.0, ground - 1.0), Vector2(31, 11), lift * 2.0)
			contact.modulate.a *= 0.91 * fade

func _death(view: Dictionary) -> void:
	var actor: Node2D = view.node
	_hide_live_readouts(view)
	var fade := actor.create_tween().set_parallel(true)
	fade.tween_property(actor, "rotation", 1.15, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fade.tween_property(actor, "modulate:a", 0.0, 0.27).set_delay(0.21)
	if view.shadow != null:
		fade.tween_property(view.shadow, "modulate:a", 0.0, 0.30).set_delay(0.18)
		fade.chain().tween_callback(view.shadow.queue_free)
		fade.chain().set_parallel(false)
	fade.tween_callback(actor.queue_free)

func _drop_helmet(texture: Texture2D, kind: String, chip: bool, release: Vector2, foot: Vector2, direction: float, lethal := false, fitted_span := 0.0) -> void:
	if not chip:
		MintAudio.play_sfx("armor_break")
	var debris := MintHelmetFall.new()
	if lethal: debris.flight_layer = actors.z_index - 1
	add_child(debris)
	debris.start(texture, kind, chip, release, foot, direction, model.now, fitted_span)
	helmet_falls.append(debris)

func _mark_defeat(zombie: MintZombie) -> void:
	var burned := zombie.lethal_source in ["jalapeno", "cherry_bomb", "potato_mine", "popcorn", "friendly_explosion"]
	var view: Dictionary = peeks.get(zombie.get_instance_id(), {})
	if view.is_empty(): return
	if zombie.lethal_source in ["squash", "runner_soot"]:
		view["instant_exit"] = true
		return
	var ordinary := zombie.id == "normal" and not zombie.worker
	if burned:
		view["burned"] = true
	elif zombie.id == "imp" and zombie.lethal_source in OrdinaryExit.DIRECT_SHOTS:
		view["imp_head"] = true
	elif ordinary and zombie.lethal_source in OrdinaryExit.DIRECT_SHOTS:
		view["puppet_head_pop"] = true
	view["defeat_kind"] = zombie.id
	if zombie.worker:
		view["defeat_kind"] = "worker_grounded" if zombie.mining == "surface" else "worker"
	if zombie.lethal_source == "watermelon" and not zombie.boss and not ordinary and zombie.id != "imp":
		view["melon_drop"] = true
	view["defeat_away"] = -float(zombie.direction())
	view["defeat_at"] = model.now
	view["defeat_tint"] = _zombie_status_tint(zombie)
	view["defeat_lane"] = zombie.row

func _release_paper(release: Vector2, ground: float, direction: float) -> void:
	var fragments := MintNewspaperDebris.new()
	add_child(fragments)
	fragments.start(release, ground, model.now, direction)
	paper_debris.append(fragments)

# Readouts belong to a live target, not the captured body, gear or impact particles.
func _hide_live_readouts(view: Dictionary) -> void:
	view.meter.hide()
	if view.has("boss_hp_frame"): (view.boss_hp_frame as Sprite2D).hide()
	for tag: Sprite2D in view.get("statuses", {}).values(): tag.hide()
	if view.has("corrosion_mist"): (view.corrosion_mist as Node2D).hide()
	if view.has("stun_halo"): (view.stun_halo as Node2D).hide()
	if view.has("hypno_eyes"): (view.hypno_eyes as Node2D).hide()

func _begin_defeat(view: Dictionary) -> void:
	if view.has("stride_skin"): view.stride_skin.release()
	# A thrown imp can die between two draws. Only a visible retiring
	# actor will parent and eventually free this Node2D.
	if view.get("burned", false): view["ash"] = AshFall.new()
	_hide_live_readouts(view)
	if view.has("lead_previous"): view.lead_previous.hide()
	if view.has("thaw_blend"): view.sprite.modulate.a = 1.0
	var actor: Node2D = view.node
	var sprite: Sprite2D = view.sprite
	var rig: MintWalkerVisual = view.rig
	if not view.has("ash") and view.defeat_kind != "imp" and BracedFall.BODIES.has(view.defeat_kind):
		BracedFall.start(view)
	view["defeat_origin"] = actor.position
	if view.defeat_kind == "miner":
		view.defeat_origin.x += float(view.get("miner_inset", 0.0))
		sprite.position.x -= float(view.get("miner_inset", 0.0))
		if view.has("miner_mound"):
			_miner_dirt(view, 0.0, 0.0)
	view["defeat_sprite_y"] = sprite.position.y
	view["defeat_shadow"] = view.shadow.scale
	if view.defeat_kind == "winged": view["wing_shadow_alpha"] = view.shadow.modulate.a
	if view.has("football_skin") and view.get("melon_drop", false):
		view.football_skin.hide()
		sprite.show()
	elif view.has("football_skin") and not view.has("ash"):
		view.football_skin.begin_fall()
		view.football_skin.mesh.material = BossFinish.cel()
	if view.get("melon_drop", false):
		var track := MelonHead.new()
		if track.start(view):
			view["melon_head"] = track
			retired_enemies.append(view)
			return
		track.free()
	if rig != null:
		for part: Sprite2D in [rig.figure, rig.gear, rig.hand_item]: _flash(part, 0.0)
		if view.defeat_kind in BossFinish.SUPPORT_UNITS and rig.figure.visible:
			BossFinish.ink(rig.figure, rig.figure.texture)
		if rig.street != null and rig.street.visible:
			rig.street.material = null
			for part in rig.street.pieces: _flash(part, 0.0)
			if rig.street.puppet != null: rig.street.puppet.material = null
			if not view.has("ash") and not view.has("ordinary_head"):
				rig.street.begin_fall(bool(view.get("puppet_head_pop", false)))
				if view.defeat_kind != "worker_grounded" and (rig.gear.visible or rig.street.has_fitted_crown()):
					_drop_helmet(rig.gear.texture, rig.active_gear, false, to_local(rig.gear.global_position),
						actor.position, -view.defeat_away, true, rig.worn_gear_span())
					rig.street.release_fitted_crown()
					rig.gear.hide()
	if view.defeat_kind in BossFinish.BOSSES or view.defeat_kind in BossFinish.SUPPORT_UNITS or view.defeat_kind == "wild_dog":
		_finish_figure(sprite, 0.0)
	else: _flash(sprite, 0.0)
	if view.has("ash"):
		view.ash.start(actor, view.visual_height)
		# Retain the live silhouette. The baked running cel has a different
		# stride and hand position from the skinned mesh at the moment of impact.
		if view.has("football_skin"): view.football_skin.mesh.material = view.ash.charred
	if view.has("ordinary_head"):
		view.ordinary_head.start(actor, rig, view.visual_height, view.defeat_tint)
	retired_enemies.append(view)

func _update_retired_enemies() -> void:
	for index in range(retired_enemies.size() - 1, -1, -1):
		var view := retired_enemies[index]
		var actor: Node2D = view.node
		var shadow: Sprite2D = view.shadow
		var age := model.now - float(view.defeat_at)
		var runner: bool = view.defeat_kind in ["football", "exploder", "imp"] or (view.defeat_kind == "pole_vault" and view.has("vaulter_hold"))
		var duration := 480.0 if runner else DEFEAT_END_MS
		if view.has("imp_head"): duration = SourceCels.EXIT_MS
		if view.has("melon_head"): duration = MelonHead.END_MS
		if age >= (AshFall.END_MS if view.has("ash") else duration):
			actor.queue_free()
			shadow.queue_free()
			retired_enemies.remove_at(index)
			continue
		if view.has("ash"):
			view.ash.advance(age)
			shadow.modulate.a = 0.8 * (1.0 - smoothstep(720.0, AshFall.END_MS, age))
			continue
		if view.has("melon_head"):
			view.melon_head.advance(age)
			var settle := smoothstep(85.0, 290.0, age)
			shadow.scale = Vector2(view.defeat_shadow) * Vector2(1.0 + 0.55 * settle, 1.0)
			shadow.modulate.a = 0.88 * (1.0 - smoothstep(310.0, 540.0, age))
			continue
		if view.has("imp_head"):
			SourceCels.exit_imp(view, age)
			continue
		if view.has("ordinary_head"):
			view.ordinary_head.advance(age)
			var settle := smoothstep(94.0, 315.0, age)
			shadow.scale = Vector2(view.defeat_shadow) * Vector2(1.0 + 0.60 * settle, 1.0)
			shadow.position = view.defeat_origin + Vector2(4.0 + 4.0 * settle, 2.0)
			shadow.modulate.a = 0.90 * (1.0 - smoothstep(315.0, duration, age))
			continue
		var kind: String = view.defeat_kind
		var away: float = view.defeat_away
		var origin: Vector2 = view.defeat_origin
		var buckle := smoothstep(0.0, 118.0, age)
		var ground := smoothstep(72.0, DEFEAT_GROUND_MS, age)
		var fade := 1.0 - smoothstep(315.0, duration, age)
		if kind == "football" and view.has("football_skin") and view.football_skin.visible:
			var skin: FootballBareRig = view.football_skin
			skin.fall(age, actor, origin)
			actor.modulate.a = fade
			shadow.position = origin + Vector2(skin.position.x + 42.0 * away * ground, 2.0)
			shadow.scale = Vector2(view.defeat_shadow) * Vector2(1.0 + 0.8 * ground, 1.0)
			shadow.modulate.a = 0.86 * fade
			continue
		if runner:
			# Roll back around the trailing sole, then settle onto the shoulder.
			var figure: Sprite2D = view.sprite
			var size := figure.texture.get_size() * figure.scale
			var heel := figure.position.x + size.x * 0.39
			var turn := 0.16 * buckle + 1.47 * smoothstep(73.0, 303.0, age)
			var settle := smoothstep(220.0,320.0,age)
			var seat := Vector2(heel,0.0)
			var slide := Vector2(-size.y * 0.34, size.x * 0.085) * settle
			actor.rotation = turn
			actor.position = origin + seat - seat.rotated(turn) + slide
			if view.defeat_lane == 0:
				actor.position.y += 13.0 * sin(PI * smoothstep(0.0,263.0,age))
			actor.modulate.a = fade
			shadow.position = origin + Vector2(figure.position.x + size.y * 0.42 * ground,2)
			shadow.scale = Vector2(view.defeat_shadow) * Vector2(1.0+0.83*ground,1.0)
			shadow.modulate.a = 0.86*fade
			continue
		if view.rig != null and view.rig.street != null and view.rig.street.falling():
			view.rig.street.fall(age)
			actor.modulate.a = fade
			shadow.scale = Vector2(view.defeat_shadow) * Vector2(1.0 + ground, 1.0)
			shadow.position = origin + Vector2(4.0 + 6.0 * ground, 2.0)
			shadow.modulate.a = fade * 0.90
			continue
		if view.has("braced"):
			BracedFall.paint(view, age)
		else:
			var turn := away * lerpf(0.12 * buckle, 0.86, ground)
			actor.position = origin + Vector2(away * (7.0 * buckle + 12.0 * ground), -sin(absf(turn)) * 14.0)
			actor.rotation = turn
			if kind in ["writer", "dancer", "newspaper"]:
				_paint_defeat(view, kind, age, ground, origin, away)
		if kind == "miner":
			var miner: Sprite2D = view.sprite
			var pose := MintBossStoryArt.miner_rest(0 if age < 100.0 else (1 if age < 240.0 else 2))
			var zoom := _miner_zoom(origin, pose)
			actor.position = origin + Vector2(-7.0 * ground, 0.0)
			actor.rotation = -0.076 * (1.0 - ground) + 0.05 * sin(PI * smoothstep(240.0, 365.0, age))
			miner.texture = pose.texture
			miner.scale = Vector2.ONE * zoom
			miner.position = (miner.texture.get_size() * 0.5 - Vector2(pose.origin)) * zoom
			miner.self_modulate = Color.WHITE
			miner.modulate = view.defeat_tint
			_finish_figure(miner, 0.0)
		if kind == "winged":
			var sprite: Sprite2D = view.sprite
			var air := float(view.get("wing_lift", 0.0))
			var drift := air * (1.0 - smoothstep(0.0, 175.0, age))
			if age < 65.0:
				sprite.position.y = float(view.defeat_sprite_y) + air - drift
			else:
				var landing: Dictionary = MintWingedArt.doorstep()[1] if age < 170.0 else MintWingedArt.grounded(age >= 287.0)
				var span := float(view.visual_height) / float(landing.span)
				sprite.texture = landing.texture
				sprite.scale = Vector2.ONE * span
				sprite.position = (sprite.texture.get_size() * 0.5 - Vector2(landing.origin)) * span
				sprite.position.y -= drift
				sprite.rotation = 0.0
				sprite.self_modulate = Color.WHITE
				sprite.modulate = view.defeat_tint
			var dip := sin(PI * smoothstep(170.0, 286.0, age))
			actor.rotation = away * (0.12 * buckle * (1.0 - ground) - 0.069 * dip)
			actor.position.y = origin.y + 3.0 * dip
		actor.modulate.a = fade
		shadow.scale = Vector2(view.defeat_shadow) * Vector2(1.0 + 0.49 * ground, 1.0 - 0.12 * ground)
		shadow.position = Vector2(actor.position.x + 4.0, origin.y + 2.0)
		shadow.modulate.a = fade * lerpf(float(view.get("wing_shadow_alpha", 0.94)), 0.82, ground)

func _paint_defeat(view: Dictionary, kind: String, age: float, ground: float, origin: Vector2, away: float) -> void:
	var actor: Node2D = view.node
	var sprite: Sprite2D = view.sprite
	var settled := age >= 166.0
	if age < 45.0:
		actor.rotation *= 0.68
		return
	var rig: MintWalkerVisual = view.rig
	if rig != null and rig.visible:
		if kind == "newspaper" and rig.hand_item.texture != null:
			_release_paper(to_local(rig.hand_item.global_position), origin.y, -away)
		rig.hide()
	sprite.show()
	var pose: Texture2D
	var feet: Vector2
	var scale_factor: float
	if kind == "newspaper":
		var reader := MintFittedWalkerArt.frames("reader_rest")[0 if age < 147.0 else (1 if age < 261.0 else 2)]
		pose = reader.texture
		feet = reader.origin
		scale_factor = float(view.visual_height) / float(reader.span)
	else:
		var stage := 2 if settled else 1
		var startled := MintBossStoryArt.writer_reaction(stage) if kind == "writer" else MintFittedWalkerArt.frames("disco_finale")[stage]
		pose = startled.texture
		feet = startled.origin
		scale_factor = float(view.visual_height) / float(startled.span)
	sprite.texture = pose
	if kind == "newspaper": BossFinish.ink(sprite, pose)
	sprite.scale = Vector2.ONE * scale_factor
	sprite.rotation = 0.0
	sprite.position = (pose.get_size() * 0.5 - feet) * scale_factor
	sprite.self_modulate = Color.WHITE
	sprite.modulate = view.defeat_tint
	actor.position = origin + Vector2(away * (9.0 + 8.0 * ground), 0)
	actor.rotation = away * 0.028 * (1.0 - ground)
	if kind == "dancer":
		var dip := sin(PI * smoothstep(166.0, 307.0, age))
		actor.position = origin + Vector2(away * (5.0 + 8.0 * ground), 3.0 * dip)
		actor.rotation = -0.064 * dip if settled else 0.105 * smoothstep(45.0, 146.0, age)
	if kind == "writer":
		var fall := smoothstep(50.0, 166.0, age)
		var bounce := sin(PI * smoothstep(166.0, 296.0, age))
		actor.position.x = origin.x + away * (5.0 + 14.0 * fall)
		actor.rotation = away * (0.16 * fall if not settled else -0.054 * bounce)
		actor.position.y += 4.0 * bounce if settled else 6.0 * fall

func _shield_bar(view: Dictionary, plant: MintPlant) -> void:
	var meter: ProgressBar = view.get("shield_meter")
	if plant.shield <= 0.0:
		if meter != null: meter.visible = false
		return
	if meter == null:
		meter = LawnMeter.new()
		meter.set_kind(LawnMeter.Kind.SHIELD)
		view.node.add_child(meter)
		view["shield_meter"] = meter
	# Keep HP & shield meters ordered above any Pumpkin overlay while preserving lane y-sort.
	if view.meter.get_index() < view.node.get_child_count() - 2:
		view.node.move_child(view.meter, view.node.get_child_count() - 1)
	if meter.get_index() < view.node.get_child_count() - 1:
		view.node.move_child(meter, view.node.get_child_count() - 1)
	var denom := maxf(1.0, maxf(plant.shield, plant.shield_max))
	meter.value = clampf(plant.shield / denom, 0.0, 1.0)
	meter.position.y = view.meter.position.y + view.meter.size.y + 0.5 if view.meter.visible else 2.0
	meter.visible = true

func _on_shroom_evolved(p: MintPlant, stage: int) -> void:
	plant_lifecycle.play("placed", p, model.now)
	var view: Dictionary = peeks.get(p.get_instance_id(), {})
	if not view.is_empty():
		view["shroom_evolve_at"] = model.now
	var base := projection.point(Vector2(p.bounds.get_center().x, p.bounds.end.y - 28.0))
	var cloud := _trimmed(EFFECTS + "fume_cloud")
	var count := 6 + stage
	var tint := Color("#ffd97a") if stage >= 4 else Color("#d2a6ff")
	for i in count:
		var puff := Sprite2D.new()
		puff.texture = cloud
		puff.z_index = 96
		puff.position = base
		var angle := TAU * float(i) / float(count)
		var dest := base + Vector2.from_angle(angle) * Vector2(36.0, 26.0)
		var start_s := Vector2.ONE * (14.0 / maxf(1.0, cloud.get_width()))
		var end_s := Vector2.ONE * (34.0 / maxf(1.0, cloud.get_width()))
		puff.scale = start_s
		puff.modulate = Color(tint.r, tint.g, tint.b, 0.88)
		add_child(puff)
		var tw := _board_tween(puff).set_parallel()
		tw.tween_property(puff, "position", dest, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(puff, "scale", end_s, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(puff, "modulate:a", 0.0, 0.24).set_delay(0.12)
		tw.chain().tween_callback(puff.queue_free)

func _on_shroom_fume(p: MintPlant, stage: int, range_px: float, area: Rect2) -> void:
	var cloud := _trimmed(EFFECTS + "fume_cloud")
	var cw := maxf(1.0, cloud.get_width())
	if stage == 3:
		var nozzle := projection.point(Vector2(p.bounds.end.x + 14.0, p.bounds.position.y + 20.0))
		var travel := maxf(80.0, range_px * projection.stretch.x - 18.0)
		var count := clampi(roundi(range_px / 48.0), 8, 16)
		for i in count:
			var frac := float(i + 1) / float(count)
			var puff := Sprite2D.new()
			puff.texture = cloud
			puff.z_index = 84
			puff.position = nozzle + Vector2(0.0, sin(float(i) * 1.8) * 4.5)
			puff.rotation = float(i) * 0.42
			var s0 := Vector2.ONE * (26.0 / cw)
			var s1 := Vector2.ONE * (lerpf(52.0, 82.0, frac) / cw)
			puff.scale = s0
			puff.modulate = Color(0.84, 0.52, 1.0, 0.88)
			add_child(puff)
			var dur := 0.36 + frac * 0.16
			var delay := float(i) * (0.14 / float(count))
			var dest := nozzle + Vector2(travel * frac, sin(float(i) * 2.1) * (11.0 + frac * 9.0) - 2.0)
			var tw := _board_tween(puff).set_parallel()
			tw.tween_property(puff, "position", dest, dur).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(puff, "scale", s1, dur).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(puff, "modulate:a", 0.0, dur * 0.50).set_delay(delay + dur * 0.50)
			tw.chain().tween_callback(puff.queue_free)
	else:
		var origin := projection.point(Vector2(p.bounds.get_center().x, p.bounds.get_center().y - 6.0))
		var rx := maxf(90.0, area.size.x * 0.5 * projection.stretch.x)
		var ry := maxf(72.0, area.size.y * 0.5 * projection.stretch.y)
		for ring in 2:
			var count := 8 if ring == 0 else 10
			var r_scale := 0.54 if ring == 0 else 0.92
			for i in count:
				var angle := TAU * (float(i) + (0.5 if ring == 1 else 0.0)) / float(count)
				var puff := Sprite2D.new()
				puff.texture = cloud
				puff.z_index = 85
				puff.position = origin + Vector2.from_angle(angle) * (20.0 + float(ring) * 8.0)
				puff.rotation = angle
				var s0 := Vector2.ONE * (28.0 / cw)
				var s1 := Vector2.ONE * ((68.0 if ring == 0 else 86.0) / cw)
				puff.scale = s0
				puff.modulate = Color(0.76, 0.40, 0.98, 0.88 if ring == 0 else 0.78)
				add_child(puff)
				var dest := origin + Vector2(cos(angle) * rx * r_scale, sin(angle) * ry * r_scale)
				var dur := 0.36 if ring == 0 else 0.46
				var tw := _board_tween(puff).set_parallel()
				tw.tween_property(puff, "position", dest, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tw.tween_property(puff, "scale", s1, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(puff, "modulate:a", 0.0, dur * 0.52).set_delay(dur * 0.48)
				tw.chain().tween_callback(puff.queue_free)

func _on_zombie_hypnotized(z: MintZombie) -> void:
	var bounds := z.bounds(model.lawn)
	var center := projection.point(Vector2(bounds.get_center().x, bounds.position.y + bounds.size.y * 0.28))
	var cloud := _trimmed(EFFECTS + "fume_cloud")
	var cw := maxf(1.0, cloud.get_width())
	for i in 8:
		var puff := Sprite2D.new()
		puff.texture = cloud
		puff.z_index = 128
		puff.position = center
		var angle := TAU * float(i) / 8.0
		var dest := center + Vector2.from_angle(angle) * Vector2(36.0, 28.0)
		puff.scale = Vector2.ONE * (18.0 / cw)
		puff.modulate = Color(0.88, 0.42, 1.0, 0.92)
		add_child(puff)
		var tw := _board_tween(puff).set_parallel()
		tw.tween_property(puff, "position", dest, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(puff, "scale", Vector2.ONE * (42.0 / cw), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(puff, "modulate:a", 0.0, 0.25).set_delay(0.20)
		tw.chain().tween_callback(puff.queue_free)

func _hypno_plant_aura(view: Dictionary, p: MintPlant) -> void:
	var active := p.id == "coffee_shroom" and model.run.has_passive("hypno_shroom") and p.health > 0.0
	var aura: Node2D = view.get("hypno_aura")
	if not active:
		if aura != null: aura.hide()
		return
	if aura == null:
		aura = Node2D.new()
		aura.z_index = -1
		aura.draw.connect(_draw_hypno_plant_aura.bind(aura))
		view.node.add_child(aura)
		view.node.move_child(aura, 0)
		view["hypno_aura"] = aura
	aura.set_meta("phase", model.now * 0.005 + float(p.cell.x * 1.1 + p.cell.y * 0.7))
	aura.show()
	aura.queue_redraw()

func _draw_hypno_plant_aura(canvas: Node2D) -> void:
	var ph := float(canvas.get_meta("phase", 0.0))
	var pulse := 0.5 + 0.5 * sin(ph)
	canvas.draw_set_transform(Vector2(0.0, -3.0), 0.0, Vector2(1.0, 0.34))
	canvas.draw_circle(Vector2.ZERO, 24.0 + pulse * 4.0, Color(0.76, 0.32, 1.0, 0.22 + 0.14 * pulse), true, -1.0, true)
	canvas.draw_arc(Vector2.ZERO, 23.0 + pulse * 3.5, 0.0, TAU, 28, Color(0.92, 0.62, 1.0, 0.58 + 0.24 * pulse), 2.2, true)
	canvas.draw_set_transform(Vector2.ZERO)

func _sync_latte_heal_fx(view: Dictionary, p: MintPlant) -> void:
	var seen := float(view.get("latte_fx_seen", -INF))
	if p.latte_heal_fx_at <= seen: return
	view["latte_fx_seen"] = p.latte_heal_fx_at
	var mote := Node2D.new()
	mote.z_index = 18
	mote.position = Vector2(randf_range(-12.0, 12.0), -26.0)
	mote.draw.connect(_draw_latte_mote.bind(mote))
	view.node.add_child(mote)
	mote.queue_redraw()
	var tw := _board_tween(mote).set_parallel()
	tw.tween_property(mote, "position:y", -52.0, 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(mote, "modulate:a", 0.0, 0.34).set_delay(0.38)
	tw.chain().tween_callback(mote.queue_free)

func _draw_latte_mote(canvas: Node2D) -> void:
	# Soft warm cream-green healing cross/heart droplet
	canvas.draw_circle(Vector2.ZERO, 6.2, Color(0.98, 0.88, 0.70, 0.42), true, -1.0, true)
	canvas.draw_rect(Rect2(-1.6, -4.4, 3.2, 8.8), Color("#d8ffaa"), true)
	canvas.draw_rect(Rect2(-4.4, -1.6, 8.8, 3.2), Color("#d8ffaa"), true)

func _play_local_quake_fx(ground: Vector2, duration_ms: float = 420.0) -> void:
	var center := projection.point(ground)
	var fx := Node2D.new()
	fx.z_index = 6
	fx.position = center
	add_child(fx)

	var tile_px: Vector2 = model.lawn.tile_size * projection.stretch
	var tex_sz := LOCAL_QUAKE_FISSURE.get_size()
	var target_w := tile_px.x * 3.35
	var target_h := target_w * (tex_sz.y / maxf(1.0, tex_sz.x))
	var base_scale := Vector2(target_w / maxf(1.0, tex_sz.x), target_h / maxf(1.0, tex_sz.y))
	if randf() < 0.5:
		base_scale.x = -base_scale.x

	var crack := Sprite2D.new()
	crack.texture = LOCAL_QUAKE_FISSURE
	crack.centered = true
	crack.position = Vector2(0.0, -14.0)
	crack.scale = base_scale * 0.45
	fx.add_child(crack)

	# Sync crack lifetime tightly to Squash's ground-stay: opens instantly under Squash, disappears together with Squash!
	var dur_sec := clampf(duration_ms / 1000.0, 0.35, 0.90)
	var open_sec := dur_sec * 0.18
	var hold_sec := dur_sec * 0.28
	var fade_sec := dur_sec * 0.58
	var tw := _board_tween(fx)
	tw.tween_property(crack, "scale", base_scale * 1.03, open_sec).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(crack, "scale", base_scale, hold_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(crack, "modulate:a", 0.0, fade_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(fx.queue_free)

	# Asymmetric flying dirt/rock shards bursting irregularly out of the cracked epicenter
	var debris := Node2D.new()
	debris.z_index = 9
	debris.position = center
	add_child(debris)
	var clod_specs := [
		Vector4(-98.0, -24.0, 38.0, 1.15),
		Vector4(-58.0, 34.0, 44.0, 0.92),
		Vector4(-124.0, 14.0, 30.0, 0.80),
		Vector4(92.0, -28.0, 42.0, 1.10),
		Vector4(120.0, 18.0, 34.0, 0.88),
		Vector4(52.0, 40.0, 46.0, 0.96),
		Vector4(-24.0, -38.0, 50.0, 0.84),
		Vector4(34.0, -34.0, 40.0, 0.78),
	]
	for i in clod_specs.size():
		var spec: Vector4 = clod_specs[i]
		var clod := Node2D.new()
		clod.position = Vector2(spec.x * 0.16, spec.y * 0.16)
		clod.set_meta("sz", 6.2 * spec.w)
		clod.set_meta("seed", i * 17 + 5)
		clod.draw.connect(_draw_quake_clod.bind(clod))
		debris.add_child(clod)
		clod.queue_redraw()
		var land := Vector2(spec.x, spec.y) * (tile_px.x / 92.0)
		var peak := Vector2(land.x * 0.55, land.y * 0.45 - spec.z)
		var dur := dur_sec * (0.72 + float(i % 3) * 0.08)
		var ctw := _board_tween(clod)
		ctw.tween_property(clod, "position", peak, dur * 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ctw.parallel().tween_property(clod, "rotation", (-2.6 if spec.x < 0.0 else 2.8), dur)
		ctw.tween_property(clod, "position", land, dur * 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		ctw.tween_property(clod, "modulate:a", 0.0, 0.14)
	var dtw := _board_tween(debris)
	dtw.tween_interval(dur_sec * 1.15)
	dtw.tween_callback(debris.queue_free)

func _draw_quake_clod(canvas: Node2D) -> void:
	var sz := float(canvas.get_meta("sz", 6.5))
	var s := int(canvas.get_meta("seed", 7))
	var pts := PackedVector2Array([
		Vector2(-sz * 0.95, -sz * 0.25),
		Vector2(-sz * 0.30, -sz * 0.82),
		Vector2(sz * 0.68, -sz * 0.55),
		Vector2(sz * 0.98, sz * 0.22),
		Vector2(sz * 0.18, sz * 0.78),
		Vector2(-sz * 0.72, sz * 0.58),
	])
	if s % 2 == 0:
		for i in pts.size():
			pts[i] = Vector2(-pts[i].x, pts[i].y * 0.88)
	var outline := PackedVector2Array()
	for p in pts:
		outline.append(p * 1.20)
	canvas.draw_colored_polygon(outline, Color("#2b1709"))
	canvas.draw_colored_polygon(pts, Color("#734925"))
	var top := PackedVector2Array([pts[0], pts[1], pts[2], Vector2.ZERO])
	canvas.draw_colored_polygon(top, Color("#b88547"))

func _sync_stun_halo(view: Dictionary, z: MintZombie, body: Rect2, active: bool, has_butter: bool) -> void:
	var halo: Node2D = view.get("stun_halo")
	if not active:
		if halo != null: halo.hide()
		return
	if halo == null:
		halo = Node2D.new()
		halo.z_index = 15
		halo.draw.connect(_draw_stun_halo.bind(halo))
		view.node.add_child(halo)
		view["stun_halo"] = halo
	var crown := _status_crown(view, z, body)
	var extra_y := -24.0 if has_butter else (-18.0 if z.id == "conehead" else -10.0)
	halo.position = crown + Vector2(0.0, extra_y)
	halo.set_meta("clock", model.now * 0.0065 + float(z.get_instance_id() % 17) * 0.9)
	halo.show()
	halo.queue_redraw()

func _draw_stun_halo(canvas: Node2D) -> void:
	var clk := float(canvas.get_meta("clock", 0.0))
	var rx := 18.0
	var ry := 6.8
	# Twin golden dizzy orbit rings above head
	var ring_a := PackedVector2Array()
	var ring_b := PackedVector2Array()
	for i in 25:
		var ang := float(i) * TAU / 24.0
		ring_a.append(Vector2(cos(ang) * rx, sin(ang) * ry))
		ring_b.append(Vector2(cos(ang + 0.4) * (rx * 0.72), sin(ang + 0.4) * (ry * 0.72) - 3.0))
	canvas.draw_polyline(ring_a, Color("#5a2d08"), 3.0, true)
	canvas.draw_polyline(ring_a, Color("#ffe364"), 1.6, true)
	canvas.draw_polyline(ring_b, Color(1.0, 0.93, 0.56, 0.72), 1.2, true)
	# 3 orbiting golden 4-point cartoon stun stars!
	for s in 3:
		var a := clk + float(s) * TAU / 3.0
		var pt := Vector2(cos(a) * rx, sin(a) * ry - 1.5)
		var sc := lerpf(0.76, 1.18, 0.5 + 0.5 * sin(a))
		var r_out := 5.4 * sc
		var r_in := 2.0 * sc
		var star := PackedVector2Array()
		for k in 8:
			var sa := float(k) * PI * 0.25 + clk * 0.4
			var rr := r_out if k % 2 == 0 else r_in
			star.append(pt + Vector2(cos(sa), sin(sa)) * rr)
		canvas.draw_colored_polygon(star, Color("#fff27a"))
		star.append(star[0])
		canvas.draw_polyline(star, Color("#522606"), 1.25, true)

func _sync_corrosion_mist(view: Dictionary, z: MintZombie, body: Rect2, active: bool) -> void:
	var mist: Node2D = view.get("corrosion_mist")
	if not active:
		if mist != null: mist.hide()
		return
	if mist == null:
		mist = Node2D.new()
		mist.z_index = 12
		mist.draw.connect(_draw_corrosion_mist.bind(mist))
		view.node.add_child(mist)
		view["corrosion_mist"] = mist
	var remaining := clampf((z.corrosion_until - model.now) / 350.0, 0.0, 1.0)
	mist.set_meta("body", body)
	mist.set_meta("fade", remaining)
	mist.set_meta("clock", model.now * 0.0032 + float(z.get_instance_id() % 19) * 0.8)
	mist.show()
	mist.queue_redraw()

func _draw_corrosion_mist(canvas: Node2D) -> void:
	var body: Rect2 = canvas.get_meta("body", Rect2(-24, -72, 48, 72))
	var fade := float(canvas.get_meta("fade", 1.0))
	var clk := float(canvas.get_meta("clock", 0.0))
	var cloud := _trimmed(EFFECTS + "fume_cloud")
	var center := Vector2(body.get_center().x, body.position.y + body.size.y * 0.56)
	var rx := clampf(body.size.x * 0.34, 15.0, 34.0)
	var ry := clampf(body.size.y * 0.26, 16.0, 36.0)
	# Swirling translucent purple mist clouds clinging visibly across the zombie body
	for i in 6:
		var ang := clk * (1.05 if i % 2 == 0 else -0.84) + float(i) * TAU / 6.0
		var orbit := 0.55 if i < 2 else 0.96
		var pos := center + Vector2(cos(ang) * rx * orbit, sin(ang) * ry * orbit)
		var span := lerpf(36.0, 50.0, 0.5 + 0.5 * sin(clk * 1.8 + float(i)))
		var sz := cloud.get_size() * (span / maxf(1.0, cloud.get_width()))
		var alpha := (0.58 + 0.18 * sin(clk * 2.1 + float(i) * 1.4)) * fade
		canvas.draw_texture_rect(cloud, Rect2(pos - sz * 0.5, sz), false, Color(0.76, 0.24, 1.0, alpha))
	# Floating luminous violet spore specks rising through the mist
	for k in 6:
		var ph := fposmod(clk * 0.45 + float(k) * 0.17, 1.0)
		var mx := center.x + sin(ph * TAU + float(k) * 1.9) * (rx * 0.95)
		var my := body.end.y - 8.0 - ph * (body.size.y * 0.78)
		var ma := sin(ph * PI) * 0.95 * fade
		canvas.draw_circle(Vector2(mx, my), 4.6, Color(0.68, 0.18, 0.98, ma * 0.42), true, -1.0, true)
		canvas.draw_circle(Vector2(mx, my), 2.5, Color(0.95, 0.74, 1.0, ma), true, -1.0, true)

func _sync_hypno_eyes(view: Dictionary, z: MintZombie, body: Rect2, active: bool) -> void:
	var eyes: Node2D = view.get("hypno_eyes")
	if not active:
		if eyes != null: eyes.hide()
		return
	if eyes == null:
		eyes = Node2D.new()
		eyes.z_index = 14
		eyes.draw.connect(_draw_hypno_eyes.bind(eyes))
		view.node.add_child(eyes)
		view["hypno_eyes"] = eyes
	var walker: MintWalkerVisual = view.rig
	if walker != null and walker.visible and walker.street != null and walker.street.visible and walker.street.puppet != null:
		# Track the puppet rig's actual animated head bone directly (works for normal/conehead/buckethead/worker)
		var p: MintWalkerPuppetRig = walker.street.puppet
		var xform: Transform2D = walker.transform * walker.street.transform * p.transform * p.rig_root.transform * p.spine.transform * p.head_bone.transform
		var p_far: Vector2 = xform * Vector2(38.0 - 156.0, 138.0 - 212.0)
		var p_near: Vector2 = xform * Vector2(144.0 - 156.0, 131.0 - 212.0)
		var sc: float = xform.x.length()
		var mid := (p_far + p_near) * 0.5
		eyes.position = mid
		eyes.set_meta("custom_eyes", [
			{"pos": p_far - mid, "r": clampf(25.0 * sc, 4.0, 8.0)},
			{"pos": p_near - mid, "r": clampf(33.0 * sc, 5.0, 9.5)},
		])
	else:
		var facing := float(z.direction())
		var face_uv := Vector2(0.62, 0.22)
		var eye_sep := 13.0
		var eye_r := 4.8
		match z.id:
			"newspaper":
				face_uv = Vector2(0.64, 0.32)
				eye_sep = 12.0
				eye_r = 4.6
			"football":
				face_uv = Vector2(0.635, 0.34)
				eye_sep = 12.5
				eye_r = 4.8
			"imp":
				face_uv = Vector2(0.52, 0.35)
				eye_sep = 10.5
				eye_r = 4.4
			"pole_vault":
				face_uv = Vector2(0.46, 0.215)
				eye_sep = 14.5
				eye_r = 5.4
			"backup_dancer":
				face_uv = Vector2(0.58, 0.29)
				eye_sep = 12.0
				eye_r = 4.6
			"wild_dog":
				face_uv = Vector2(0.74, 0.43)
				eye_sep = 9.8
				eye_r = 3.6
		var u := face_uv.x if facing > 0.0 else (1.0 - face_uv.x)
		eyes.position = body.position + Vector2(body.size.x * u, body.size.y * face_uv.y)
		eyes.set_meta("custom_eyes", [
			{"pos": Vector2(-0.48 * eye_sep, 0.4), "r": eye_r * 0.94},
			{"pos": Vector2(0.52 * eye_sep, -0.4), "r": eye_r * 1.04},
		])
	eyes.set_meta("spin", model.now * 0.011)
	eyes.show()
	eyes.queue_redraw()

func _draw_hypno_eyes(canvas: Node2D) -> void:
	var eye_list: Array = canvas.get_meta("custom_eyes", [])
	var spin := float(canvas.get_meta("spin", 0.0))
	for side_idx in eye_list.size():
		var spec: Dictionary = eye_list[side_idx]
		var center: Vector2 = spec.pos
		var r := float(spec.r)
		# Dark violet socket rim + glowing pale-lavender hypnotic eyeball
		canvas.draw_circle(center, r + 1.1, Color("#2c0945"), true, -1.0, true)
		canvas.draw_circle(center, r, Color("#faf0ff"), true, -1.0, true)
		# Rotating 2.25-turn hypnotic spiral coil inside each eye
		var dir_sign := 1.0 if side_idx == 0 else -1.0
		var pts := PackedVector2Array()
		var steps := 26
		for k in steps:
			var frac := float(k) / float(steps - 1)
			var ang := spin * dir_sign + frac * TAU * 2.25
			var rr := frac * (r - 0.55)
			pts.append(center + Vector2(cos(ang), sin(ang)) * rr)
		canvas.draw_polyline(pts, Color("#7e12cc"), maxf(1.35, r * 0.28), true)
		canvas.draw_circle(center, maxf(1.1, r * 0.24), Color("#e522c4"), true, -1.0, true)

func _pumpkin(view: Dictionary, plant: MintPlant) -> void:
	var shell: MintPlantCombatArt.PumpkinShell = view.overlay
	var active_pumpkin := plant.has_pumpkin_shell and plant.shield > 0.0
	if shell == null and not active_pumpkin: return
	if shell == null:
		shell = MintPlantCombatArt.PumpkinShell.new()
		view.node.add_child(shell)
		view.overlay = shell
	var last := bool(view.get("last_pumpkin", active_pumpkin))
	view["last_pumpkin"] = active_pumpkin
	if active_pumpkin:
		var fraction := clampf(plant.shield / maxf(plant.shield, plant.shield_max), 0.0, 1.0)
		var wear := MintPlantCombatArt.stage(fraction)
		if shell.region_enabled: shell.region_enabled = false
		shell.texture = MintPlantCombatArt.pumpkin_pose(wear)
		var fit := MintPlantCombatArt.PumpkinShell.WIDTH / shell.texture.get_width()
		shell.scale = Vector2.ONE * fit
		shell.position = Vector2(0.0, 4.0 - shell.texture.get_height() * fit * 0.5)
		shell.rotation = 0.0
		shell.modulate.a = 1.0
		_flash(shell, 0.24 if model.now < plant.hit_until else 0.0)
		if plant.immortality_used: _revival_finish(shell, view)
		shell.show()
		return
	if last:
		view["shell_break_at"] = model.now
		shell.texture = MintPlantCombatArt.pumpkin_pose(0)
	var breaking := clampf((model.now - float(view.get("shell_break_at", -INF))) / MintPlantCombatArt.PumpkinShell.BREAK_MS, 0.0, 1.0)
	if breaking >= 1.0:
		shell.hide()
		return
	# The same overlay keeps its root, meter order and release deadline.
	_flash(shell, 0.0)
	if plant.immortality_used: _revival_finish(shell, view)
	shell.split(breaking)

func _plant_look(plant: MintPlant) -> String:
	if plant.id == "chomper":
		if plant.has_bonus("double_chomper", model.run): return "chomper_double"
		if plant.front_ate_plant and plant.art == "chomper_full": return "chomper_full_plant"
	return MintSeedLooks.portrait(plant.id, model.run) if plant.id in ["jalapeno", "wallnut", "sunflower"] else plant.art

func _tall_wallnut_wear(portrait: String, wear: int) -> Texture2D:
	var key := PLANTS + portrait + "_wear_%d" % wear
	if ResourceLoader.exists(key + ".png"): return sprite_asset(key)
	return sprite_asset(PLANTS + portrait)

func _writer_cut(plant: MintPlant, commit_time: float) -> void:
	var view: Dictionary = peeks.get(plant.get_instance_id(), {})
	var space := writer_effects.global_transform.affine_inverse()
	var pattern := plant.cell.y * model.lawn.shape.x + plant.cell.x
	if not view.is_empty():
		var portrait: Sprite2D = view.sprite
		writer_effects.shatter(portrait.texture, space * portrait.global_transform, commit_time, pattern)
		var pumpkin: Sprite2D = view.overlay
		if plant.shield > 0.0 and pumpkin != null and pumpkin.visible:
			writer_effects.shatter(pumpkin.texture, space * pumpkin.global_transform, commit_time, pattern + 45)
	else:
		var key := _plant_look(plant)
		var texture := _trimmed(PLANTS + key)
		var extent := plant_extent(plant.id, key)
		var ratio := minf(extent.x / texture.get_width(), extent.y / texture.get_height())
		var center := projection.point(Vector2(plant.bounds.get_center().x, plant.bounds.end.y + 3)) - Vector2(0, texture.get_height() * ratio * 0.5)
		var pose := Transform2D(0.0, Vector2.ONE * ratio, 0.0, center)
		writer_effects.shatter(texture, pose, commit_time, pattern)

func _status_spread(family: String, source: Vector2, recipient_id: int) -> void:
	projectile_fx.relay(family, projection.point(source), recipient_id, model.now)

func _projectile_contact(kind: String, element: String, location: Vector2, flight: Vector2, small: bool) -> void:
	projectile_fx.contact(kind, element, projection.point(location), flight * projection.stretch, model.now, small)

func _dancer(view: Dictionary, z: MintZombie, span: float, height: float, frozen: bool, glow: float,
		approach: float, contact: bool) -> void:
	var sprite: Sprite2D = view.sprite
	var lead := z.id == "dancer"
	var beat := float(view.distance) / (LEAD_BEAT_DISTANCE if lead else 16.0)
	var cue := float(dance_cues.get(z.get_instance_id(), 0.0)) - model.now
	# A summon or bite can expire while frozen. Hold the actual painted pose,
	# never restart an action or change the formation's resummon deadline.
	var held := frozen and view.has("dance_pose")
	# During a resummon show the original raised arm, except on the
	# confirmed mouthful itself. The rest of the cue keeps playing.
	var summoning := not frozen and cue > 0.0 and not contact
	var eating := not frozen and not summoning and (z.attacking or contact or is_finite(approach))
	var posed := held or eating or summoning
	var frame: int = 3 if posed else MintWalkerVisual.STEP_ORDER[floori(beat) % 4]
	var pose := MintFittedWalkerArt.frames(z.portrait())[frame] if lead else MintFittedWalkerArt.crew_walk(frame)
	if eating:
		var first := BiteClock.first(z) or is_finite(approach)
		var remaining := approach if is_finite(approach) else BiteClock.remaining(z, model.now)
		var meal_phase := clampf(1.0 - remaining / 690.0, 0.0, 1.0) if first else BiteClock.phase(z, model.now)
		pose = DanceMeal.pose(lead, meal_phase, (z.visual_bite_count % 2 if first and not contact else BiteClock.hand(z)), first, contact)
		if contact and z.visual_bite_at == model.now: view["bite_pose_at"] = model.now
	var tilt := 0.0
	var shift := Vector2(0, -height)
	if held:
		pose = view.dance_pose
	elif not posed:
		if not lead or z.hit_until <= model.now: view.walk_pitch = LEAD_BEAT_DISTANCE if lead else 16.0
	if not frozen:
		if summoning:
			tilt = -0.052 * sin(PI * cue / (620.0 if lead else 560.0))
		if lead and z.hit_until > model.now and not eating:
			pose = MintFittedWalkerArt.frames("disco_finale")[1]
			tilt = 0.09 * smoothstep(0.0, float(model.t.HIT_FLASH_DURATION), z.hit_until - model.now)
	var tint := Color.WHITE
	# Hand an expired gesture back to the actual moving cel using the lead's
	# existing short blend. A new bite, strike or freeze takes priority.
	var thaw := not frozen and not posed and view.has("held_gesture")
	if view.has("thaw_blend") and (posed or glow > 0.0 or frozen):
		view.lead_previous.hide()
		view.erase("thaw_blend")
	# The continuous rig needs a blend only when returning from a gesture.
	# Blending the obsolete walking cel would draw a second pair of legs.
	var walking: bool = view.walk_pitch > 0.0 and not thaw and not view.has("thaw_blend")
	if eating or held or (walking and not view.has("dance_pose") and not view.get("lead_blending",false)):
		if view.has("lead_previous"): view.lead_previous.hide()
	elif lead or thaw or view.has("thaw_blend"):
		tint.a = _lead_transition(view, pose.texture, tint, glow, thaw)
		view["lead_blending"] = walking and tint.a < 1.0
	if lead:
		if z.attacking and z.blocked != null:
			var gap: float = view.node.position.x - projection.point(z.blocked.bounds.get_center()).x
			shift.x += clampf(44.0 - gap, 0.0, 21.0)
	else:
		# The dancer in the row behind the lead loses its foot meter behind the afro.
		if not view.has("upper_dancer"):
			view["upper_dancer"] = model.zombies.any(func(other: MintZombie) -> bool:
				return other.id == "dancer" and other.followers.get("up") == z)
		var stagger := -16.0 if view.upper_dancer and not posed else 0.0
		shift.x += stagger
		view.shadow.position.x += stagger
		var mark := Vector2(-LawnMeter.HALF_WIDTH + stagger, -span - 9.0 if view.upper_dancer else 2.0)
		if view.upper_dancer and view.node.position.y + mark.y < 86.0:
			# A full-height crew member in row one has no room for an
			# overhead bar. Use the open side beside its hat, not the HUD.
			mark.y = 86.0 - view.node.position.y
			mark.x = 42.0 + stagger
			if view.node.position.x + mark.x + view.meter.size.x > 997.0:
				mark.x = -76.0 + stagger
		view.meter.position = mark
	var zoom := span / float(pose.span)
	sprite.texture = pose.texture
	sprite.flip_h = z.direction() > 0
	sprite.scale = Vector2.ONE * zoom
	sprite.rotation = -tilt if sprite.flip_h else tilt
	var anchor := Vector2(float(pose.shoe) * zoom, 0) if not lead and not posed else Vector2.ZERO
	var d_off := (sprite.texture.get_size() * 0.5 - Vector2(pose.origin)) * zoom - anchor
	if sprite.flip_h: d_off.x = -d_off.x
	sprite.position = d_off.rotated(sprite.rotation) + shift + anchor
	sprite.modulate = tint
	if held:
		view["held_gesture"] = true
		sprite.transform = view.dance_still
	elif posed:
		view.erase("held_gesture")
		view["dance_pose"] = pose
		view["dance_still"] = sprite.transform
	elif view.has("dance_pose"):
		view.erase("held_gesture")
		view.erase("dance_pose")
		view.erase("dance_still")
	if lead:
		view["lead_transform"] = sprite.transform
	_finish_figure(sprite, glow)

func _lead_transition(view: Dictionary, incoming: Texture2D, tint: Color, flash: float, thaw := false) -> float:
	var live: Sprite2D = view.sprite
	var former: Sprite2D = view.get("lead_previous")
	if former == null:
		former = Sprite2D.new()
		former.hide()
		view.node.add_child(former)
		view.node.move_child(former, live.get_index())
		view["lead_previous"] = former
		if not thaw: return 1.0
	if live.texture != incoming and not view.has("thaw_blend") and not view.get("lead_blending",false):
		if flash > 0.0:
			former.hide()
			return 1.0
		former.texture = live.texture
		former.transform = view.dance_still if thaw else view.lead_transform
		if thaw: view["thaw_blend"] = true
		former.show()
		view["lead_blend_at"] = model.now
	if not former.visible: return 1.0
	var mix := smoothstep(0.0, LEAD_BLEND_MS, model.now - float(view.lead_blend_at))
	var release := view.has("thaw_blend")
	var weight := 1.0 - smoothstep(0.20, 1.0, mix) if release else 0.34 * (1.0 - mix)
	former.modulate = Color(tint.r, tint.g, tint.b, weight)
	_finish_figure(former, flash)
	if mix >= 1.0:
		former.hide()
		view.erase("thaw_blend")
	return smoothstep(0.0, 0.80, mix) if release else lerpf(0.84, 1.0, mix)

func _dance_summon(lead: MintZombie, arriving: Array[MintZombie]) -> void:
	dance_cues[lead.get_instance_id()] = model.now + 620.0
	_dance_lamp(lead, Color("#efb255"), Color("#85522d"), Vector2(132, 47))
	for dancer: MintZombie in arriving:
		dance_cues[dancer.get_instance_id()] = model.now + 560.0
		_dance_lamp(dancer, Color("#bf80dd"), Color("#6e365c"), Vector2(108, 40))

func _dance_lamp(z: MintZombie, tint: Color, trim: Color, span: Vector2) -> void:
	var bounds := z.bounds(model.lawn)
	var lamp := Sprite2D.new()
	lamp.texture = SHADOW
	lamp.position = projection.point(Vector2(bounds.get_center().x, bounds.end.y)) - Vector2(0, 5)
	lamp.scale = span / SHADOW.get_size()
	lamp.z_index = 5
	var material := ShaderMaterial.new()
	material.shader = DANCE_FLOOR
	material.set_shader_parameter("lamp", tint)
	material.set_shader_parameter("rim_ink", trim)
	material.set_shader_parameter("sweep_angle", z.row * 1.03 + fposmod(z.x * 0.022, TAU))
	lamp.material = material
	add_child(lamp)
	var glow := _board_tween(lamp)
	glow.tween_method(func(phase: float) -> void: material.set_shader_parameter("phase", phase), 0.0, 1.0, 0.66)
	glow.tween_callback(lamp.queue_free)

func _scatter(kind: String, point: Vector2) -> bool:
	if not scatter_batches.has(kind):
		var batch := MintAtmosphere.Scatter.new(MintAtmosphere.SCATTER[kind])
		add_child(batch)
		scatter_batches[kind] = batch
	return scatter_batches[kind].scatter(point,model.now)

# Effects born during physics already have this tick in model.now. Input and
# between-frame summons start exactly at the current board clock instead.
func _cue_start_ms() -> float:
	return model.now - (1000.0 / Engine.physics_ticks_per_second if Engine.is_in_physics_frame() else 0.0)

func _board_tween(owner_node: Node) -> Tween:
	var track := owner_node.create_tween()
	track.pause()
	board_tweens.append({"track": track, "at": _cue_start_ms()})
	return track

func _sync_board_fx() -> void:
	for kind in scatter_batches: scatter_batches[kind].sync(model.now)
	# Preserve the authored curves. Never let SceneTree time advance these
	# world marks while the board is held or a campaign overlay is open.
	for i in range(board_tweens.size()-1,-1,-1):
		var cue := board_tweens[i]
		var track: Tween = cue.track
		if not track.is_valid():
			board_tweens.remove_at(i)
			continue
		var seconds := (model.now - float(cue.at)) / 1000.0
		if seconds <= 0.0: continue
		cue.at = model.now
		if not track.custom_step(seconds):
			track.kill()
			board_tweens.remove_at(i)
	# Reuse the landing cloud clock for other world-space impact clips.
	for i in range(landing_clips.size()-1,-1,-1):
		var clip := landing_clips[i]
		# Other impact clips originally start at pose zero on their first display.
		if not clip.has_meta("landed_at"): clip.set_meta("landed_at", model.now)
		var age := (model.now - float(clip.get_meta("landed_at"))) * clip.speed_scale / 1000.0
		if age >= 1.0:
			clip.get_parent().queue_free()
			landing_clips.remove_at(i)
		else: clip.seek(age,true)

func effect(id: String, center: Vector2, art_size: Vector2, seconds: float) -> void:
	if id == "runner_soot":
		_runner_burst(center, art_size, seconds)
		return
	var path := EFFECTS + id
	if not ResourceLoader.exists(path + ".png"): path = PLANTS + id
	var anchor: Node2D = preload("res://scenes/components/impact.tscn").instantiate()
	add_child(anchor)
	anchor.position = projection.point(center)
	var puff := _sprite(anchor, path, art_size * projection.stretch)
	if id == "airdrop_dust":
		puff.position.y = -3.0
		var soil := _miner_soil_sprite(anchor, 0, 42.0)
		soil.position.y = 1.0
		soil.modulate.a = 0.84
	var clip: AnimationPlayer = anchor.get_node("AnimationPlayer")
	clip.speed_scale = 1.0 / seconds
	if id in ["airdrop_dust", "newspaper_shard", "shovel"]:
		clip.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if id == "airdrop_dust": clip.set_meta("landed_at", model.now)
		landing_clips.append(clip)
	else: clip.animation_finished.connect(func(_name: StringName) -> void: anchor.queue_free())
	clip.play("impact")
	if id in ["cherry_blast", "potato_blast", "airdrop_dust", "squash_impact"]:
		_scatter("ground",anchor.position)

func _runner_burst(center: Vector2, art_size: Vector2, seconds: float) -> void:
	if runner_burst_art.is_empty():
		for region: Rect2 in RUNNER_POP_REGIONS:
			var texture := AtlasTexture.new()
			texture.atlas = RUNNER_POP
			texture.region = region
			texture.filter_clip = true
			runner_burst_art.append(texture)
	var anchor := Node2D.new()
	anchor.name = "RunnerBurst"
	anchor.z_index = 95
	anchor.position = projection.point(center)
	add_child(anchor)
	var flash := Sprite2D.new()
	flash.name = "Flash"
	flash.texture = runner_burst_art[0]
	var smoke := Sprite2D.new()
	smoke.name = "Smoke"
	smoke.texture = runner_burst_art[1]
	var extent := art_size * projection.stretch
	var flash_span := minf(extent.x * 0.84, (anchor.position.y - 80.0) * 2.15)
	var smoke_span := minf(extent.x, (anchor.position.y - 73.0) * 2.15)
	var flash_size := Vector2.ONE * maxf(12.0, flash_span) / flash.texture.get_width()
	var smoke_size := Vector2.ONE * maxf(20.0, smoke_span) / smoke.texture.get_width()
	flash.scale = flash_size * 0.36
	smoke.scale = smoke_size * 0.53
	smoke.modulate.a = 0.0
	smoke.position = Vector2(3, 10)
	anchor.add_child(smoke)
	anchor.add_child(flash)
	var roll := _board_tween(anchor).set_parallel()
	roll.tween_property(flash, "scale", flash_size, seconds * 0.23).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	roll.tween_property(flash, "modulate:a", 0.0, seconds * 0.37).set_delay(seconds * 0.12)
	roll.tween_property(smoke, "modulate:a", 0.92, seconds * 0.22).set_delay(seconds * 0.09)
	roll.tween_property(smoke, "scale", smoke_size, seconds * 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	roll.tween_property(smoke, "position", Vector2(15, -13), seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	roll.tween_property(smoke, "modulate:a", 0.0, seconds * 0.53).set_delay(seconds * 0.47)
	roll.chain().tween_callback(anchor.queue_free)


func _trimmed(path: String) -> Texture2D:
	if not cut_textures.has(path):
		var texture := sprite_asset(path)
		if texture is AtlasTexture:
			cut_textures[path] = texture
			return texture
		var cropped := AtlasTexture.new()
		cropped.atlas = texture
		cropped.region = Rect2(47, 28, 1155, 1128) if path == EFFECTS + "star_projectile" else Rect2(texture.get_image().get_used_rect())
		cropped.filter_clip = true
		cut_textures[path] = cropped
	return cut_textures[path]

func _update_mower_views() -> void:
	if model.mowers.is_empty(): return
	var had_trails := not mower_trails.is_empty()
	mower_trails.clear()
	if mower_frame == null:
		mower_frame = AtlasTexture.new()
		mower_frame.atlas = MOWER_ATLAS
		mower_frame.region = MOWER_REGION
		mower_frame.filter_clip = true
	while track_views.size() < model.mowers.size():
		var mower := Sprite2D.new()
		mower.z_index = 24
		mower.texture = mower_frame
		mower.scale = Vector2.ONE * 72.0 / mower_frame.get_width()
		add_child(mower)
		track_views.append(mower)
		var shadow := Sprite2D.new()
		shadow.texture = SHADOW
		shadows.add_child(shadow)
		track_shadows.append(shadow)
	for i in model.mowers.size():
		var data: Dictionary = model.mowers[i]
		var mower := track_views[i]
		var shadow := track_shadows[i]
		mower.visible = not data.used or data.active
		shadow.visible = mower.visible
		if not mower.visible: continue
		var drive: bool = data.active
		mower.position = projection.point(Vector2(data.x + 10.0, model.lawn.cell_rect(Vector2i(0, data.row)).end.y - 36))
		var parked_x := model.lawn.origin.x - 32.0
		var travelled := float(data.x) - parked_x
		var home_shift := maxf(0.0, 39.0 - projection.point(Vector2(parked_x + 10.0, 0.0)).x)
		mower.position.x += home_shift * (1.0 - clampf(travelled / 72.0, 0.0, 1.0))
		if drive:
			if mower.material == null:
				var surface := ShaderMaterial.new()
				surface.shader = MOWER_WHEELS
				mower.material = surface
			mower.material.set_shader_parameter("wheel_angle", travelled * 0.118)
			var phase := sin(travelled * 0.047)
			mower.position.y += phase * 0.7
			mower.rotation = phase * 0.018
		else:
			mower.material = null
			mower.rotation = 0.0
		var ground := mower.position + Vector2(0, mower.texture.get_height() * mower.scale.y * 0.44)
		_shadow_at(shadow, ground, Vector2(64, 15), 0.0)
		if drive: mower_trails.append(Vector3(ground.x, ground.y, travelled))
	if had_trails or not mower_trails.is_empty(): mower_clippings.queue_redraw()

func _draw_mower_clippings() -> void:
	var field := MintLawnProjection.SCREEN_RECT.grow(-6.0)
	for trail in mower_trails:
		for i in MOWER_CHIPS.size():
			var phase := fposmod(trail.z / 64.0 + float(i) * 0.31, 1.0)
			var lift := sin(phase * PI) * (24.0 - i * 4.0)
			var position := Vector2(trail.x - 25.0 - 67.0 * phase, trail.y - lift - i * 2.4)
			var region: Rect2 = MOWER_CHIPS[i]
			var span := region.size * ((37.0 - i * 4.0) * lerpf(0.76, 1.04, phase) / region.size.x)
			if not field.encloses(Rect2(position - span * 0.5, span)): continue
			var opacity := smoothstep(0.0, 0.22, phase) * (1.0 - smoothstep(0.64, 1.0, phase))
			mower_clippings.draw_set_transform(position, -0.13 - phase * 0.55)
			mower_clippings.draw_texture_rect_region(MOWER_CLIPPINGS, Rect2(-span * 0.5, span), region,
				Color(0.97, 1.0, 0.89, opacity * 0.96), false, true)
	mower_clippings.draw_set_transform(Vector2.ZERO)
