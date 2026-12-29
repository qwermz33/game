extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	root.size = Vector2i(1280,720)
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	assert(g.mode=="edit")
	assert(g.rows.size()==7)
	if OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(1)
		return
	for i in 7: g.cycle(i)
	g.adjust(Vector2(24,18))
	var expected = g.design.duplicate()
	g.apply_body()
	await process_frame
	g.load_game()
	assert(g.design==expected and g.offsets[3]!=Vector2.ZERO)
	g.play()
	await process_frame
	assert(g.radar.position.x<g.ui.size.x and g.radar.position.x>0)
	g.touch(0,g.stick.position+Vector2(70,0),true)
	g.touch(1,g.dash.position+Vector2(50,50),true)
	assert(g.axis.x>0.8 and g.cooldown>2 and g.finger==0)
	g.touch(0,Vector2.ZERO,false)
	g.cooldown=0
	g.set_process(false)
	await process_frame
	for i in 3:
		for j in g.need():
			g.grace = 1
			g.food[0].position = g.player.position
			g._process(.01)
		assert(g.dna==g.need())
		g.player.position = g.objective()
		g.pulse_time=0
		g.use_action(1)
		assert(g.mode=="menu")
		g.mutate(i)
		await process_frame
	assert(g.level()==3)
	g.traits = [0,0,0]
	g.load_game()
	assert(g.level()==3 and g.hp==g.max_hp())
	g.burst()
	g.fish[0].position = g.player.position
	g._process(.02)
	assert(g.fish[0].position.distance_to(g.player.position)>3)
	g.player.position = g.GOAL
	g._process(.01)
	assert(g.mode=="menu")
	await process_frame
	for stage in [1,2,3]:
		g.advance()
		await process_frame
		print("stage ",stage,g.panel.get_rect(),g.buttons[1].get_rect())
		assert(g.stage==stage and g.panel.position.y>0)
		g.play()
		await process_frame
		assert(g.stick.visible and g.buttons[2].visible)
		var home = g.objective()
		for step in 90: g.roll(Vector3.FORWARD*g.RADIUS*TAU/90)
		assert(home.distance_to(g.objective())<.01)
		for i in g.TARGETS[stage]:
			g.rotate_map(Basis(Quaternion((g.objective()-g.HUB).normalized(),Vector3.UP)))
			if stage==3 and i in [2,4]:
				g.supplies = 6
				g.use_action(2)
			g.supplies = g.cost()
			g.use_action(1)
			await process_frame
			print("Challenge ",stage,i,g.panel.get_rect())
			assert(g.panel.position.y>=0)
			if stage==1 or (stage==2 and i==2) or (stage==3 and i==1):
				if stage==2: g.begin_song()
				if stage==3: g.concert()
				for k in g.song.size()+1: g.song_frame(1)
				for k in g.song: g.sing(k)
			elif stage==2:
				g.start_raid(i%2)
				for step in 1200:
					if not g.defending: break
					g.world_frame(.05,true)
			else:
				if i==2:
					g.supplies += 18
					g.trade(18)
					assert(g.count==3)
					continue
				g.repair()
				g.grid_hint()
				for k in g.solution.duplicate(): g.switch_node(k)
			assert(g.count==i+1)
			g.load_game()
			if i==1: g.setup()
			await process_frame
			assert(g.stage==stage and g.count==i+1)
			if i+1<g.TARGETS[stage]: g._process(.01)
		assert(g.mode=="menu")
	assert(g.tech==2)
	g.garage()
	g.drive(2)
	g.load_game()
	assert(g.hull==2)
	assert(g.legacy==[2,2,1] and g.city_paths.has(2) and g.city_paths.has(1))
	print("EVO_PASS ",g.panel.get_rect())
	quit()
