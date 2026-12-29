extends Node3D
const SAVE = "user://tide.cfg"
const MINT = Color("57ffca")
const CORAL = Color("ff6176")
const GOLD = Color("ffcf68")
const ICE = Color("9aecff")
const INK = Color("092438")
const GOAL = Vector3(0,0,-18)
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
var pointer := -1
var target := Vector2.ZERO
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
	var skin := [Color("24cdbc"),Color("33b9eb"),Color("ad82ff"),Color("ff9883")]
	blob(player,Vector3.ZERO,Vector3(1.35,.93,1.63),skin[level()])
	blob(player,Vector3(0,.39,.2),Vector3(.58,.26,.62),MINT)
	for s in [-1,1]:
		eye(player,s)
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
	player.scale = Vector3.ONE*(1+.09*level())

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
	cam.keep_aspect = Camera3D.KEEP_WIDTH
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
	for i in 145:
		var p := Vector3(randf_range(-28,28),-3,randf_range(-33,33))
		var r := randf_range(.18,2.4)
		blob(self,p,Vector3(r,.25,r*.78),[Color("063049"),Color("0a4053"),Color("0c364d")].pick_random())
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
	build_player()
	refresh()
	camera_follow()
	menu("EVO   /   ПРИЛИВ","01    •    КЛЕТКА\n\nВеди пальцем по воде. Собирай зелёный планктон и избегай красных охотников.\n\nТри мутации откроют путь к мелководью.",[["Продолжить" if FileAccess.file_exists(SAVE) else "Начать игру",play]])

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
	title.position = Vector2(32,56)
	health = label(ui,"",28,CORAL)
	health.position = Vector2(32,104)
	pause = button(ui,"Ⅱ",pause_game,ICE)
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.position = Vector2(ui.size.x-116,48)
	pause.size = Vector2(88,86)
	meter = ProgressBar.new()
	ui.add_child(meter)
	meter.position = Vector2(32,157)
	meter.size = Vector2(550,16)
	meter.show_percentage = false
	meter.add_theme_stylebox_override("background",box(INK,8))
	meter.add_theme_stylebox_override("fill",box(MINT,8))
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint = label(ui,"",25,GOLD)
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.size = Vector2(680,50)
	hint.position = Vector2(ui.size.x/2-340,ui.size.y-218)
	dash = button(ui,"Рывок",burst,GOLD)
	dash.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	dash.size = Vector2(265,98)
	dash.position = Vector2(ui.size.x/2-132,ui.size.y-154)

func refresh():
	title.text = "КЛЕТКА   %d / 3      ДНК   %d / %d" % [level(),dna,need()] if level()<3 else "МЕЛКОВОДЬЕ    •    3 / 3"
	health.text = "● ".repeat(hp)+"○ ".repeat(max_hp()-hp)
	meter.max_value = need()
	meter.value = dna if level()<3 else need()
	portal.visible = level()==3
	hint.text = "Собирай зелёный планктон" if level()<3 else ""

func menu(head: String, body: String, actions: Array):
	mode = "menu"
	pointer = -1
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
	center_panel.call_deferred(panel)

func center_panel(p):
	if is_instance_valid(p):
		p.reset_size()
		p.position = (ui.size-p.size)/2
	dash.hide()
	pause.hide()
	hint.hide()

func play():
	if dna>=need() and level()<3:
		evolve()
		return
	if is_instance_valid(panel): panel.queue_free()
	mode = "play"
	dash.show()
	pause.show()
	hint.show()
	grace = 1.5

func pause_game():
	if mode=="play":
		save_game()
		menu("Пауза","Прогресс сохранён.",[["Продолжить",play],["Начать заново",confirm_reset,CORAL]])

func confirm_reset():
	menu("Новая жизнь","Сбросить мутации и собранную ДНК?",[["Вернуться",play],["Сбросить",reset,CORAL]])

func reset():
	traits = [0,0,0]
	dna = 0
	hp = 4
	player.position = Vector3.ZERO
	cooldown = 0
	build_player()
	refresh()
	camera_follow()
	save_game()
	play()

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

func _unhandled_input(e):
	if mode!="play": return
	if e is InputEventScreenTouch:
		if e.pressed and pointer==-1:
			pointer = e.index
			target = e.position
		elif not e.pressed and pointer==e.index:
			pointer = -1
	elif e is InputEventScreenDrag and e.index==pointer:
		target = e.position
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed and pointer==-1:
			pointer = -2
			target = e.position
		elif not e.pressed and pointer==-2:
			pointer = -1
	elif e is InputEventMouseMotion and pointer==-2:
		target = e.position

func camera_follow():
	cam.position = player.position+Vector3.UP*24

func _process(dt):
	if mode!="play": return
	dt = minf(dt,.06)
	clock += dt
	cooldown = maxf(0,cooldown-dt)
	grace -= dt
	dash.text = "Рывок" if cooldown<=0 else "%.1f с" % cooldown
	player.visible = grace<=0 or int(clock*10)%3!=0
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if pointer!=-1:
		axis = ((target-ui.size/2)/95).limit_length()
	var wish := Vector3(axis.x,0,axis.y)
	if wish.length()>.05:
		player.rotation.y = lerp_angle(player.rotation.y,atan2(-wish.x,-wish.z),minf(1,dt*15))
	var rushing := cooldown>2.07
	if rushing: wish = -player.basis.z.normalized()*2.9
	velocity = velocity.lerp(wish*(4.4+traits[0]*1.1),minf(1,dt*12))
	player.position = (player.position+velocity*dt).clamp(Vector3(-18.7,0,-18.7),Vector3(18.7,0,18.7))
	camera_follow()
	for i in tails.size():
		tails[i].rotation.y = sin(clock*11+i)*.35+(i-(tails.size()-1)*.5)*.51
	portal.rotation.y += dt
	if level()==3:
		var diff := GOAL-player.position
		var arrows := ["↑","↗","→","↘","↓","↙","←","↖"]
		hint.text = "%s   Золотое кольцо   •   %d м" % [arrows[posmod(roundi(atan2(diff.x,-diff.z)*4/PI),8)],ceili(diff.length())]
		if diff.length()<1.25:
			menu("Мелководье","Первая глава пройдена!\n\nЖгутики   %d     Панцирь   %d     Шипы   %d\n\nТвоя клетка готова к жизни на суше." % traits,[["Новая жизнь",reset]])
			return
	for p in food:
		if p.position.distance_squared_to(player.position)<1.02:
			p.position = spawn_point()
			if level()<3: dna += 1
			if level()==3 or dna%3==0: hp = mini(max_hp(),hp+1)
			refresh()
			save_game()
			if dna>=need():
				evolve()
				return
	for f in fish:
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
				if level()<3: dna = mini(need(),dna+1+traits[2])
				refresh()
				save_game()
				if dna>=need():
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
					menu("Новая попытка","Клетка погибла. Мутации сохранены, запас ДНК потерян.",[["Возродиться",play]])
				refresh()
				save_game()
				if mode!="play": return

func save_game():
	var cfg := ConfigFile.new()
	cfg.set_value("cell","state",[traits,dna,hp,player.position])
	cfg.save(SAVE)

func load_game():
	var cfg := ConfigFile.new()
	if cfg.load(SAVE)!=OK: return
	var data = cfg.get_value("cell","state")
	traits = data[0]
	dna = data[1]
	hp = data[2]
	player.position = data[3]

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_game()
