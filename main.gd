extends Node3D
const SAVE = "user://tide.cfg"
const MINT = Color("57ffca")
const CORAL = Color("ff6176")
const GOLD = Color("ffcf68")
const ICE = Color("9aecff")
const INK = Color("092438")
const GOAL = Vector3(0,0,-31)
var design := [0,0,1,0,0,0,0]
var offsets := [Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
const PALETTE = ["17ccb7","ff784f","b287ff","ffca42","4baaff","fa709d"]
const OPTIONS = [["Лагуна","Коралл","Ирис","Солнце","Волна","Пион"],["Капля","Шар","Стрела"],["Малый","Средний","Большой"],["Пара","Один","Три"],["Улыбка","Клюв","Клыки"],["Гладкий","Гребень","Рога"],["Ласты","Крылья","Лапки"]]
var selected := -1
var edit_ui: Control
var rows := []
var origin := Vector3.ZERO
var heading := 0.0
var orbit := -1
var player: Node3D
var cam: Camera3D
var portal: Node3D
var ui: Control
var panel: PanelContainer
var title: Label
var hint: Label
var health: Label
var meter: ProgressBar
var dash: Button
var pause: Button
var finger := -1
var axis := Vector2.ZERO
var stick: Control
var buttons := []
var stage := 0
var count := 0
var supplies := 0
var tech := 0
var sites := []
var friends := []
var decor := Node3D.new()
var pulse := Node3D.new()
var pulse_time := 0.0
var notice := 0.0
var tick := 0.0
var legs := []
var shade: MeshInstance3D

const NAMES = ["Клетка","Существо","Племя","Цивилизация"]
const TASKS = ["Ешь планктон и мелких соперников. У золотого источника примени импульс для мутации. Берегись патрулей и красных охотников.","Собирай розовые ягоды. У каждого зверька запоминай и повторяй его зов. Три спутника прикроют тебя. Избегай гиганта! Поворот камеры — свайп по центру.","Запасай еду, строй фермы и башни или приглашай соседей на праздник. Перехватывай налётчиков рывком и используй созыв. Ласты ускоряют переправу.","Кристаллы дают доход. Фиолетовые метки — рудники. В паузе есть ангар. Развивай науку и подключай города."]
const ITEMS = ["ДНК","Ягоды","Еда","Кристаллы"]
const TARGETS = [3,5,5,6]
const ACTION = ["Импульс","Дружба","Строить","Связь"]
const OTHER = ["","Крик","Созыв","Наука"]
var mode := "intro"
var dna := 0
var hp := 4
var traits := [0,0,0]
var food := []
var fish := []
var tails := []
var velocity := Vector3.ZERO
var cooldown := 0.0
var grace := 0.0
var clock := 0.0
var sphere := SphereMesh.new()
var paint := {}

func blob(parent: Node3D, at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = sphere
	if not paint.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.41
		mat.emission_enabled = true
		mat.emission = tint * 0.13
		paint[tint] = mat
	m.material_override = paint[tint]
	parent.add_child(m)
	m.position = at
	m.scale = size
	return m

func eye(body: Node3D, side: int):
	blob(body,Vector3(side*.27,.33,-.36),Vector3.ONE*.39,Color.WHITE)
	blob(body,Vector3(side*.27,.47,-.43),Vector3.ONE*.22,INK)
	blob(body,Vector3(side*.27-.04,.57,-.44),Vector3.ONE*.065,Color.WHITE)

func build_player():
	for child in player.get_children():
		child.queue_free()
	tails.clear()
	legs.clear()
	if stage==3:
		block(player,Vector3.ZERO,Vector3(1.45,.65,2.1),Color(PALETTE[design[0]]))
		block(player,Vector3(0,.45,-.22),Vector3(1.12,.5,1.05),ICE)
		for a in [-1,1]:
			for b in [-1,1]:
				blob(player,Vector3(a*.74,0,b*.66),Vector3(.51,.68,.68),INK)
		if hull==1:
			for side in [-1,1]:
				blob(player,Vector3(side*.91,-.07,0),Vector3(.51,.61,2.76),GOLD)
		elif hull==2:
			for side in [-1,1]:
				var wing := blob(player,Vector3(side*1.08,.22,0),Vector3(2,.18,.89),MINT)
				wing.rotation.y = -side*.41
				blob(player,Vector3(side*.7,.21,1),Vector3(.28,.28,.84),GOLD)
		for j in 1+tech:
			blob(player,Vector3(-.25+j*.25,.5,.75),Vector3.ONE*.2,MINT)
		player.scale = Vector3.ONE
		return
	var skin := Color(PALETTE[design[0]])
	var shape: Vector3 = [Vector3(1.35,1.15,1.68),Vector3(1.58,1.52,1.55),Vector3(1.08,1.08,2.12)][design[1]]
	var body_mesh := blob(player,Vector3.ZERO,shape,skin)
	var scales := ShaderMaterial.new()
	scales.shader = load("res://scales.gdshader")
	scales.set_shader_parameter("pigment",Vector3(skin.r,skin.g,skin.b))
	body_mesh.material_override = scales
	blob(player,Vector3(0,-.17,-.13),shape*Vector3(.84,.82,.91),skin.lightened(.5))
	for i in 4:
		var t := (i-1.5)*.24
		blob(player,Vector3(0,shape.y*.48-.21*t*t,t),Vector3(.44-.06*i,.1,.115),skin.lightened(.43))
	var face := Node3D.new()
	player.add_child(face)
	face.position = Vector3(0,offsets[0].y+.055,-shape.z*.24)
	face.scale.x = 1+offsets[0].x
	if design[3]!=1:
		for side in [-1,1]: eye(face,side)
	if design[3]!=0:
		face.position.y += .04
		var central := Node3D.new()
		face.add_child(central)
		central.position = Vector3(0,.15 if design[3]==2 else 0,-.075)
		eye(central,0)
	var lips := Vector3(offsets[1].x*.58,offsets[1].y,-shape.z*.49)
	blob(player,lips,Vector3(.48,.16,.17),INK)
	if design[4]==1:
		blob(player,lips,Vector3(.5,.27,.39),GOLD)
	elif design[4]==2:
		for side in [-1,1]: blob(player,lips+Vector3(side*.14,-.07,-.06),Vector3(.096,.23,.09),Color.WHITE)
	else:
		blob(player,lips+Vector3(0,-.03,-.05),Vector3(.26,.07,.095),CORAL)
	if stage==2: block(player,Vector3(0,.58,.45),Vector3(.93,.39,.62),Color("b17342"))
	for s in [-1,1]:
		var fin := Vector3(s*(shape.x*.46),offsets[3].y,offsets[3].x+.16)
		var wing := blob(player,fin,[Vector3(.66,.16,.48),Vector3(1.1,.19,.67),Vector3(.36,.44,.44)][design[6]],skin.lightened(.4))
		wing.rotation.y = -s*.44
		if stage>0:
			for j in pairs:
				var z := (j-(pairs-1)*.5)*(.96 if pairs==2 else .56)
				var foot := blob(player,Vector3(s*.53,-.42,z),Vector3(.44,.62,.49),skin.darkened(.24))
				foot.set_meta("rest",z)
				legs.append(foot)
		if design[5]>0:
			var horn := blob(player,Vector3(s*(.29+offsets[2].x*.45),shape.y*.45,-.08+offsets[2].y),Vector3(.23,.44*design[5],.26),GOLD)
			horn.rotation.z = -s*.32
		for j in traits[1]:
			blob(player,Vector3(.57*s,.06,j*.32-.25),Vector3(.43,.58,.41),ICE)
		for j in traits[2]:
			var spike := blob(player,Vector3(s*(.29+j*.16),0,-.8+j*.1),Vector3(.18,.22,.71),GOLD)
			spike.rotation.y = -s*.32
	for j in range(1+traits[0]):
		var root := Node3D.new()
		player.add_child(root)
		root.position.z = .55
		tails.append(root)
		for k in 5:
			blob(root,Vector3(0,0,.19*k+.12),Vector3(.25-k*.035,.18,.35),MINT)
	player.scale = Vector3.ONE*(1+.075*level())*(.87+.13*design[2])

func spawn_point() -> Vector3:
	var p := Vector3(randf_range(-32,32),0,randf_range(-32,32))
	while p.distance_to(player.position)<4:
		p = Vector3(randf_range(-32,32),0,randf_range(-32,32))
	return p

func _ready():
	randomize()
	sphere.radial_segments = 20
	sphere.rings = 10
	cam = Camera3D.new()
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 13
	cam.rotation.x = -PI/2
	cam.position.y = 24
	sun = DirectionalLight3D.new()
	var light := sun
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 46
	light.light_color = Color("ffe6c0")
	add_child(light)
	light.rotation_degrees = Vector3(-54,-30,0)
	light.light_energy = 1.3
	var world := WorldEnvironment.new()
	add_child(world)
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("98c5ef")
	world.environment.ambient_light_energy = .43
	env = world.environment
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.fog_enabled = true
	env.fog_density = .009
	env.fog_light_color = Color("a6cdea")
	player = Node3D.new()
	add_child(player)
	shade = blob(self,Vector3.ZERO,Vector3(1.7,.035,1.9),Color("163330"))
	add_child(decor)
	add_child(pulse)
	for i in 24:
		blob(pulse,Vector3(sin(i*TAU/24),0,cos(i*TAU/24)),Vector3.ONE*.065,ICE)
	pulse.hide()
	for i in 228:
		var seedling := blob(self,spawn_point(),Vector3(.34,.32,.43),MINT)
		food.append(seedling)
	for i in 6:
		food[i].position = Vector3(sin(i*1.04)*3,0,cos(i*1.04)*3)
	for i in 31:
		var f := Node3D.new()
		add_child(f)
		f.position = spawn_point()
		blob(f,Vector3.ZERO,Vector3(1.2,.82,1.65),CORAL)
		for s in [-1,1]:
			eye(f,s)
			blob(f,Vector3(.39*s,0,-.8),Vector3(.18,.18,.61),Color.WHITE)
			blob(f,Vector3(.22*s,0,.8),Vector3(.53,.32,.58),Color("e44773"))
		f.rotation.y = randf()*TAU
		fish.append(f)
	portal = Node3D.new()
	add_child(portal)
	portal.position = GOAL
	for i in 18:
		blob(portal,Vector3(sin(i*TAU/18),0,cos(i*TAU/18)),Vector3.ONE*.28,GOLD)
	make_ui()
	make_radar()
	load_game()
	setup()
	if FileAccess.file_exists(SAVE): intro()
	else: edit_body()

func level() -> int:
	return traits[0]+traits[1]+traits[2]

func need() -> int:
	return 10+level()*5

func max_hp() -> int:
	return 4+2*traits[1]+design[5]

func box(c: Color, radius:=24) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = c
	st.set_corner_radius_all(radius)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	return st

func label(parent: Control, txt: String, size: int, color: Color) -> Label:
	var l := Label.new()
	parent.add_child(l)
	l.text = txt
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func button(parent: Control, txt: String, fn: Callable, c:=MINT) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.text = txt
	b.custom_minimum_size = Vector2(0,86)
	b.add_theme_font_size_override("font_size",28)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,box(c.darkened(.16) if state=="pressed" else c))
		b.add_theme_color_override("font_"+("color" if state=="normal" else state+"_color"),INK)
	b.pressed.connect(fn)
	return b

func make_ui():
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate := Panel.new()
	ui.add_child(plate)
	plate.position = Vector2(32,14)
	plate.size = Vector2(410,96)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel",box(Color("031323bd"),25))
	title = label(ui,"",24,Color.WHITE)
	title.visibility_changed.connect(func(): plate.visible=title.visible)
	title.position = Vector2(55,23)
	health = label(ui,"",24,CORAL)
	health.position = Vector2(55,67)
	pause = button(ui,"Ⅱ",pause_game,ICE)
	pause.size = Vector2(86,86)
	meter = ProgressBar.new()
	ui.add_child(meter)
	meter.size = Vector2(360,12)
	meter.show_percentage = false
	meter.add_theme_stylebox_override("background",box(INK,6))
	meter.add_theme_stylebox_override("fill",box(MINT,6))
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint = label(ui,"",23,GOLD)
	hint.custom_minimum_size = Vector2(660,49)
	stick = Control.new()
	ui.add_child(stick)
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.draw.connect(draw_stick)
	for i in 3:
		var b := button(ui,"",func(): pass,[ICE,GOLD,MINT][i])
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size",22)
		b.size = Vector2(148,106)
		buttons.append(b)
	dash = buttons[0]
	ui.resized.connect(layout)
	layout()

func layout():
	var size := ui.size
	stick.position = Vector2(188,size.y-169)
	pause.position = Vector2(size.x-136,22)
	meter.position = Vector2(size.x/2-180,31)
	hint.position = Vector2(size.x/2-330,53)
	for i in 3:
		buttons[i].position = size-[Vector2(369,158),Vector2(200,201),Vector2(353,284)][i]
	if mode=="menu" and is_instance_valid(panel): center_panel(panel)

func draw_stick():
	stick.draw_circle(Vector2.ZERO,111,Color("06162490"))
	stick.draw_arc(Vector2.ZERO,107,0,TAU,64,Color("a7ffef99"),4,true)
	stick.draw_circle(axis*69,43,MINT)
	stick.draw_circle(axis*69,31,Color("269997"))

func refresh():
	var n := level() if stage==0 else count
	var resource := str(dna)+"/"+str(need()) if stage==0 else str(supplies)
	title.text = "%s  %d/%d    %s  %s" % [NAMES[stage],n,TARGETS[stage],ITEMS[stage],resource]
	if stage==0 and level()==3: title.text = "Клетка   •   Выход на сушу"
	health.text = "● ".repeat(hp)+"○ ".repeat(max_hp()-hp)
	if stage==2: health.text += "  Жители %d" % colony
	if stage==3: health.text = "%s   •   Наука  %d / 2" % [["Ровер","Катер","Планер"][hull],tech]
	meter.max_value = need() if stage==0 else TARGETS[stage]
	meter.value = (dna if level()<3 else need()) if stage==0 else count
	portal.visible = stage==0 and level()==3
	buttons[1].text = ACTION[stage]+("  "+str(cost()) if stage else "")
	buttons[2].text = OTHER[stage]+("  "+str(4+tech*2) if stage==3 and tech<2 else "")
	if stage==3 and tech==2: buttons[2].text = "Наука  ✓"
	notice = 0

func menu(head: String, body: String, actions: Array):
	mode = "menu"
	finger = -1
	axis = Vector2.ZERO
	stick.queue_redraw()
	velocity = Vector3.ZERO
	if is_instance_valid(panel): panel.queue_free()
	panel = PanelContainer.new()
	ui.add_child(panel)
	panel.add_theme_stylebox_override("panel",box(Color("082335fa"),36))
	panel.custom_minimum_size.x = 630
	var v := VBoxContainer.new()
	panel.add_child(v)
	v.add_theme_constant_override("separation",19)
	label(v,head,45,MINT)
	var info := label(v,body,26,Color.WHITE)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 560
	info.size.x = 560
	for a in actions:
		button(v,a[0],a[1],a[2] if a.size()>2 else MINT)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.position = ui.size/2
	panel.size = Vector2.ZERO
	panel.position = (ui.size-panel.size)/2
	stick.hide()
	for b in buttons: b.hide()
	pause.hide()
	hint.hide()
	center_panel.call_deferred(panel)

func center_panel(p):
	if is_instance_valid(p):
		p.reset_size()
		p.position = (ui.size-p.size)/2

func play():
	if is_instance_valid(panel): panel.queue_free()
	mode = "play"
	stick.show()
	for b in buttons: b.show()
	buttons[2].visible = stage>0
	pause.show()
	hint.show()
	grace = 1.5

func pause_game():
	if mode=="play":
		save_game()
		if stage==3:
			menu("Пауза","Прогресс сохранён.",[["Продолжить",play],["Ангар",garage,ICE],["Начать заново",confirm_reset,CORAL]])
			return
		menu("Пауза","Прогресс сохранён.",[["Продолжить",play],["Редактор",edit_body,ICE],["Начать заново",confirm_reset,CORAL]])

func confirm_reset():
	menu("Новая жизнь","Начать с клетки? Весь прогресс будет сброшен.",[["Вернуться",play],["Сбросить",reset,CORAL]])

func reset():
	traits = [0,0,0]
	stage = 0
	enter()
	edit_body()

func evolve():
	menu("Мутация  %d / 3" % (level()+1),"Выбери, как изменится твоя клетка.\nУлучшения можно сочетать.",[
		["Жгутик    •    скорость +25%",mutate.bind(0)],
		["Панцирь    •    +2 жизни",mutate.bind(1),ICE],
		["Шипы    •    охота рывком",mutate.bind(2),GOLD]])

func mutate(i: int):
	traits[i] += 1
	dna = 0
	hp = max_hp()
	build_player()
	refresh()
	save_game()
	play()

func burst():
	if mode=="play" and cooldown<=0:
		cooldown = 2.4

func block(parent: Node3D, at: Vector3, size: Vector3, tint: Color):
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	m.material_override = mat
	parent.add_child(m)
	m.position = at
	m.scale = size

func setup():
	clear_raid()
	heading = 0
	orbit = -1
	for c in decor.get_children(): c.queue_free()
	landscape()
	paths.clear()
	beacons.clear()
	friends.clear()
	sites.clear()
	build_player()
	for i in food.size():
		var f = food[i]
		f.position = spawn_point()
		if stage>0: f.position = surface(f.position)
		if i<6: f.position = Vector3(sin(i*1.04)*3,0,cos(i*1.04)*3)
		f.scale = [Vector3(.34,.32,.43),Vector3.ONE*.52,Vector3(.39,.5,.92),Vector3(.46,.64,.6)][stage]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [MINT,Color("ffb4f8"),Color("ffbd61"),ICE][stage]
		mat.emission_enabled = true
		mat.emission = mat.albedo_color*.19
		f.material_override = mat
		for old in f.get_children(): old.queue_free()
		if stage==1:
			blob(f,Vector3(.34,.32,0),Vector3(.76,.19,.54),MINT)
			blob(f,Vector3(-.2,.27,-.28),Vector3.ONE*.2,Color.WHITE)
		elif stage==2:
			f.scale = Vector3(.56,.64,.56)
			blob(f,Vector3(.31,.43,0),Vector3(.83,.21,.65),MINT)
		elif stage==3:
			block(f,Vector3.ZERO,Vector3(.77,.77,.77),ICE)
			f.rotation.z = PI/4
	for i in fish.size():
		fish[i].visible = i<[31,24,17,0][stage]
		fish[i].scale = Vector3.ONE*([.66,1.0,1.42][i%3] if stage==0 else (2.8 if i==0 and stage==1 else 1.0))
		fish[i].position = spawn_point()
	if stage>0:
		for i in TARGETS[stage]:
			var site := Node3D.new()
			decor.add_child(site)
			var normal: Vector3 = frame * WORLDS[(i+stage*2)%6].normalized()
			site.position = HUB+normal*RADIUS
			site.basis = Basis(Quaternion(Vector3.UP,normal))
			sites.append(site)
			var ring := Node3D.new()
			site.add_child(ring)
			ring.visible = i==count
			for k in 16:
				blob(ring,Vector3(sin(k*PI/8),0,cos(k*PI/8))*1.6,Vector3.ONE*.29,GOLD)
			if stage==1:
				var fur := Color(PALETTE[i])
				blob(site,Vector3.ZERO,Vector3(1.25,1,1.46),fur)
				for side in [-1,1]:
					blob(site,Vector3(side*.41,.46,.12),Vector3(.32,.68,.28),fur.lightened(.3))
					blob(site,Vector3(side*.42,-.33,0),Vector3(.43,.64,.74),fur.darkened(.22))
				for s in [-1,1]: eye(site,s)
			if stage==3:
				for j in 8:
					var v := Vector3(sin(j*PI/4)*2,0,cos(j*PI/4)*2)
					for k in range(1,3+j):
						block(site,v+Vector3.UP*(k*.17-.55),Vector3(.73,.048,1.09),ICE if (j+k)%3 else GOLD)
					block(site,v,Vector3(.69,1+j*.35,1.04),Color("8b9db6"))
					block(site,v+Vector3.UP*(.56+j*.18),Vector3(.48,.1,.76),ICE)
			if i<count: activate(i)
	if stage==3:
		for i in 6:
			var beacon := Node3D.new()
			decor.add_child(beacon)
			var n: Vector3 = frame*WORLDS[(i+3)%6].normalized().rotated(Vector3.UP,.23)
			beacon.position = HUB+RADIUS*n
			beacon.basis = Basis(Quaternion(Vector3.UP,n))
			for j in 5:
				var shard := blob(beacon,Vector3(sin(j*1.25),0,cos(j*1.25))*.75,Vector3(.59,1.9,.61),GOLD if i not in mines else MINT)
				shard.rotation.z = sin(j*1.25)*.37
			beacons.append(beacon)
	cooldown = 0
	tick = 0
	pulse_time = 0
	pulse.hide()
	player.show()
	camera_follow()
	refresh()

func activate(i):
	var site = sites[i]
	site.get_child(0).hide()
	if stage==1:
		if friends.size()<3:
			friends.append(site)
			site.position = surface(player.position+Vector3(friends.size(),0,2))
			site.basis = Basis.IDENTITY
	elif stage==2:
		block(site,Vector3.ZERO,Vector3(2,1.3,1.8),Color("eeaf65"))
		var roof := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0
		cone.bottom_radius = 1.65
		cone.radial_segments = 6
		roof.mesh = cone
		site.add_child(roof)
		roof.position.y = 1.1
		roof.material_override = paint[[CORAL,ICE,MINT][camps[i]]]
		for k in 8:
			var post := Vector3(sin(k*PI/4),0,cos(k*PI/4))*2.2
			block(site,post,Vector3(.27,1.4,.27),Color("855139"))
			blob(site,post+Vector3.UP*.78,Vector3.ONE*.32,GOLD)
		for s in [-1,1]:
			blob(site,Vector3(1.4*s,0,1.1),Vector3.ONE*.64,MINT)
	else:
		var start: Vector3 = (frame*Vector3.UP) if i==0 else (sites[i-1].position-HUB).normalized()
		var end: Vector3 = (site.position-HUB).normalized()
		for q in 38:
			var dir := start.slerp(end,q/38.0)
			var mark := blob(decor,HUB+dir*(RADIUS-.39),Vector3(.32,.23,.32),MINT)
			paths.append(mark)
		blob(site,Vector3.UP*1.6,Vector3.ONE*.83,MINT)

func enter():
	frame = Basis.IDENTITY
	pitch = .32
	lair = Basis.IDENTITY
	if stage==3: legacy = [camps.count(0),camps.count(1),camps.count(2)]
	elif stage==0: legacy = [0,0,0]
	colony = 2
	brood = 0
	city_paths.clear()
	mines.clear()
	hull = 0
	camps.clear()
	clear_raid()
	count = 0
	supplies = 3*legacy[0] if stage==3 else 0
	tech = 0
	dna = 0
	hp = max_hp()
	player.position = Vector3.ZERO
	setup()
	save_game()
	intro()

func advance():
	stage += 1
	enter()

func intro():
	if stage>0 and count>=TARGETS[stage]:
		complete()
	else:
		menu("%02d   /   %s" % [stage+1,NAMES[stage]],TASKS[stage]+("\n\nНаследие: %d ферм, %d башен, %d союзов." % legacy if stage==3 else "\n\nСлева — джойстик. Справа — способности."),[["В путь",play]])

func complete():
	if stage==3:
		menu("Мир объединён","Ты прошёл четыре эпохи. Все города подключены к общей сети!\n\nКристаллы в запасе — %d" % supplies,[["Новая эволюция",confirm_reset],["Исследовать мир",play,ICE]])
	else:
		menu("Этап пройден",["Твоя клетка готова выйти на берег.","Стая готова основать поселение.","Поселение выросло в город."][stage],[["Дальше   •   "+NAMES[stage+1],advance]])

func cost() -> int:
	return [0,5+count,9+count*2,9+count*3][stage]

func say(msg):
	hint.text = msg
	notice = 1.65

func use_action(i):
	if mode!="play": return
	if i==0:
		burst()
		return
	if i==1 and stage>0:
		if count>=sites.size(): return
		if stage==3 and count>=2+tech*2:
			say("Сначала улучши науку")
			return
		if supplies<cost():
			say("Не хватает ресурсов: %d" % (cost()-supplies))
			return
		if player.position.distance_to(sites[count].position)>2.8:
			say("Подойди к отмеченному кольцу")
			return
		if stage==1: begin_song()
		elif stage==2:
			if defending: say("Защити лагерь")
			else: menu("Соседи","Защити стройку от налёта или сыграй для соседей. Этот выбор повлияет на будущие города.",[["Ферма  •  +2 еды",start_raid.bind(0)],["Башня  •  автообстрел",start_raid.bind(1),ICE],["Праздник  •  союз",begin_song,GOLD],["Назад",play,CORAL]])
		else: choose_city()
	elif stage==3:
		if tech>=2: return
		if supplies<4+2*tech:
			say("Собери ещё кристаллов")
			return
		supplies -= 4+2*tech
		tech += 1
		build_player()
		refresh()
		save_game()
		say("Ускорение транспорта" if tech==1 else "Двойная выработка энергии")
	elif pulse_time<=0:
		if stage==0 and level()<3 and dna>=need() and player.position.distance_to(LOCS[level()])<3:
			evolve()
			return
		if defending:
			for r in raiders.duplicate():
				if player.position.distance_to(r.position)<5: remove_raider(r)
		pulse_time = 3.2 if stage==2 else 5
		pulse.position = player.position
		for f in fish:
			if f.position.distance_to(player.position)<5: f.position = spawn_point()
		if stage==2:
			for p in food:
				if p.position.distance_to(player.position)<5:
					p.position = spawn_point()
					supplies += 1
			refresh()
			save_game()

func _input(e):
	if mode=="edit":
		if e is InputEventScreenDrag and e.position.x>540:
			adjust(e.relative)
		elif e is InputEventMouseMotion and e.device!=-1 and e.button_mask&1 and e.position.x>540:
			adjust(e.relative)
		return
	if mode=="play" and stage>0:
		if e is InputEventScreenTouch:
			if e.pressed and e.position.x>360 and e.position.x<ui.size.x-380:
				orbit = e.index
			elif not e.pressed and orbit==e.index:
				orbit = -1
		if e is InputEventScreenDrag and e.index==orbit:
			heading -= e.relative.x*.006
			pitch = clampf(pitch+e.relative.y*.004,-.055,1.04)

	if mode!="play": return
	if e is InputEventScreenTouch:
		touch(e.index,e.position,e.pressed)
	elif e is InputEventScreenDrag and finger==e.index:
		move_stick(e.position)
	elif e is InputEventMouseButton and e.device!=-1 and e.button_index==MOUSE_BUTTON_LEFT:
		touch(-2,e.position,e.pressed)
	elif e is InputEventMouseMotion and finger==-2:
		move_stick(e.position)

func move_stick(p):
	axis = ((p-stick.position)/80).limit_length()
	stick.queue_redraw()

func touch(id,p,pressed):
	if not pressed:
		if finger==id:
			finger = -1
			axis = Vector2.ZERO
			stick.queue_redraw()
		return
	if p.distance_to(stick.position)<161 and finger==-1:
		finger = id
		move_stick(p)
		get_viewport().set_input_as_handled()
	else:
		for i in 3:
			if buttons[i].visible and buttons[i].get_global_rect().has_point(p):
				get_viewport().set_input_as_handled()
				use_action(i)
				return

func camera_follow():
	shade.visible = stage>0
	shade.position = player.position+Vector3(0,-.59,0)
	shade.rotation.y = player.rotation.y
	if stage>0:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 58
		var zoom := 6.7+stage*.64
		cam.position = player.position+Vector3(0,1.45+zoom*sin(pitch),zoom*cos(pitch)).rotated(Vector3.UP,heading)
		cam.look_at(player.position+Vector3(0,.52,-1.7).rotated(Vector3.UP,heading))
		return
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 14.0-level()*.95
	cam.rotation = Vector3.ZERO
	cam.position = player.position+Vector3(0,24,3.8)
	cam.rotation.x = -atan2(24,3.8)

func guide():
	if notice>0: return
	if defending:
		hint.text = "Ворота %d   •   Налётчики %d   •   Рывок или созыв" % [gate,remaining+raiders.size()]
		return
	if stage==3 and count==TARGETS[3]:
		hint.text = "Все города подключены"
		return
	var diff: Vector3 = bearing(objective())
	diff = diff.rotated(Vector3.UP,-heading)
	var arrows := ["↑","↗","→","↘","↓","↙","←","↖"]
	var arrow = arrows[posmod(roundi(atan2(diff.x,-diff.z)*4/PI),8)]
	hint.text = "%s  %d м   •   %s" % [arrow,ceili(diff.length()),["К берегу","Розовые ягоды","Золотые плоды","Голубые кристаллы"][stage]]
	if stage==0 and level()<3:
		hint.text = "%s  %d м   •   %s" % [arrow,ceili(diff.length()),"Импульс у источника" if dna>=need() else "Собирай планктон"]
	if stage>0:
		for i in sites.size():
			sites[i].get_child(0).visible = i==count
		if stage==3 and count>=2+tech*2: hint.text = "Улучши науку"
		elif diff.length()<2.8 and supplies>=cost(): hint.text = "Нажми «"+ACTION[stage]+"»"

func _process(dt):
	radar.visible = mode=="play"
	if radar.visible: radar.queue_redraw()
	if mode=="song":
		song_frame(dt)
		return
	if mode=="edit":
		clock += dt
		for i in tails.size(): tails[i].rotation.y = sin(clock*6+i)*.4
		return
	if mode!="play": return
	dt = minf(dt,.06)
	clock += dt
	notice -= dt
	cooldown = maxf(0,cooldown-dt)
	pulse_time = maxf(0,pulse_time-dt)
	var length := 3.2 if stage==2 else 5.0
	pulse.visible = pulse_time>length-.5
	if pulse.visible: pulse.scale = Vector3.ONE*maxf(.1,(length-pulse_time)*10)
	grace -= dt
	dash.text = "Рывок" if cooldown<=0 else "%.1f с" % cooldown
	if stage<3:
		buttons[1 if stage==0 else 2].text = ("Импульс" if stage==0 else OTHER[stage]) if pulse_time<=0 else "%.1f с" % pulse_time
	player.visible = grace<=0 or int(clock*10)%3!=0
	var move := axis if finger!=-1 else Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var wish := Vector3(move.x,0,move.y).rotated(Vector3.UP,heading)
	if wish.length()>.05:
		player.rotation.y = lerp_angle(player.rotation.y,atan2(-wish.x,-wish.z),minf(1,dt*15))
	var rushing := cooldown>2.07
	if rushing: wish = -player.basis.z.normalized()*2.9
	if stage>0:
		var north := frame.inverse()*Vector3.UP
		var river := absf(north.z+.092*sin(north.x*14.0)+.044*cos(north.y*18.0))<.042
		if river and not rushing and (hull==0 if stage==3 else design[6]!=0): wish *= .55
		if stage==3:
			wish *= [1.32,1.8 if river else .96,1.17][hull]
			player.position.y = .86 if hull==2 else 0.0
	var bonus: float = [0.0,.54,1.12][design[6]]
	if stage>0: bonus += .26*(pairs-1)
	velocity = velocity.lerp(wish*(4.4+traits[0]*1.1+tech+bonus),minf(1,dt*12))
	if stage>0:
		roll(velocity*dt)
		sky_color()
	else:
		player.position = (player.position+velocity*dt).clamp(Vector3(-33.5,0,-33.5),Vector3(33.5,0,33.5))
	camera_follow()
	for i in tails.size():
		tails[i].rotation.y = sin(clock*11+i)*.35+(i-(tails.size()-1)*.5)*.51
	for i in legs.size():
		var stride := sin(gait+PI*((i+i/pairs)%2))
		legs[i].position.z = float(legs[i].get_meta("rest"))+stride*(.14+.047*design[6])
		legs[i].position.y = -.42+maxf(0,cos(gait+PI*((i+i/pairs)%2)))*.21
	gait += velocity.length()*dt*(2.9-.33*design[2])
	player.rotation.x = -.20 if rushing else .046*sin(gait)*minf(1,velocity.length())
	for j in friends.size():
		friends[j].rotation.y = player.rotation.y
	var lead := player.position
	for f in friends:
		if f.position.distance_to(lead)>1.65: f.position = f.position.move_toward(lead,dt*6)
		lead = f.position
	portal.rotation.y += dt
	world_frame(dt,rushing)
	if mode!="play": return
	guide()
	if stage==0 and level()==3 and GOAL.distance_to(player.position)<1.25:
		complete()
		return
	if brood>0:
		brood -= dt
		if brood<=0:
			colony += 1
			refresh()
			say("В племени новый житель")
	tick += dt
	if stage>=2 and tick>=6:
		tick = 0
		if stage==2:
			supplies += camps.count(0)*2+camps.count(2)
			if colony<2+count*2 and supplies>=cost()+3:
				supplies -= 3
				brood = 4
		else:
			supplies += count*(2 if tech==2 else 1)+city_paths.count(2)+mines.size()*2
		refresh()
	for p in food:
		if p.position.distance_squared_to(player.position)<(2.6 if stage==3 and hull==2 else 1.02):
			p.position = surface(spawn_point()) if stage>0 else spawn_point()
			if stage>0: supplies += 2 if design[4]==1 and stage<3 else 1
			elif level()<3: dna = mini(need(),dna+1)
			if stage>0 or level()==3 or dna%3==0: hp = mini(max_hp(),hp+1)
			refresh()
			save_game()
			if stage==0 and dna>=need(): say("ДНК собрана. Найди источник")
	for f in fish:
		if not f.visible: continue
		var offset: Vector3 = player.position-f.position
		var dist := offset.length()
		if stage==1 and friends.size()>0 and dist<2.8 and pack_wait<=0:
			pack_wait = 7.0-friends.size()
			f.position = spawn_point()
			continue
		if dist<7.2:
			f.rotation.y = lerp_angle(f.rotation.y,atan2(-offset.x,-offset.z),minf(1,dt*3))
		else:
			f.rotation.y += dt*.35
		f.position -= f.basis.z*dt*(3.15 if dist<7.2 else 1.4)
		if stage>0: f.position = surface(f.position)
		if absf(f.position.x)>34 or absf(f.position.z)>34: f.position = spawn_point()
		if dist<1.38*f.scale.x:
			if (rushing and (traits[2]>0 or design[4]==2)) or (stage==0 and f.scale.x<.9+level()*.14):
				f.position = spawn_point()
				if stage>0: supplies += 2
				elif level()<3: dna = mini(need(),dna+1+traits[2])
				refresh()
				save_game()
				if stage==0 and dna>=need(): say("Заряди источник импульсом")
			elif grace<=0 and not rushing:
				hp -= max_hp() if stage==1 and f==fish[0] else 1
				grace = 1.6
				f.position = spawn_point()
				if hp<=0:
					hp = max_hp()
					clear_raid()
					dna = maxi(0,dna-4)
					supplies = maxi(0,supplies-3)
					if stage>0: rotate_map(lair*frame.inverse())
					player.position = Vector3.ZERO
					camera_follow()
					menu("Новая попытка","Возвращение к гнезду. Мутации и постройки сохранены.",[["Возродиться",play]])
				refresh()
				save_game()
				if mode!="play": return

func save_game():
	var cfg := ConfigFile.new()
	cfg.set_value("cell","state",[traits,dna,hp,player.position,stage,count,supplies,tech,design,offsets,camps])
	cfg.set_value("sky","fleet",[hull,mines])
	cfg.set_value("sky","map",[frame,lair,clock])
	cfg.set_value("sky","society",[pairs,legacy,colony,brood,city_paths])
	cfg.save(SAVE)

func load_game():
	var cfg := ConfigFile.new()
	if cfg.load(SAVE)!=OK: return
	var data = cfg.get_value("cell","state")
	var fleet = cfg.get_value("sky","fleet",[0,[]])
	hull = fleet[0]
	mines = fleet[1]
	var map_data = cfg.get_value("sky","map",[Basis.IDENTITY,Basis.IDENTITY,0.0])
	frame = map_data[0]
	lair = map_data[1]
	clock = map_data[2]
	var growth = cfg.get_value("sky","society",[2,[0,0,0],2,0.0,[]])
	pairs = growth[0]
	legacy = growth[1]
	colony = growth[2]
	brood = growth[3]
	city_paths = growth[4]
	traits = data[0]
	dna = data[1]
	hp = data[2]
	player.position = data[3]
	if data.size()>=8:
		stage = data[4]
		count = data[5]
		supplies = data[6]
		tech = data[7]
	if data.size()>=10:
		design = data[8]
		offsets = data[9]
	if data.size()>10: camps = data[10]

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_game()

func landscape():
	vents.clear()
	if stage>0:
		planet = preload("res://planet.gd").new()
		decor.add_child(planet)
		planet.build(stage)
		planet.position = HUB
		planet.basis = frame
		sky_fx = ShaderMaterial.new()
		sky_fx.shader = preload("res://heavens.gdshader")
		env.sky.sky_material = sky_fx
		sky_color()
	else:
		var biome = preload("res://biome.gd").new()
		decor.add_child(biome)
		biome.build(0)
		env.sky.sky_material = ProceduralSkyMaterial.new()
		env.fog_light_color = Color("056487")
		env.fog_density = .006
		sun.light_energy = .84
		sun.rotation_degrees = Vector3(-54,-30,0)
		for i in 3:
			var p := Node3D.new()
			decor.add_child(p)
			p.position = LOCS[i]
			vents.append(p)
			for j in 12:
				blob(p,Vector3(sin(j*PI/6),0,cos(j*PI/6))*1.65,Vector3(.28,.65,.52),GOLD)
			blob(p,Vector3.ZERO,Vector3.ONE*.84,ICE)

func edit_body():
	if defending: clear_raid()
	if is_instance_valid(panel): panel.queue_free()
	for n in [stick,dash,pause,hint,title,health,meter,buttons[1],buttons[2]]: n.hide()
	mode = "edit"
	selected = -1
	origin = player.position
	player.position = Vector3(160,0,0)
	player.rotation = Vector3(0,PI-.28,0)
	player.show()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 4.7
	cam.position = Vector3(158.39,3,7)
	cam.rotation = Vector3(-atan2(3,7),0,0)
	edit_ui = Control.new()
	ui.add_child(edit_ui)
	edit_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edit_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Panel.new()
	edit_ui.add_child(bg)
	bg.add_theme_stylebox_override("panel",box(Color("103248"),30))
	bg.position = Vector2(32,23)
	bg.size = Vector2(470,674)
	var h := label(edit_ui,"EVO   /   Облик",34,MINT)
	h.position = Vector2(63,47)
	rows.clear()
	for i in 7:
		var b := button(edit_ui,"",cycle.bind(i),ICE)
		b.custom_minimum_size = Vector2(0,60)
		b.add_theme_font_size_override("font_size",23)
		b.position = Vector2(55,107+i*71)
		b.size = Vector2(423,61)
		rows.append(b)
	var done := button(edit_ui,"Готово",apply_body)
	done.position = Vector2(55,610)
	done.custom_minimum_size = Vector2(0,66)
	done.size = Vector2(423,66)
	var mid := ui.size.x*.5+248
	var info := label(edit_ui,"",21,Color.WHITE)
	bio = info
	info.position = Vector2(mid-340,20)
	capacity = label(edit_ui,"",21,GOLD)
	capacity.position = Vector2(mid-335,90)
	capacity.size = Vector2(670,40)
	limb_button = button(edit_ui,"",cycle_legs,ICE)
	limb_button.position = Vector2(mid-170,ui.size.y-208)
	limb_button.custom_minimum_size = Vector2(340,65)
	limb_button.add_theme_font_size_override("font_size",22)
	info.size = Vector2(680,70)
	var turn := button(edit_ui,"Вращать",spin_mode,GOLD)
	turn.position = Vector2(mid-248,ui.size.y-123)
	turn.size = Vector2(232,86)
	var randomize_body := button(edit_ui,"Случайно",shuffle_body,ICE)
	randomize_body.position = Vector2(mid+16,ui.size.y-123)
	randomize_body.size = Vector2(232,86)
	draw_options()

func budget() -> int:
	return pairs*2+design[5]*2+design[4]+design[6]+design[3]

func cycle_legs():
	pairs = 1+pairs%3
	build_player()
	draw_options()

func draw_options():
	limb_button.text = "Пар ног на суше   •   %d" % pairs
	capacity.text = "Сложность   %d / %d    •    Мутации расширяют лимит" % [budget(),10+level()*2]
	bio.text = "%s   •   %s   •   %s\nГлаза: обзор %d м   •   Сдвигай детали пальцем" % [["Обаяние","Сбор ×2","Укус рывком"][design[4]],["Плавание","Скорость +0,54","Бег +1,12"][design[6]],["Лёгкий","Защита +1","Защита +2"][design[5]], [22,17,29][design[3]]]
	for i in rows.size():
		var name_text: String = ["Окрас","Тело","Размер","Глаза","Рот","Рога","Конечности"][i]
		rows[i].text = name_text+"   /   "+OPTIONS[i][design[i]]
		for state in ["normal","hover","focus"]:
			rows[i].add_theme_stylebox_override(state,box(GOLD if selected==i else ICE))

func cycle(i):
	selected = i
	design[i] = (design[i]+1)%OPTIONS[i].size()
	if i>=3: player.rotation.y = PI
	draw_options()
	build_player()

func spin_mode():
	selected = -1
	draw_options()

func shuffle_body():
	for i in design.size(): design[i] = randi()%OPTIONS[i].size()
	while budget()>10+level()*2:
		if pairs>1: pairs -= 1
		else: design[5] = 0
	offsets.fill(Vector2.ZERO)
	spin_mode()
	build_player()

func adjust(delta: Vector2):
	if selected<3:
		player.rotation.y += delta.x*.009
	else:
		var lim := Vector2(.31,.17)
		offsets[selected-3] = (offsets[selected-3]+Vector2(-delta.x,-delta.y)*.003).clamp(-lim,lim)
		build_player()

func apply_body():
	if budget()>10+level()*2:
		capacity.text = "Выше лимита. Уменьши число ног или рогов."
		return
	hp = mini(max_hp(),hp)
	edit_ui.queue_free()
	player.position = origin
	player.rotation = Vector3.ZERO
	for n in [title,health,meter]: n.show()
	camera_follow()
	save_game()
	intro()

const LOCS = [Vector3(-23,0,-12),Vector3(24,0,18),Vector3(-12,0,27),Vector3(18,0,-26),Vector3(-27,0,14),Vector3(1,0,-25)]
var vents := []
var sun: DirectionalLight3D
var env: Environment
var radar: Control
var pack_wait := 0.0
var camps := []
var defending := false
var raiders := []
var remaining := 0
var gate := 0
var project := 0
var next_wave := 0.0
var tower := 0.0
var song := []
var played := 0
var beat_clock := 0.0
var answer := 0
var grid := []
var cells := []
var solution := []
var side := 3
var tones := {}

func objective() -> Vector3:
	if stage==0: return GOAL if level()==3 else LOCS[level()]
	return sites[count].position if count<sites.size() else Vector3.ZERO

func make_radar():
	radar = Control.new()
	ui.add_child(radar)
	radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radar.position = Vector2(ui.size.x-244,107)
	radar.set_anchors_preset(Control.PRESET_TOP_RIGHT,false)
	radar.draw.connect(draw_radar)
	radar.hide()
	for l in [title,health,hint]:
		l.add_theme_constant_override("outline_size",6)
		l.add_theme_color_override("font_outline_color",Color("092438"))
	for i in 4:
		var audio := AudioStreamPlayer.new()
		var wave := AudioStreamWAV.new()
		wave.mix_rate = 22050
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		var bytes := PackedByteArray()
		bytes.resize(15434)
		for k in 7717:
			var a: float = TAU*[330,440,554,740][i]*k/22050
			bytes.encode_s16(k*2,int(10500*(sin(a)+.21*sin(2*a))*minf(1,k*.01)*exp(-k*.00068)))
		wave.data = bytes
		audio.stream = wave
		add_child(audio)
		tones[i] = audio

func dot_at(p: Vector3,c: Color,r: float):
	var d := bearing(p).rotated(Vector3.UP,-heading)
	radar.draw_circle(Vector2(d.x,d.z).limit_length(36)*2.1,r,c)

func draw_radar():
	radar.draw_circle(Vector2.ZERO,83,Color("061c32da"))
	radar.draw_arc(Vector2.ZERO,81,0,TAU,64,ICE,2,true)
	radar.draw_arc(Vector2.ZERO,42,0,TAU,48,Color("97fff94c"),1)
	for p in food:
		if p.position.distance_squared_to(player.position)<380: dot_at(p.position,MINT,1.7)
	for f in fish:
		if f.visible and f.position.distance_squared_to(player.position)<[484,289,841][design[3]]: dot_at(f.position,CORAL,3.3)
	for m in beacons:
		if m.position.length()<35: dot_at(m.position,Color("d995ff"),5)
	for r in raiders: dot_at(r.position,Color("ff4141"),5)
	dot_at(objective(),GOLD,6)
	radar.draw_circle(Vector2.ZERO,4,Color.WHITE)

func world_frame(dt,rushing):
	pack_wait -= dt
	if stage==3:
		for i in beacons.size():
			var m = beacons[i]
			if i not in mines and m.position.length()<2:
				mines.append(i)
				for k in m.get_children(): k.material_override=paint[MINT]
				supplies += 4
				refresh()
				save_game()
				say("Рудник открыт  •  +2 каждые 6 секунд")
	if stage==0:
		for i in 3:
			var vent = vents[i]
			vent.visible = i==level()
			vent.rotation.y += dt*.6
			if i==level():
				for j in 3:
					var f = fish[j]
					if f.position.distance_to(vent.position)>6 or f.position.distance_to(vent.position)<2:
						f.position = vent.position+Vector3(3.9,0,0).rotated(Vector3.UP,clock+j*TAU/3)
	if not defending: return
	next_wave -= dt
	tower -= dt
	var center := objective()
	if remaining>0 and next_wave<=0:
		var r := Node3D.new()
		decor.add_child(r)
		r.position = center+Vector3(10,0,0).rotated(Vector3.UP,remaining*2.39+count)
		blob(r,Vector3.ZERO,Vector3(1.34,1,1.56),CORAL)
		for d in [-1,1]:
			eye(r,d)
			blob(r,Vector3(d*.5,.34,0),Vector3(.28,.92,.3),GOLD)
		r.position = surface(r.position)
		r.look_at(center)
		raiders.append(r)
		remaining -= 1
		next_wave = 2.6-count*.24
	for r in raiders.duplicate():
		r.position = surface(r.position.move_toward(center,dt*(1.54+count*.18)))
		if rushing and r.position.distance_to(player.position)<2.6:
			remove_raider(r)
		elif (project==1 or camps.has(1)) and tower<=0 and r.position.distance_to(center)<5:
			tower = 6.8-camps.count(1)*.7
			remove_raider(r)
		elif r.position.distance_to(center)<.91:
			gate -= 1
			if gate==0: colony = maxi(1,colony-1)
			remove_raider(r)
	if gate<=0:
		clear_raid()
		menu("Лагерь разрушен","Еда осталась у тебя. Перехватывай врагов у кольца рывком и созывом.",[["Повторить",start_raid.bind(project)],["Вернуться",play,ICE]])
	elif remaining==0 and raiders.is_empty():
		defending = false
		camps.append(project)
		claim()

func start_raid(kind):
	project = kind
	defending = true
	remaining = 7+count*2
	gate = 3+floori(colony*.5)
	next_wave = 0
	tower = 0
	play()

func remove_raider(r):
	raiders.erase(r)
	r.queue_free()

func clear_raid():
	for r in raiders.duplicate(): remove_raider(r)
	defending = false

func claim():
	if stage==3: city_paths.append(route)
	lair = frame
	supplies -= cost()
	activate(count)
	count += 1
	refresh()
	save_game()
	tones[3].play()
	if count==TARGETS[stage]: complete()
	elif mode!="play": play()

func begin_song():
	song.clear()
	for i in maxi(2,3+count-(1 if design[4]==0 else 0)-(mini(2,legacy[2]) if stage==3 else 0)): song.append(randi_range(0,2))
	replay()

func replay():
	played = 0
	answer = 0
	beat_clock = .42
	menu("Зов стаи","Запомни последовательность",[["Лист",sing.bind(0)],["Вода",sing.bind(1),ICE],["Солнце",sing.bind(2),GOLD],["Выйти",play,CORAL]])
	mode = "song"

func song_frame(dt):
	beat_clock -= dt
	if beat_clock>0 or played>song.size(): return
	var info = panel.get_child(0).get_child(1)
	if played==song.size(): info.text = "Повтори зов кнопками"
	else:
		var n = song[played]
		tones[n].play()
		info.text = "%d   /   %d      •      %s" % [played+1,song.size(),["Лист","Вода","Солнце"][n]]
		info.add_theme_color_override("font_color",[MINT,ICE,GOLD][n])
	beat_clock = .86
	played += 1

func sing(n):
	if played<=song.size() or mode!="song": return
	tones[n].play()
	if n!=song[answer]:
		menu("Попробуй ещё","Слушай ритм и следи за названиями.",[["Повторить зов",replay],["Вернуться",play,ICE]])
		return
	answer += 1
	panel.get_child(0).get_child(1).text = "Верно   %d / %d" % [answer,song.size()]
	if answer==song.size():
		if stage==2: camps.append(2)
		claim()

func flip(k):
	for j in grid.size():
		if absi(j%side-k%side)+absi(floori(j/float(side))-floori(k/float(side)))<=1: grid[j] = not grid[j]

func begin_grid():
	side = 3 if count<3 else 4
	grid.resize(side*side)
	grid.fill(true)
	solution.clear()
	var choices := range(grid.size())
	choices.shuffle()
	for k in choices.slice(0,maxi(2,2+count-mini(2,legacy[1]))):
		flip(k)
		solution.append(k)
	if not grid.has(false):
		flip(0)
		solution = [0]
	grid_menu()

func grid_menu():
	menu("Энергосеть","Зажги все узлы. Нажатие меняет крест из пяти клеток.",[["Подсказка",grid_hint,ICE],["Выйти",play,GOLD]])
	mode = "grid"
	var v = panel.get_child(0)
	var row := CenterContainer.new()
	v.add_child(row)
	v.move_child(row,2)
	var group := GridContainer.new()
	row.add_child(group)
	group.columns = side
	cells.clear()
	for i in grid.size():
		var b := button(group,"",switch_node.bind(i))
		b.custom_minimum_size = Vector2(94,62)
		cells.append(b)
	color_grid()

func color_grid():
	for i in grid.size():
		cells[i].text = "●" if grid[i] else "○"
		for state in ["normal","hover","focus","pressed"]:
			cells[i].add_theme_stylebox_override(state,box(MINT if grid[i] else Color("557496"),12))

func grid_hint():
	if solution.size()>0:
		var b = cells[solution.back()]
		b.text = "✦"
		for state in ["normal","hover","focus"]: b.add_theme_stylebox_override(state,box(GOLD,12))

func switch_node(k):
	if mode!="grid": return
	flip(k)
	tones[k%3].play()
	if k in solution: solution.erase(k)
	else: solution.append(k)
	color_grid()
	if not grid.has(false): claim()
const RADIUS := 56.0
const HUB := Vector3.DOWN*RADIUS
const WORLDS := [Vector3(-.72,.24,-.56),Vector3(.9,-.15,.42),Vector3(-.29,.87,.38),Vector3(.31,.34,-.81),Vector3(-.82,-.51,.3),Vector3(.24,-.89,-.42)]
var frame := Basis.IDENTITY
var lair := Basis.IDENTITY
var pitch := .32
var planet: Node3D
var sky_fx: ShaderMaterial
var gait := 0.0
var paths := []
var bio: Label
var legacy := [0,0,0]
var pairs := 2
var capacity: Label
var limb_button: Button
var route := 0
var city_paths := []
var hull := 0
var mines := []
var beacons := []
var colony := 2
var brood := 0.0

func surface(p: Vector3) -> Vector3:
	return HUB+(p-HUB).normalized()*RADIUS

func bearing(p: Vector3) -> Vector3:
	if stage==0: return p-player.position
	var n := (p-HUB).normalized()
	return Vector3(n.x,0,n.z).normalized()*RADIUS*acos(clampf(n.y,-1,1))

func roll(step: Vector3):
	if step.length_squared()<.00000001: return
	rotate_map(Basis(step.cross(Vector3.UP).normalized(),step.length()/RADIUS))

func rotate_map(change: Basis):
	frame = (change*frame).orthonormalized()
	planet.basis = frame
	for node in sites+beacons:
		node.position = HUB+change*(node.position-HUB)
		node.basis = (change*node.basis).orthonormalized()
	for p in paths: p.position = HUB+change*(p.position-HUB)
	for p in raiders: p.position = HUB+change*(p.position-HUB)
	for p in food:
		p.position = HUB+change*(p.position-HUB)
		if p.position.y < -15: p.position = surface(spawn_point())
	for p in fish:
		if p.visible:
			p.position = HUB+change*(p.position-HUB)
			if p.position.y < -12: p.position = surface(spawn_point())

func sky_color():
	var theta := clock*TAU/144+.87
	var bright := smoothstep(-.26,.45,sin(theta))
	sky_fx.set_shader_parameter("day",bright)
	sky_fx.set_shader_parameter("angle",theta)
	env.fog_light_color = Color("211e49").lerp(Color("acdee8"),bright)
	env.fog_density = .009
	env.fog_sky_affect = .08
	sun.light_energy = .22+.66*bright
	sun.light_color = Color("86a4ff").lerp(Color("ffe7bf"),bright)
	sun.rotation = Vector3(-.46-.62*absf(sin(theta)),theta,0)

func choose_city():
	var price := maxi(6,18-legacy[0]*2)
	menu("Город %d" % (count+1),"Башни упрощают ремонт, союзы сокращают мелодию, фермы дают скидку на торговлю.",[["Восстановить сеть",repair],["Дать концерт",concert,ICE],["Торговать   +%d к цене" % price,trade.bind(price),GOLD],["Назад",play,CORAL]])

func repair():
	route = 0
	begin_grid()

func concert():
	route = 1
	begin_song()

func trade(extra):
	if supplies<cost()+extra:
		play()
		say("Для торговли нужно %d кристаллов" % (cost()+extra))
		return
	supplies -= extra
	route = 2
	claim()

func garage():
	menu("Ангар","Смена корпуса бесплатна. Цвет унаследован от существа.",[["Ровер  •  быстрый на суше",drive.bind(0)],["Катер  •  быстрый на воде",drive.bind(1),ICE],["Планер  •  сбор с высоты",drive.bind(2),GOLD],["Назад",play,CORAL]])

func drive(kind):
	hull = kind
	build_player()
	refresh()
	save_game()
	play()
