extends SceneTree

# Comparative desktop renders. Same deterministic scene across dimensions.
var app
var output := "res://build/"

func _initialize():
	call_deferred("record")

func snap(label):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output+label+".png")

func record():
	app = load("res://main.tscn").instantiate()
	app.save_path = "user://frames-"+str(Time.get_ticks_usec())
	root.add_child(app)
	await create_timer(0.3).timeout
	for dimensions in [Vector2i(576,768),Vector2i(432,960),Vector2i(432,768)]:
		root.size = dimensions
		await create_timer(0.2).timeout
		await snap("home-"+str(dimensions.y)+"-"+str(dimensions.x))
	app.action("play")
	app.set_process(false)
	var game: Session = app.game
	var r := Route.new()
	r.start(4563,1.77778)
	app.archive.save(r,null,true)
	game.route = r
	app.stage.sync(r)
	game.press(0,0)
	var seconds: float = r.target.pos.length()/Balance.SPEED
	game.draw(app.stage,int(seconds*1000000))
	await snap("charge")
	game.release(0,int(seconds*1000000))
	for i in 4:
		game.tick(Balance.FLIGHT/4)
		game.draw(app.stage,0)
		await snap("flight"+str(i))
	for i in 5:
		game.tick(Balance.SETTLE/5)
		game.draw(app.stage,0)
		await snap("settle"+str(i))
	app.action("theme")
	for dimensions in [Vector2i(576,768),Vector2i(432,960),Vector2i(432,768)]:
		root.size = dimensions
		await create_timer(0.2).timeout
		await snap("game-"+str(dimensions.y)+"-"+str(dimensions.x))
	quit()
