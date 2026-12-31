extends Control
class_name MintBattleReport

signal retry_requested
signal title_requested
signal persist_requested
signal force_leave_requested
signal endless_requested

const Art := preload("res://scripts/ui/yard_art.gd")
const Players := preload("res://scripts/ui/yard_players.gd")
const BOOK := preload("res://assets/ui/homestead/journal.png")
const FENCE := preload("res://assets/ui/homestead/fence.png")
const WIN_BACKDROP := preload("res://assets/ui/growth/garden_at_dawn.png")
const LOSS_BACKDROP := preload("res://assets/ui/homestead/yard_loss.png")
const STING := preload("res://assets/audio/defeat_report.wav")
const CHIME := preload("res://assets/audio/victory_report.wav")
const GREEN := Color("#315037")
const RED := Color("#873925")
const PER_SPREAD := 12

var battle: MintBattle
var won := false
var yard_flow := false
var endless_mode := false
var defeated_bosses: Array
var unlocked_achievements: Array[String] = []
var fertilizer_balance := 0
var record_error := false
var gain_label: Label
var balance_label: Label
var record_button: Button
var abandon_button: Button
var endless_button: Button
var retry: Button
var back: Button
var design: Control
var sky: TextureRect
var scene: Control
var marker: Control
var warning: Control
var book: Control
var spread: Control
var open_button: Button
var report: Control
var page := -1
var offset := 0
var age := 0.0
var motion: Tween
var seconds: int
var badge_tip: MintShopTooltip
var ach_tip: Label

func _ready() -> void:
	seconds = floori(battle.now / 1000.0)
	design = Art.layer(self)
	if endless_mode:
		sky = Art.backdrop(design,Color("#ffdac6"))
		sky.material.set_shader_parameter("dawn",true)
	else:
		sky = Art.picture(design,WIN_BACKDROP if won else LOSS_BACKDROP,Rect2(0,0,1000,600))
		sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if not won and not endless_mode:
		# The moon and window light are painted into this scene.
		sky.self_modulate = Color("#bec5cf")
		Art.picture(design, preload("res://assets/combat/ground_shadow.svg"), Rect2(209, 399, 560, 55))
	var fit := func() -> void: Art.frame(self,design,sky)
	resized.connect(fit)
	fit.call()
	_scene()
	_actions()
	_journal()
	refresh_harvest()
	var cue := AudioStreamPlayer.new()
	cue.bus = &"SFX"
	cue.stream = CHIME if won else STING
	cue.volume_db = -9.0
	add_child(cue)
	cue.play()

func _scene() -> void:
	var loss := not won and not endless_mode
	var players := Players.new()
	players.finale = "loss" if loss else ("win" if won else "dawn")
	players.scale = Vector2.ONE * (1.42 if loss else 1.23)
	players.position = Vector2(838,422) - Vector2(545,395)*players.scale if loss else Vector2(480,455) - Vector2(358,394)*players.scale
	design.add_child(players)
	scene = Art.layer(design)
	scene.z_index = 200
	scene.draw.connect(_particles)
	if loss:
		var broken := Art.picture(scene,FENCE,Rect2(-585,342,879,280))
		broken.rotation = 0.21
		broken.modulate = Color("#999abe")
		var plank := Art.picture(scene,FENCE,Rect2(763,380,805,270))
		plank.rotation = -0.17
		plank.modulate = broken.modulate
	marker = Art.layer(scene)
	var ink := Color("#3b3241") if loss else Art.INK
	if loss:
		Art.prop(marker,Art.STONE,Rect2(246,36,487,397))
	else:
		Art.prop(marker,Art.DAISY if endless_mode else Art.HONEY,Rect2(245,14,510,253))
	var top := 156 if loss else 54
	var title := "无尽终章" if endless_mode else ("庭院守住了" if won else "庭院失守")
	var heading := Art.caption(marker,Rect2(321,top,358,82),title,58,ink)
	heading.name = "Heading"
	var progress := "守夜 %d 分 %02d 秒" % [floori(seconds/60.0),seconds%60] if endless_mode else "第 %02d 关" % battle.run.level
	Art.caption(marker,Rect2(339,top+80,322,41),progress,28,ink)
	if yard_flow:
		Art.prop(marker,Art.BAG,Rect2(391,top+123,55,41))
		gain_label = Art.caption(marker,Rect2(448,top+120,132,43),"",22,ink)
		gain_label.name = "HarvestGain"
	marker.position.y = 145.0 if loss else -244.0
	marker.modulate.a = 0.0
	var enter := create_tween().set_parallel()
	enter.tween_property(marker,"position:y",0.0,0.57).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter.tween_property(marker,"modulate:a",1.0,0.20)

func _process(delta: float) -> void:
	age += delta
	if age < 3.0: scene.queue_redraw()

func _particles() -> void:
	if age >= 2.9: return
	for i in 30:
		var t := age - 0.035 * (i%11)
		if t < 0.0: continue
		if not won and not endless_mode:
			if t >= 0.52: continue
			var location := Vector2(490+(1 if i%2 else -1)*(113+5*(i%17)+t*196),425-(117+26*(i%7))*t+530*t*t)
			scene.draw_circle(location,(4+i%6)*(1.0-t/0.52),Color("#523531"),true,-1,true)
		else:
			var location := Vector2(70+(i*107)%860+sin(5*t+i)*24,-16+230*t)
			scene.draw_set_transform(location,t*5.5+i,Vector2(1.0,0.45))
			scene.draw_circle(Vector2.ZERO,6,[Color("#6d9630"),Color("#ffdf7a"),Color("#f9e9b9")][i%3],true,-1,true)
			scene.draw_set_transform(Vector2.ZERO)

func _actions() -> void:
	var x := 120 if won and not endless_mode else 245
	retry = Art.plaque(scene,"Retry",Rect2(x,462,211,103),"返回后院" if yard_flow else "再开一局",retry_requested.emit,Art.HONEY,26)
	back = Art.plaque(scene,"Back",Rect2(x+225,477,156,81),"返回标题",title_requested.emit,Art.DAISY,19)
	if won and not endless_mode:
		endless_button = Art.plaque(scene,"EnterEndless",Rect2(520,452,232,114),"继续守夜 · 无尽",endless_requested.emit,Art.RED,22)
	open_button = Art.hotspot(scene,"OpenReport",Rect2(802 if won else 662,443,112,138),"查看战报",turn_page.bind(0))
	Art.prop(open_button.get_node("Paint"),Art.BOOK,Rect2(4,0,103,110))
	Art.caption(open_button.get_node("Paint"),Rect2(0,105,112,33),"查看战报",20,Art.PAPER,5)
	warning = Art.layer(design)
	warning.z_index = 240
	Art.prop(warning,Art.HONEY,Rect2(216,417,571,180))
	Art.caption(warning,Rect2(298,447,404,40),"肥料尚未入账，请重试保存",24,RED)
	record_button = Art.plaque(warning,"RetrySave",Rect2(307,490,146,73),"重试保存",persist_requested.emit,Art.RED)
	abandon_button = Art.plaque(warning,"AbandonSave",Rect2(458,490,243,73),"放弃入账并返回标题",force_leave_requested.emit,Art.DAISY,17)

func refresh_harvest() -> void:
	if not is_instance_valid(warning): return
	if yard_flow:
		gain_label.text = "+%d 袋肥料" % (defeated_bosses.size() + unlocked_achievements.size())
		if is_instance_valid(balance_label):
			balance_label.text = "暂未到账，请重试保存" if record_error else "后院余额  %d 袋" % fertilizer_balance
	for button in [retry,back,endless_button,open_button]:
		if button:
			button.disabled = record_error
			button.visible = not record_error
	warning.visible = record_error
	record_button.visible = record_error
	abandon_button.visible = record_error
	if record_error:
		close_book()
		record_button.grab_focus()

func _journal() -> void:
	book = Art.layer(design)
	book.z_index = 300
	var shade := ColorRect.new()
	shade.color = Color("#17202bbc")
	shade.position = Vector2(-2000,-1000)
	shade.size = Vector2(5000,2600)
	shade.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close_book())
	book.add_child(shade)
	spread = Art.layer(book)
	spread.pivot_offset = Vector2(500,300)
	var paper := Art.picture(spread,BOOK,Rect2(26,39,948,484))
	paper.mouse_filter = Control.MOUSE_FILTER_STOP
	for i in 3:
		Art.plaque(spread,"Page%d" % i,Rect2(160+168*i,499,153,76),["战斗","构筑","收获"][i],turn_page.bind(i),i)
	Art.plaque(spread,"CloseBook",Rect2(697,507,135,66),"合上",close_book,Art.DAISY)
	badge_tip = MintShopTooltip.new()
	book.add_child(badge_tip)
	book.hide()

func close_book() -> void:
	if page < 0: return
	page = -1
	if motion: motion.kill()
	badge_tip.dismiss()
	book.hide()
	scene.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	if not record_error: open_button.grab_focus()

func turn_page(index: int, cycling := false) -> void:
	if record_error or (page == index and not cycling): return
	if page == -1: MintAudio.play_sfx("book_open")
	else: MintAudio.play_sfx("mystery_page")
	scene.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	badge_tip.dismiss()
	book.show()
	if report:
		spread.remove_child(report)
		report.queue_free()
	report = Art.layer(spread)
	report.name = "Report"
	match index:
		0: _battle_page()
		1: _build_page()
		2: _harvest_page()
	if motion: motion.kill()
	motion = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	spread.scale = Vector2(0.68,0.76) if page == -1 else Vector2.ONE
	report.modulate.a = 0.0
	report.position.x = 32.0 if page < index else -32.0
	motion.tween_property(spread,"scale",Vector2.ONE,0.20)
	motion.tween_property(report,"position:x",0.0,0.18)
	motion.tween_property(report,"modulate:a",1.0,0.18)
	page = index
	spread.get_node("Page%d" % page).grab_focus()

func _titles(left: String, right: String) -> void:
	Art.caption(report,Rect2(119,114,334,58),left,32,GREEN)
	Art.caption(report,Rect2(541,114,334,58),right,32,RED)

func _battle_page() -> void:
	_titles("无尽战绩" if endless_mode else "第 %02d 关" % battle.run.level,"整轮结算")
	var floor_stats := _metrics("FloorSummary",Vector2(121,195))
	_stat(floor_stats,"用时","%d:%02d" % [floori(seconds / 60.0),seconds%60])
	_stat(floor_stats,"击败僵尸",str(battle.zombies_defeated))
	_stat(floor_stats,"种下植物",str(battle.plants_planted))
	_stat(floor_stats,"拾取阳光",str(battle.collected_sun))
	var run_stats := _metrics("RunSummary",Vector2(548,195))
	_stat(run_stats,"剩余金币",str(battle.run.coins))
	_stat(run_stats,"持有被动",str(battle.run.passives.size()))
	Art.prop(report,Art.TOOLS,Rect2(646,294,129,96),false)

func _metrics(id: String, at: Vector2) -> GridContainer:
	var section := Art.layer(report,Rect2(at,Vector2(332,223)))
	section.name = id
	var grid := GridContainer.new()
	grid.name = "Metrics"
	grid.columns = 1
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	section.add_child(grid)
	return grid

func _stat(grid: GridContainer, title: String, value: String) -> void:
	var metric := Art.layer(grid)
	metric.custom_minimum_size = Vector2(328,49)
	Art.caption(metric,Rect2(0,0,139,42),title,21)
	Art.caption(metric,Rect2(153,0,175,42),value,29,GREEN).name = "Value"
	metric.draw.connect(func() -> void: metric.draw_line(Vector2(10,45),Vector2(309,44),Color("#884d233b"),1.4,true))

func _build_page() -> void:
	var ids := battle.run.passive_ids_by_quality()
	_titles("本轮构筑","被动能力  ·  %d" % ids.size())
	if ids.is_empty():
		Art.prop(report,Art.BOOK,Rect2(214,200,138,149),false)
		Art.caption(report,Rect2(533,231,351,49),"本局尚未获得被动能力",22).name = "EmptyBadges"
		return
	var rack := Art.layer(report,Rect2(125,176,325,232))
	rack.name = "Badges"
	var title := Art.caption(report,Rect2(541,178,334,43),"",25,GREEN)
	var copy := Art.caption(report,Rect2(563,228,297,174),"",18)
	copy.add_theme_font_override("font",preload("res://assets/ui/fonts/LXGWWenKaiGBLite-Medium.ttf"))
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	copy.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	for i in range(offset,mini(offset+PER_SPREAD,ids.size())):
		var id: String = ids[i]
		var rarity: String = battle.run.passives[id]
		var data: Dictionary = battle.run.catalog.passives[id]
		var icon := MintMaterials.emblem("passive",id)
		var describe := func() -> void:
			title.text = data.name + " · " + MintGardenFinish.RANK[rarity]
			copy.text = battle.run.catalog.description(data,rarity)
			for points in [18,17,16,15,14]:
				copy.add_theme_font_size_override("font_size",points)
				if copy.get_line_count()*copy.get_line_height() <= 158: break
		var pos := Vector2((i%4)*80,floori((i-offset)/4.0)*71)
		var card := Art.hotspot(rack,"Ability%d"%i,Rect2(pos,Vector2(59,66)),data.name,describe)
		card.set_meta("passive_id",id)
		var face := card.get_node("Paint")
		Art.picture(face,MintRarityFrame.texture(rarity),Rect2(0,0,59,66))
		Art.picture(face,icon,Rect2(9,9,41,46))
		card.focus_entered.connect(describe)
		card.mouse_entered.connect(func() -> void:
			describe.call()
			badge_tip.present(card,icon,data.name,MintGardenFinish.RANK[rarity]+" · 已获得",copy.text,MintGardenText.INK)
			badge_tip.position = Vector2(567,191))
		card.mouse_exited.connect(func() -> void: badge_tip.dismiss(card))
		if i == offset: describe.call()
	if ids.size() > PER_SPREAD:
		for dir in [-1,1]:
			var arrow := Art.plaque(report,"BadgePrevious" if dir < 0 else "BadgeNext",
				Rect2(132 if dir < 0 else 318,390,106,52),"上一组" if dir < 0 else "下一组",_cycle.bind(dir),Art.DAISY,16)
			arrow.disabled = offset == 0 if dir < 0 else offset+PER_SPREAD >= ids.size()
			if arrow.disabled: arrow.modulate.a = 0.52
		Art.caption(report,Rect2(236,397,82,34),"%d / %d" % [1+floori(offset/12.0),ceili(ids.size()/12.0)],17)

func _cycle(direction: int) -> void:
	var next := offset + direction * PER_SPREAD
	if next < 0 or next >= battle.run.passives.size(): return
	offset = next
	turn_page(1,true)

func _harvest_page() -> void:
	var achievements := not unlocked_achievements.is_empty() and not battle.run.used_developer
	_titles("新成就" if achievements else "本轮收获","后院入账" if yard_flow else "首领战")
	if achievements:
		var scroll := ScrollContainer.new()
		scroll.position = Vector2(135,181)
		scroll.size = Vector2(316,138)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		report.add_child(scroll)
		var flow := HFlowContainer.new()
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(flow)
		ach_tip = Art.caption(report,Rect2(121,324,330,100),"",16)
		ach_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ach_tip.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		for id in unlocked_achievements:
			var spec := MintAchievements.by_id(id)
			if spec.is_empty(): continue
			var badge := MintAchievementBadge.new()
			badge.name = "Ach_" + id
			badge.setup(spec,true,true,45.0)
			flow.add_child(badge)
			var show_info := func() -> void: ach_tip.text = "%s · +1 肥料\n%s" % [spec.title,spec.desc]
			badge.focus_mode = Control.FOCUS_ALL
			badge.focus_entered.connect(show_info)
			badge.mouse_entered.connect(show_info)
			if ach_tip.text.is_empty(): show_info.call()
	else:
		Art.prop(report,Art.BAG,Rect2(178,198,201,147),false)
		if battle.run.used_developer:
			Art.caption(report,Rect2(113,362,348,41),"开发者模式不解锁成就",18,RED)
	var levels := PackedStringArray()
	for stage in defeated_bosses: levels.append("%02d" % stage)
	var history := "本局未击败首领" if levels.is_empty() else "击破首领关  " + " / ".join(levels)
	if endless_mode: history = "无尽守夜击破 %d 位首领" % battle.endless_bosses_defeated
	Art.caption(report,Rect2(534,192,357,46),history,19)
	if yard_flow:
		Art.caption(report,Rect2(534,249,357,41),"首领 +%d  ·  成就 +%d" % [levels.size(),unlocked_achievements.size()],21)
		balance_label = Art.caption(report,Rect2(544,316,334,54),"",27,GREEN)
		balance_label.name = "HarvestBalance"
		refresh_harvest()
