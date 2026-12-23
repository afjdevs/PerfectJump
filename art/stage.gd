class_name Stage
extends Node3D

var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var env := Environment.new()
var hero := Mascot.new()
var pieces := {}
var start_focus := Vector2.ZERO
var pitch := deg_to_rad(Balance.PITCH)
var home := true
var clock := 0.0
var stand := MeshInstance3D.new()

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.rotation = Vector3(-pitch,PI/4,0)
	camera.environment = env
	camera.far = 125
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f4f6ff")
	add_child(sun)
	sun.rotation = Vector3(deg_to_rad(-48),deg_to_rad(86),0)
	sun.light_color = Color("fff2df")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 75
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_opacity = 0.52
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 0.7
	var fill := DirectionalLight3D.new()
	fill.rotation = Vector3(-0.4,-0.34,0)
	fill.light_color = Color("d7e4ff")
	fill.light_energy = 0.16
	add_child(fill)
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = PlaneMesh.new()
	floor_mesh.mesh.size = Vector2(110,110)
	floor_mesh.position.y = -2.16
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode shadow_to_opacity; void fragment(){ALBEDO=vec3(0.06,0.09,0.16); ALPHA=0.42;}"
	var receiver := ShaderMaterial.new()
	receiver.shader = shader
	floor_mesh.material_override = receiver
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_mesh)
	add_child(hero)
	add_child(stand)
	stand.mesh = Catalog.mesh(0)
	stand.scale = Vector3(1.12,1.2,1.12)
	theme(false,0)
	showcase(true)

func theme(dark: bool, color: int) -> void:
	env.background_color = Color("20242b" if dark else "f4f4f2")
	env.ambient_light_energy = 0.41 if dark else 0.46
	sun.light_energy = 0.56 if dark else 0.59
	hero.paint.albedo_color = Color(Balance.PALETTE[color])

func pan(center: Vector2) -> void:
	camera.position = camera.basis.z*40 + Vector3(center.y+center.x,0,center.y-center.x)*sqrt(0.5)

func showcase(enabled: bool) -> void:
	home = enabled
	stand.visible = home
	hero.visible = true
	camera.size = 6.9 if home else Balance.WIDTH
	if home:
		for piece in pieces.values():
			piece.queue_free()
		pieces.clear()
		pan(Vector2.ZERO)
		hero.position = Vector3.ZERO
		hero.rotation.y = 0.5
		hero.pose(clock,0,0,0,0)

func _process(delta: float) -> void:
	clock += delta
	if home:
		hero.pose(clock,0,0,0,0)
		hero.rotation.y = 0.56+0.24*sin(clock*1.3)

func sync(route: Route, offset := Vector2.ZERO) -> void:
	if home:
		showcase(false)
		pan(route.focus)
	var first := route.score+2-route.blocks.size()
	for key in pieces.keys():
		if key < first or key > route.score+1:
			pieces[key].queue_free()
			pieces.erase(key)
	for i in route.blocks.size():
		var b: Dictionary = route.blocks[i]
		var key := first+i
		if not pieces.has(key):
			var node := MeshInstance3D.new()
			add_child(node)
			pieces[key] = node
		var piece: MeshInstance3D = pieces[key]
		piece.mesh = Catalog.mesh(b.model)
		piece.position = Vector3(b.pos.x,0,b.pos.y)
		piece.scale = Vector3(b.radius,1,b.radius)
	if offset == Vector2.ZERO:
		start_focus = route.focus
	else:
		start_focus -= Vector2(Route.across(offset),Route.depth(offset))
	update_pose(route,0,0,0 if offset == Vector2.ZERO else 1,0,Vector2.ZERO)

func update_pose(route: Route, charge: float, flight: float, settling: float, fall: float, end: Vector2) -> void:
	var pos := Balance.trajectory(route.feet,end,flight)
	var squash := 0.0
	if settling > 0:
		var q := 1-settling
		squash = sin(PI*minf(1,q*2.5))
		var drop := minf(1,q/0.8)
		pieces[route.score+1].position.y = 10*(1-drop*drop)
		if q>0.8:
			pieces[route.score+1].position.y = 0.08*sin((q-0.8)*5*PI)
		pan(start_focus.lerp(route.focus,smoothstep(0,1,q)))
	else:
		start_focus = route.focus
		pan(route.focus)
		pieces[route.score+1].position.y = 0
	var sink := 0.17*charge+0.1*squash
	var piece: MeshInstance3D = pieces[route.score]
	piece.scale.y = 1-sink
	piece.position.y = -sink
	hero.position = pos-Vector3.UP*(sink+30*fall*fall)
	var dir: Vector2 = route.target.pos-route.feet
	hero.rotation.y = atan2(dir.x,dir.y)
	hero.pose(clock,charge,flight,squash,fall)
