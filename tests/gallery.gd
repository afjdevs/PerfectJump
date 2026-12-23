extends SceneTree

func _initialize():
	call_deferred("render")

func render():
	var stage := Stage.new()
	root.add_child(stage)
	stage.home = false
	stage.stand.visible = false
	stage.hero.visible = false
	stage.camera.size = 32
	for id in 50:
		var piece := MeshInstance3D.new()
		piece.mesh = Catalog.mesh(id)
		stage.add_child(piece)
		piece.position = stage.camera.basis.x*((id%10-4.5)*3.17)+stage.camera.basis.y*((2-id/10)*3.23+0.38)
	for dark in [false,true]:
		stage.theme(dark,0)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/gallery-%s.png"%dark)
	quit()
