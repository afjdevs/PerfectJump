extends SceneTree

# Pick reproducible routes containing successive architectural platforms.
# Play both jumps through the game session, including its persistence callbacks.
func _initialize():
	call_deferred("capture")

func capture():
	root.size = Vector2i(720,1280)
	var app = load("res://main.tscn").instantiate()
	app.save_path = "user://pedestals-"+str(Time.get_ticks_usec())
	root.add_child(app)
	await process_frame
	app.set_process(false)
	var seeds := {50:27424,52:11280,54:30751,56:8905,58:13398}
	for first in seeds:
		app.action("again")
		var session: Session = app.game
		var route := session.route
		route.start(seeds[first],app.ratio())
		assert(route.score==0 and route.target.model==first)
		app.archive.save(route,null,true)
		app.stage.sync(route)
		for i in 2:
			session.press(1,0)
			session.release(1,roundi(route.target.pos.length()/Balance.SPEED*1000000))
			session.tick(Balance.FLIGHT)
			session.tick(Balance.SETTLE)
			session.draw(app.stage,0)
		assert(route.score==2 and route.current.model==first+1)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/pedestal-%s.png"%first)
		app.action("theme")
	quit()
