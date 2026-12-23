extends SceneTree

var app

func _initialize():
	call_deferred("start")

func screen(label: String):
	for i in 4:
		await process_frame
	await create_timer(0.18).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+label+".png")

func start():
	app = load("res://main.tscn").instantiate()
	app.save_path = "user://screens-"+str(Time.get_ticks_usec())
	root.add_child(app)
	await screen("home")
	for suffix in ["","-dark"]:
		app.action("credits")
		await screen("credits"+suffix)
		app.action("licenses")
		await screen("licenses"+suffix)
		app.action("license4")
		await screen("sqlite"+suffix)
		app.action("home")
		app.action("theme")
	app.action("privacy")
	await screen("privacy")
	app.action("license0")
	await screen("license")
	app.action("home")
	app.action("color")
	await screen("color")
	app.action("home")
	app.action("play")
	await screen("first")
	app.game.press(1,0)
	app.game.release(1,int(app.game.route.target.pos.length()/Balance.SPEED*1000000))
	await create_timer(1.2).timeout
	await screen("play")
	app.action("theme")
	await screen("dark")
	app.action("exit")
	await screen("saved")
	app.action("play")
	app.game.press(1,0)
	app.game.release(1,2000)
	await create_timer(1.25).timeout
	await screen("over")
	app.action("home")
	app.action("statistics")
	await screen("stats")
	quit()
