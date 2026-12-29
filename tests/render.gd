extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	for i in range(-1,4):
		if i==0: g.apply_body()
		if i>=0:
			g.stage=i
			g.traits=[1,1,1] if i>0 else [0,0,0]
			g.enter()
			g.play()
			g.grace=0
			if i>0:
				g.rotate_map(Basis(Quaternion((g.objective()-g.HUB).normalized(),Vector3.UP)))
				g.roll(Vector3(0,0,4))
				g.clock = 92 if i==3 else 3
				g.pitch = .17
			g.camera_follow()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame=root.get_texture().get_image()
		frame.save_png(OS.get_environment("RUNNER_TEMP")+"/scene%d.png"%(i+1))
	print("RENDER_PASS")
	quit()
