extends Node3D
const SAVE = "user://tide.cfg"
const MINT = Color("57ffca")
const CORAL = Color("ff6176")
const GOLD = Color("ffcf68")
const ICE = Color("9aecff")
const INK = Color("092438")
const GOAL = Vector3(0,0,-18)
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
var floor_mat := StandardMaterial3D.new()
const NAMES = ["Клетка","Существо","Племя","Цивилизация"]
const TASKS = ["Собирай планктон и выбери три мутации. Импульс отгоняет охотников. После третьей мутации плыви к золотому кольцу.","Собери 3 ягоды и подойди к золотому кольцу. Кнопкой «Дружба» позови зверька в стаю. Найди троих. Крик отпугивает хищников.","Собирай древесину и строй на золотых площадках. Каждая хижина даёт древесину. Созыв отправляет племя за ближайшими ресурсами.","Собирай энергию. Развивай технологии и соединяй города у золотых колец. Города дают энергию. Нужны 4 города и 2 технологии."]
const ITEMS = ["ДНК","Ягоды","Дерево","Энергия"]
const TARGETS = [3,3,3,4]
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
		mat.emission = tint * 0.24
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
		player.scale = Vector3.ONE
		return
	var skin := Color(PALETTE[design[0]])
	var shape: Vector3 = [Vector3(1.35,1.15,1.68),Vector3(1.58,1.52,1.55),Vector3(1.08,1.08,2.12)][design[1]]
	blob(player,Vector3.ZERO,shape,skin)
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
			for b in [-1,1]:
				legs.append(blob(player,Vector3(s*.53,-.42,b*.54),Vector3(.51,.65,.64),skin.darkened(.24)))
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
	var p := Vector3(randf_range(-18,18),0,randf_range(-18,18))
	while p.distance_to(player.position)<4:
		p = Vector3(randf_range(-18,18),0,randf_range(-18,18))
	return p

func _ready():
	randomize()
	sphere.radial_segments = 12
	sphere.rings = 6
	cam = Camera3D.new()
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 13
	cam.rotation.x = -PI/2
	cam.position.y = 24
	var light := DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-54,-30,0)
	light.light_energy = 1.3
	var world := WorldEnvironment.new()
	add_child(world)
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("98c5ef")
	world.environment.ambient_light_energy = .66
	player = Node3D.new()
	add_child(player)
	shade = blob(self,Vector3.ZERO,Vector3(1.7,.035,1.9),Color("163330"))
	add_child(decor)
	add_child(pulse)
	for i in 24:
		blob(pulse,Vector3(sin(i*TAU/24),0,cos(i*TAU/24)),Vector3.ONE*.065,ICE)
	pulse.hide()
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.scale = Vector3(60,1,60)
	ground.material_override = floor_mat
	ground.position.y = -2
	add_child(ground)
	for s in [-1,1]:
		for i in 39:
			for flip in [false,true]:
				var p := Vector3(i-19,-.7,s*19.6)
				if flip: p = Vector3(p.z,p.y,p.x)
				blob(self,p,Vector3(1.55,1.4,1.54),Color("146073"))
	for i in 94:
		var seedling := blob(self,spawn_point(),Vector3(.34,.32,.43),MINT)
		food.append(seedling)
	for i in 6:
		food[i].position = Vector3(sin(i*1.04)*3,0,cos(i*1.04)*3)
	for i in 13:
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
	load_game()
	setup()
	if FileAccess.file_exists(SAVE): intro()
	else: edit_body()

func level() -> int:
	return traits[0]+traits[1]+traits[2]

func need() -> int:
	return 5+level()*3

func max_hp() -> int:
	return 4+2*traits[1]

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
	title = label(ui,"",27,Color.WHITE)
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
	hint = label(ui,"",24,GOLD)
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
	if stage==3: health.text = "Технологии  %d / 2" % tech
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
	if stage==0 and dna>=need() and level()<3:
		evolve()
		return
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
			menu("Пауза","Прогресс сохранён.",[["Продолжить",play],["Начать заново",confirm_reset,CORAL]])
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
	heading = 0
	orbit = -1
	for c in decor.get_children(): c.queue_free()
	landscape()
	friends.clear()
	sites.clear()
	build_player()
	floor_mat.albedo_color = Color(["06334b","206246","645639","253c56"][stage])
	for i in 115:
		var p := Vector3(randf_range(-24,24),-1.6,randf_range(-24,24))
		if stage==3:
			if i<11:
				block(decor,Vector3(i*4-20,-1.7,0),Vector3(.32,.08,39),INK)
				block(decor,Vector3(0,-1.7,i*4-20),Vector3(39,.08,.32),INK)
		else:
			blob(decor,p,Vector3(randf_range(.3,2.4),.15,1.3),Color(["0a4760","347957","84633f"][stage]))
			if stage>0 and i%4==0:
				blob(decor,p+Vector3.UP*.5,Vector3(1.7,1.6,1.7),Color("134638"))
				blob(decor,p+Vector3.UP*1.1,Vector3.ONE,Color("378657"))
	for i in food.size():
		var f = food[i]
		f.position = spawn_point()
		if i<6: f.position = Vector3(sin(i*1.04)*3,0,cos(i*1.04)*3)
		f.scale = [Vector3(.34,.32,.43),Vector3.ONE*.52,Vector3(.39,.5,.92),Vector3(.46,.64,.6)][stage]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [MINT,Color("ffb4f8"),Color("ffbd61"),ICE][stage]
		mat.emission_enabled = true
		mat.emission = mat.albedo_color*.43
		f.material_override = mat
	for i in fish.size():
		fish[i].visible = i<[13,9,6,0][stage]
		fish[i].position = spawn_point()
	if stage>0:
		for i in TARGETS[stage]:
			var site := Node3D.new()
			decor.add_child(site)
			site.position = [Vector3(-8,0,-6),Vector3(10,0,-9),Vector3(3,0,12),Vector3(-13,0,9)][i]
			sites.append(site)
			var ring := Node3D.new()
			site.add_child(ring)
			ring.visible = i==count
			for k in 16:
				blob(ring,Vector3(sin(k*PI/8),0,cos(k*PI/8))*1.6,Vector3.ONE*.29,GOLD)
			if stage==1:
				blob(site,Vector3.ZERO,Vector3(1.25,1,1.46),ICE)
				for s in [-1,1]: eye(site,s)
			if stage==3:
				for j in 3:
					var v := Vector3((j-1)*.76,0,(j%2)*.84-.35)
					block(site,v,Vector3(.69,1+j*.35,1.04),Color("8b9db6"))
					block(site,v+Vector3.UP*(.56+j*.18),Vector3(.48,.1,.76),ICE)
			if i<count: activate(i)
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
		friends.append(site)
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
		roof.material_override = paint[CORAL]
		for s in [-1,1]:
			blob(site,Vector3(1.4*s,0,1.1),Vector3.ONE*.64,MINT)
	else:
		var v: Vector3 = site.position
		block(decor,v*.5+Vector3.DOWN,Vector3(.24,.12,v.length()),MINT)
		decor.get_child(-1).rotation.y = atan2(v.x,v.z)
		blob(site,Vector3.UP*1.6,Vector3.ONE*.83,MINT)

func enter():
	count = 0
	supplies = 0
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
		menu("%02d   /   %s" % [stage+1,NAMES[stage]],TASKS[stage]+"\n\nСлева — джойстик. Справа — способности.",[["В путь",play]])

func complete():
	if stage==3:
		menu("Мир объединён","Ты прошёл четыре эпохи. Все города подключены к общей сети!\n\nЭнергия в запасе — %d" % supplies,[["Новая эволюция",confirm_reset],["Исследовать мир",play,ICE]])
	else:
		menu("Этап пройден",["Твоя клетка готова выйти на берег.","Стая готова основать поселение.","Поселение выросло в город."][stage],[["Дальше   •   "+NAMES[stage+1],advance]])

func cost() -> int:
	return [0,3,5+count,5+count*2][stage]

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
		if stage==3 and count>=tech+2:
			say("Сначала улучши науку")
			return
		if supplies<cost():
			say("Не хватает ресурсов: %d" % (cost()-supplies))
			return
		if player.position.distance_to(sites[count].position)>2.8:
			say("Подойди к отмеченному кольцу")
			return
		supplies -= cost()
		activate(count)
		count += 1
		refresh()
		save_game()
		if count==TARGETS[stage]: complete()
	elif stage==3:
		if tech>=2: return
		if supplies<4+2*tech:
			say("Собери ещё энергии")
			return
		supplies -= 4+2*tech
		tech += 1
		refresh()
		save_game()
		say("Ускорение транспорта" if tech==1 else "Двойная выработка энергии")
	elif pulse_time<=0:
		pulse_time = 5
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
	shade.position = player.position+Vector3(0,-1.52,0)
	shade.rotation.y = player.rotation.y
	if stage>0:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 58
		cam.position = player.position+Vector3(0,6.6,8.2).rotated(Vector3.UP,heading)
		cam.look_at(player.position+Vector3(0,0,-1.7).rotated(Vector3.UP,heading))
		return
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 13
	cam.rotation = Vector3.ZERO
	cam.position = player.position+Vector3(0,24,3.8)
	cam.rotation.x = -atan2(24,3.8)

func guide():
	if notice>0: return
	if stage==0 and level()<3:
		hint.text = "Собирай зелёный планктон"
		return
	if stage==3 and count==4:
		hint.text = "Все города подключены"
		return
	var diff: Vector3 = (GOAL if stage==0 else sites[count].position)-player.position
	diff = diff.rotated(Vector3.UP,-heading)
	var arrows := ["↑","↗","→","↘","↓","↙","←","↖"]
	var arrow = arrows[posmod(roundi(atan2(diff.x,-diff.z)*4/PI),8)]
	hint.text = "%s  %d м   •   %s" % [arrow,ceili(diff.length()),["К берегу","Розовые ягоды","Оранжевые брёвна","Голубая энергия"][stage]]
	if stage>0:
		for i in sites.size():
			sites[i].get_child(0).visible = i==count
		if stage==3 and count>=tech+2: hint.text = "Улучши науку"
		elif diff.length()<2.8 and supplies>=cost(): hint.text = "Нажми «"+ACTION[stage]+"»"

func _process(dt):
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
	pulse.visible = pulse_time>4.5
	if pulse.visible: pulse.scale = Vector3.ONE*maxf(.1,(5-pulse_time)*10)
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
	velocity = velocity.lerp(wish*(4.4+traits[0]*1.1+tech),minf(1,dt*12))
	player.position = (player.position+velocity*dt).clamp(Vector3(-18.7,0,-18.7),Vector3(18.7,0,18.7))
	camera_follow()
	for i in tails.size():
		tails[i].rotation.y = sin(clock*11+i)*.35+(i-(tails.size()-1)*.5)*.51
	for i in legs.size():
		legs[i].position.z = (.54 if i%2 else -.54)+sin(clock*14+i*2)*.18*minf(1,velocity.length())
	var lead := player.position
	for f in friends:
		if f.position.distance_to(lead)>1.65: f.position = f.position.move_toward(lead,dt*6)
		lead = f.position
	portal.rotation.y += dt
	guide()
	if stage==0 and level()==3 and GOAL.distance_to(player.position)<1.25:
		complete()
		return
	tick += dt
	if stage>=2 and tick>=6:
		tick = 0
		supplies += count*(2 if tech==2 else 1)
		refresh()
	for p in food:
		if p.position.distance_squared_to(player.position)<1.02:
			p.position = spawn_point()
			if stage>0: supplies += 1
			elif level()<3: dna += 1
			if stage>0 or level()==3 or dna%3==0: hp = mini(max_hp(),hp+1)
			refresh()
			save_game()
			if stage==0 and dna>=need():
				evolve()
				return
	for f in fish:
		if not f.visible: continue
		var offset: Vector3 = player.position-f.position
		var dist := offset.length()
		if dist<5.2:
			f.rotation.y = lerp_angle(f.rotation.y,atan2(-offset.x,-offset.z),minf(1,dt*3))
		else:
			f.rotation.y += dt*.35
		f.position -= f.basis.z*dt*(2.25 if dist<5.2 else 1.1)
		if absf(f.position.x)>19 or absf(f.position.z)>19: f.position = spawn_point()
		if dist<1.38:
			if rushing and traits[2]>0:
				f.position = spawn_point()
				if stage>0: supplies += 2
				elif level()<3: dna = mini(need(),dna+1+traits[2])
				refresh()
				save_game()
				if stage==0 and dna>=need():
					evolve()
					return
			elif grace<=0 and not rushing:
				hp -= 1
				grace = 1.6
				f.position = spawn_point()
				if hp<=0:
					hp = max_hp()
					dna = 0
					player.position = Vector3.ZERO
					camera_follow()
					menu("Новая попытка","Возвращение в центр. Мутации и постройки сохранены.",[["Возродиться",play]])
				refresh()
				save_game()
				if mode!="play": return

func save_game():
	var cfg := ConfigFile.new()
	cfg.set_value("cell","state",[traits,dna,hp,player.position,stage,count,supplies,tech,design,offsets])
	cfg.save(SAVE)

func load_game():
	var cfg := ConfigFile.new()
	if cfg.load(SAVE)!=OK: return
	var data = cfg.get_value("cell","state")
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

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_game()

func landscape():
	if stage==0: return
	for i in 36:
		var theta := TAU*i/36
		var m := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.radial_segments = 7
		cone.bottom_radius = randf_range(3.2,5.1)
		cone.top_radius = .38
		cone.height = randf_range(3.0,8.0)
		m.mesh = cone
		decor.add_child(m)
		m.position = Vector3(sin(theta)*29,cone.height*.5-2,cos(theta)*29)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("416378").lightened(randf_range(.0,.2))
		m.material_override = mat
	for i in 40:
		var x := i-20.0
		blob(decor,Vector3(x,-1.89,4.0+sin(x*.3)*2),Vector3(2.5,.15,2.4),Color("2faace"))
	for x in [-12,0,12]:
		block(decor,Vector3(x,-1.7,4.0+sin(x*.3)*2),Vector3(2,.2,3.8),Color("ca905d"))

func edit_body():
	if is_instance_valid(panel): panel.queue_free()
	for n in [stick,dash,pause,hint,title,health,meter,buttons[1],buttons[2]]: n.hide()
	mode = "edit"
	selected = -1
	origin = player.position
	player.position = Vector3(100,0,0)
	player.rotation = Vector3(0,PI-.28,0)
	player.show()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 4.7
	cam.position = Vector3(98.39,3,7)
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
	var info := label(edit_ui,"Нажми на строку, чтобы сменить вариант.\nВеди по модели, чтобы сдвинуть выбранную деталь.",21,Color.WHITE)
	info.position = Vector2(mid-340,52)
	info.size = Vector2(680,70)
	var turn := button(edit_ui,"Вращать",spin_mode,GOLD)
	turn.position = Vector2(mid-248,ui.size.y-123)
	turn.size = Vector2(232,86)
	var randomize_body := button(edit_ui,"Случайно",shuffle_body,ICE)
	randomize_body.position = Vector2(mid+16,ui.size.y-123)
	randomize_body.size = Vector2(232,86)
	draw_options()

func draw_options():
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
	edit_ui.queue_free()
	player.position = origin
	player.rotation = Vector3.ZERO
	for n in [title,health,meter]: n.show()
	camera_follow()
	save_game()
	intro()
