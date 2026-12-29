extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	root.size = Vector2i(720,1280)
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	print(g.ui.size, " panel ",g.panel.get_rect())
	assert(g.panel.position.x>=0 and g.panel.position.y>=0)
	if OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(1)
		return
	g.reset()
	g.set_process(false)
	await process_frame
	for i in 3:
		for j in g.need():
			g.food[0].position = g.player.position
			g._process(.01)
		assert(g.mode=="menu")
		g.mutate(i)
		await process_frame
	assert(g.level()==3)
	g.traits = [0,0,0]
	g.load_game()
	assert(g.level()==3 and g.hp==6)
	g.burst()
	g.fish[0].position = g.player.position
	g._process(.02)
	assert(g.fish[0].position.distance_to(g.player.position)>3)
	g.player.position = g.GOAL
	g._process(.01)
	assert(g.mode=="menu")
	await process_frame
	print("EVO_PASS ",g.panel.get_rect())
	quit()
