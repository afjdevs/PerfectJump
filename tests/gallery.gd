extends SceneTree

const CELL := 260
const SPACING := 3.6

func _initialize():
	call_deferred("render")

func render():
	await sheet(50,false,"new")
	await sheet(0,false,"false")
	await sheet(0,true,"true")
	quit()

func sheet(first: int, dark: bool, suffix: String):
	var rows := (Footprint.COUNT-first)/10
	var view := SubViewport.new()
	view.own_world_3d = true
	view.size = Vector2i(10,rows)*CELL
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(view)
	var stage := Stage.new()
	view.add_child(stage)
	stage.home = false
	stage.stand.visible = false
	stage.hero.visible = false
	stage.camera.size = SPACING*10
	stage.theme(dark,0)
	var font := FontVariation.new()
	font.base_font = Overlay.FONT
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"):800}
	for id in range(first,Footprint.COUNT):
		var piece := MeshInstance3D.new()
		piece.mesh = Catalog.mesh(id)
		stage.add_child(piece)
		var col := id%10
		var row := (id-first)/10
		var center := (rows-1)*0.5-row
		var shift := -piece.mesh.get_aabb().get_center().y*cos(stage.pitch)
		piece.position = stage.camera.basis.x*((col-4.5)*SPACING)+stage.camera.basis.y*(center*SPACING+shift+0.23)
		var label := Label.new()
		label.text = "%02d   %s"%[id,Catalog.NAMES[id]]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_override("font",font)
		label.add_theme_font_size_override("font_size",20)
		label.add_theme_color_override("font_color",Color("f4f4f6" if dark else "30343b"))
		label.position = Vector2(col*CELL,(row+1)*CELL-36)
		label.size.x = CELL
		view.add_child(label)
	await process_frame
	await RenderingServer.frame_post_draw
	var result := view.get_texture().get_image().save_png("res://build/gallery-"+suffix+".png")
	assert(result==OK)
	view.free()
