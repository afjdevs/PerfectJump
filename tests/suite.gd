extends SceneTree

var checks := 0
var fails := 0
var prefix := "user://qa-"+Crypto.new().generate_random_bytes(8).hex_encode()

func check(value: bool, detail: String) -> void:
	checks += 1
	if not value:
		fails += 1
		if fails<12:
			push_error(detail)

func _initialize():
	call_deferred("run")

func run():
	var started := Time.get_ticks_msec()
	distribution()
	replay()
	paths()
	catalog()
	compatibility()
	persistence()
	print("peak_before_interface_bytes=",OS.get_static_memory_peak_usage())
	await interface_test()
	print("checks=",checks," failures=",fails," elapsed_ms=",Time.get_ticks_msec()-started," peak_static_bytes=",OS.get_static_memory_peak_usage())
	if not fails:
		print("PERFECT_JUMP_TESTS_OK")
	quit(int(fails>0))

func distribution():
	var rng := RandomNumberGenerator.new()
	rng.seed = 21991
	for pair in [[1,10,1.0,0.0],[11,30,0.7,0.3],[31,50,0.5,0.5],[51,75,0.45,0.4],[76,99,0.4,0.35],[100,100000,1.0/3,1.0/3]]:
		var counts := [0,0,0]
		for i in 200000:
			var n: int = pair[0] if i%2==0 else pair[1]
			counts[Balance.difficulty(n,rng)] += 1
		var expected := [pair[2],pair[3],1.0-pair[2]-pair[3]]
		for k in 3:
			check(absf(counts[k]/200000.0-expected[k]) < 0.005,"difficulty")
			if absf(expected[k]) < 0.000001:
				check(counts[k]==0,"forbidden tier")
		print("jump ",pair[0],"/",pair[1]," counts=",counts)

func paths():
	var route := Route.new()
	route.start(38971,2.4)
	var peak := 0
	var left := 0
	var seen := PackedByteArray()
	seen.resize(Footprint.COUNT)
	var memory := OS.get_static_memory_usage()
	for i in 100000:
		var b := route.target
		seen[b.model] = 1
		var v: Vector2 = b.pos
		if v.x<0:
			left += 1
		check((v.x<0 and v.y==0) or (v.y<0 and v.x==0),"direction")
		if i>0 and i<=1000:
			check(v.x<0,"consecutive left")
		if i>1000 and i<=2000:
			check(v.y<0,"consecutive right")
		var ideal := route.feet.distance_to(v)/Balance.SPEED
		check(ideal < Balance.MAX_HOLD and route.hit(route.destination(ideal)),"reach")
		check(not route.hit(route.destination(0)) and not route.hit(route.destination(Balance.MAX_HOLD)),"outside")
		for other in route.blocks.slice(0,-1):
			check(other.pos.distance_to(v)>(other.radius+b.radius)*sqrt(2.0),"overlap")
		for item in route.blocks.slice(-3):
			var x: float = absf(Route.across(item.pos)-route.focus.x)+item.radius*sqrt(2.0)
			check(x<Balance.WIDTH*0.48,"horizontal framing")
			var y := absf(Route.depth(item.pos)-route.focus.y)*sin(deg_to_rad(Balance.PITCH))+2.2
			for ratio in [1.3333,1.7778,2.16,2.4]:
				check(y<Balance.WIDTH*ratio*0.38,"vertical framing")
		var end := route.destination(ideal+sin(i)*0.37*b.radius/Balance.SPEED)
		check(route.hit(end),"off-center")
		route.land(end,-1 if i<1000 else (1 if i<2000 else 0))
		check(route.feet==end-v and route.current.pos==Vector2.ZERO and route.score==i+1,"rebase")
		peak = maxi(peak,route.blocks.size())
	check(peak<25 and abs(left-50000)<750,"bounded path")
	check(seen.count(1)==100,"generated all models")
	print("models=",seen.count(1)," jumps=",route.score," left=",left," right=",100000-left," max_blocks=",peak," static_delta_bytes=",OS.get_static_memory_usage()-memory)

func catalog():
	var names := {}
	var shapes := {}
	var stage := Stage.new()
	root.add_child(stage)
	var route := Route.new()
	route.start(27,1.77)
	check(Footprint.COUNT==100 and Catalog.NAMES.size()==100,"100 catalog entries")
	var combinations := 0
	var before := OS.get_static_memory_usage()
	var old_bytes := 0
	var new_bytes := 0
	for id in Footprint.COUNT:
		var s := Footprint.spec(id)
		var mesh := Catalog.mesh(id)
		var arrays := mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var geometry := hash(vertices)
		if id>=50:
			check(not shapes.has(geometry),"recolored geometry "+str(id))
		shapes[geometry] = true
		names[Catalog.NAMES[id]] = true
		check(Catalog.mesh(id)==mesh and mesh.get_surface_count()==1,"cached single surface")
		var bytes := 0
		for data in arrays:
			if data!=null:
				bytes += data.to_byte_array().size()
		if id<50:
			old_bytes += bytes
		else:
			new_bytes += bytes
		var bounds := mesh.get_aabb()
		check(bounds.end.y<0.08 and bounds.end.y>=-0.001 and bounds.size.x>=1.99*s.x and bounds.size.z>=1.99*s.y,"mesh bounds "+str(id))
		var edges := [Vector2(s.x,0),Vector2(-s.x,0),Vector2(0,s.y),Vector2(0,-s.y)]
		if Footprint.POLYGONS.has(id):
			var ring: Array = Footprint.POLYGONS[id]
			for i in ring.size():
				var vertex: Vector2 = ring[i]
				check(vertices.has(Vector3(vertex.x,0,vertex.y)),"visible polygon corner")
				edges.append(vertex)
				edges.append(vertex.lerp(ring[i-1],0.5))
		else:
			for corner in [Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]:
				edges.append(corner*(Vector2(s.x,s.y)-Vector2.ONE*s.z)+corner.normalized()*s.z)
		for size in 3:
			var b := route.block(id,size,Vector2.ZERO)
			route.blocks[-2] = b
			route.blocks[-1] = route.block(id,size,Vector2(-4,0))
			for dark in [false,true]:
				stage.theme(dark,id%8)
				stage.sync(route)
				var piece: MeshInstance3D = stage.pieces[0]
				check(piece.position.y==0 and stage.pieces[1].position.y==0,"landing plane")
				check(route.hit(route.destination(4.0/Balance.SPEED)),"reachable center")
				stage.update_pose(route,1,0,0,0,Vector2.ZERO)
				check(piece.mesh==mesh and piece.scale.y<1 and piece.scale.x==float(Vector3(b.radius,0,0).x),"compression")
				check(is_equal_approx(stage.camera.size,Balance.WIDTH),"zoom")
				for edge in edges:
					var offset: Vector2 = edge*b.radius
					check(route.hit(route.target.pos+offset*0.999) and route.hit(route.target.pos+offset),"inside and boundary "+str(id))
					check(not route.hit(route.target.pos+offset*1.003),"outside "+str(id))
				check(route.hit(route.target.pos+Vector2(s.x,s.y)*b.radius)==(id==55),"corner "+str(id))
				combinations += 1
	check(names.size()==100 and Catalog.meshes.size()==100 and combinations==600,"catalog coverage")
	stage.free()
	print("catalog=",combinations," (100 x 3 sizes x 2 themes) raw_array_bytes_original=",old_bytes," raw_array_bytes_new=",new_bytes," static_delta_bytes=",OS.get_static_memory_usage()-before)

func compatibility():
	# Actual serialized state and legacy model signatures captured before expansion.
	var fixture := FileAccess.open("res://tests/legacy-4f3ddfe.txt",FileAccess.READ)
	var blob := Marshalls.base64_to_raw(fixture.get_line())
	for id in 50:
		var arrays := Catalog.mesh(id).surface_get_arrays(0)
		check(fixture.get_line()==str([id,Catalog.NAMES[id],Footprint.spec(id),hash(arrays)]),"legacy asset "+str(id))
	var store := Archive.new()
	check(store.open(prefix+"-old"),"legacy database")
	store.sql("INSERT INTO active VALUES(1,?,?,?)",["legacy-off-center",blob,null])
	var saved := store.active()
	var game := Session.new(store)
	game.resume(saved,2)
	var state := game.route.snapshot()
	check(saved.state.catalog==1 and state.catalog==2 and state.score==20 and state.feet.length()>0.1,"legacy revision")
	state.catalog = 1
	check(state==saved.state and game.route.current.model==20 and game.route.target.model==6,"legacy fidelity")
	for i in 25:
		game.press(1,0)
		var duration := game.route.feet.distance_to(game.route.target.pos)/Balance.SPEED
		game.release(1,roundi(duration*1000000))
		game.tick(Balance.FLIGHT)
		game.tick(Balance.SETTLE)
		if game.route.target.model>=50:
			break
	game.suspend()
	state = game.route.snapshot()
	check(state.score>20 and game.route.target.model>=50,"expanded draw after resume")
	store.close()
	store = Archive.new()
	check(store.open(prefix+"-old"),"reopen upgraded save")
	game = Session.new(store)
	game.resume(store.active(),2)
	check(state==game.route.snapshot(),"reopen with new target")
	store.close()
	print("4f3ddfe: 50 model signatures, actual catalog 1 save resumed and reopened with catalog 2")

func persistence():
	var store := Archive.new()
	check(store.open(prefix),"database")
	var game := Session.new(store)
	game.begin(2)
	game.press(5,0)
	game.release(6,1000)
	check(game.phase==Session.Phase.CHARGING,"second finger")
	game.release(5,2500,true)
	check(game.phase==Session.Phase.READY,"cancel")
	game.press(1,0)
	game.suspend()
	check(store.active().intent==null,"unreleased")
	store.set_pref("color",7)
	store.set_pref("sound",false)
	store.set_pref("dark",true)
	for i in 100:
		var route := game.route
		var held := route.feet.distance_to(route.target.pos)/Balance.SPEED+0.02
		var expected := route.destination(held)
		game.press(2,0)
		game.release(2,roundi(held*1000000))
		check(game.end.distance_to(expected)<0.00001,"timed launch")
		var fps: int = [24,30,60,90,120,144][i%6]
		game.tick(1.0/fps)
		if i%2:
			while game.phase!=Session.Phase.READY:
				game.tick(1.0/fps)
		var previous: Dictionary = store.active().state
		var live := route.snapshot()
		check(live.elapsed >= previous.elapsed and live.elapsed-previous.elapsed < 0.52,"journal time")
		live.elapsed = previous.elapsed
		check(previous==live,"live geometry")
		store.close()
		store = Archive.new()
		check(store.open(prefix),"reopen")
		var saved := store.active()
		check(previous==saved.state,"snapshot fidelity")
		game = Session.new(store)
		game.resume(saved,2)
		check(game.route.score==i+1 and game.route.feet.length()>0.1,"resume once")
		var copy := Route.new()
		copy.restore(store.active().state,2)
		check(copy.snapshot()==game.route.snapshot(),"rng, camera and objects")
	check(store.prefs=={"color":7,"dark":true,"sound":false},"prefs")
	check(store.stats().games==0 and store.stats().taught==1,"no early credit")
	game.press(1,0)
	game.release(1,1)
	store.close()
	store = Archive.new()
	store.open(prefix)
	game = Session.new(store)
	game.resume(store.active(),2)
	check(game.phase==Session.Phase.OVER and store.active().is_empty(),"failed jump recovery")
	check(not store.finish(game.route) and not store.save(game.route),"idempotence")
	check(store.stats().best==100 and store.stats().games==1,"record")
	store.sql("BEGIN IMMEDIATE")
	store.sql("DELETE FROM runs")
	store.close()
	store = Archive.new()
	store.open(prefix)
	check(store.recent().size()==1,"rollback")
	store.sql("PRAGMA user_version=1")
	store.sql("DROP INDEX recent")
	store.close()
	store = Archive.new()
	check(store.open(prefix) and store.recent().size()==1 and store.row("PRAGMA user_version").user_version==2,"migration")
	for i in 26:
		game = Session.new(store)
		game.begin(2)
		game.route.score = i
		game.route.elapsed = 75
		store.finish(game.route)
	var page := store.recent()
	var all := {}
	while page.size()>0:
		for item in page:
			all[item.id] = true
		page = store.recent(page.back())
	check(all.size()==27 and store.recent().size()==10 and store.stats().jumps==425,"history")
	check(store.stats().seconds>=1950,"time")
	for flag in OnlineServices.FLAGS.values():
		check(not flag,"offline")
	check(OnlineServices.Identity.new().play_games_sign_in()==ERR_UNAVAILABLE,"auth")
	check(OnlineServices.Cloud.new().download()==ERR_UNAVAILABLE,"cloud")
	check(OnlineServices.Ranking.new().query_top_and_position("")==ERR_UNAVAILABLE,"ranking")
	check(OnlineServices.queue_best(store,"","")==ERR_UNAVAILABLE and store.sql("SELECT * FROM online_pending").is_empty(),"offline queue")
	var page1 := OnlineServices.history_page(store)
	check(OnlineServices.merge_records(page1.records,page1.records).records.size()==27,"dedup")
	check(OnlineServices.valid_name("Ace_7") and not OnlineServices.valid_name("ab"),"nickname")
	store.close()
	print("100 reopens incl. 50 pending successes, interrupted miss, migration, rollback, pagination")

func interface_test():
	var app = load("res://main.tscn").instantiate()
	app.save_path = prefix+"-ui"
	root.add_child(app)
	await process_frame
	await process_frame
	for dark in [false,true]:
		await tap(app,"credits")
		check(app.hud.page=="credits" and app.hud.actions.size()==2,"minimal credits")
		await tap(app,"licenses")
		check(app.hud.page=="licenses" and app.hud.actions.size()==8,"license list")
		for i in range(1,Notices.FILES.size()):
			await tap(app,"license"+str(i))
			var source := FileAccess.get_file_as_string("res://third_party/licenses/"+Notices.FILES[i])
			check(app.hud.notices.visible and source.length()>400 and app.hud.notices.text==source,"complete notice")
			check(app.hud.notices.get_theme_color("default_color")==app.hud.ink,"notice contrast")
			if i==4:
				check(source.contains("Piet Bronders & Jeroen De Geeter"),"SQLite credit")
			if dark:
				app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
				await process_frame
				await process_frame
			else:
				await tap(app,"licenses")
			check(app.hud.page=="licenses" and not app.hud.notices.visible,"back to licenses")
			check(app.hud.notices.text.is_empty(),"release hidden notice text")
		await tap(app,"credits")
		await tap(app,"home")
		await tap(app,"privacy")
		await tap(app,"license0")
		check(app.hud.notices.text==FileAccess.get_file_as_string("res://LICENSE") and app.hud.notices.text.contains("AFJ Devs"),"proprietary")
		await tap(app,"privacy")
		await tap(app,"home")
		await tap(app,"theme")
	app.action("play")
	await process_frame
	await process_frame
	var hud: Overlay = app.hud
	check(hud.actions.has("theme"),"interactive HUD")
	if hud.actions.has("theme"):
		for key in ["theme","sound"]:
			var p: Vector2 = hud.origin+hud.actions[key].get_center()*hud.unit
			app.touch(0,p,true,false,0)
			app.touch(0,p,false,false,1)
			check(app.game.phase==Session.Phase.READY,"button leaked")
		check(hud.prefs.dark and not app.audio.enabled,"shared controls")
	var old: String = app.game.route.id
	app.action("exit")
	app.action("new")
	check(hud.page=="confirm" and app.archive.active().id==old,"confirm")
	app.action("again")
	check(app.game.route.id!=old and app.archive.stats().games==0,"discard")
	app.free()

func replay():
	var store := Archive.new()
	check(store.open(prefix+"-fps"),"replay db")
	var expected := Vector2.ZERO
	for fps in [24,30,60,90,120,144]:
		var game := Session.new(store)
		game.route.start(998,1.78)
		store.save(game.route,null,true)
		game.press(1,22000)
		for i in int(0.62*fps):
			game.tick(1.0/fps)
		game.release(1,642000)
		if fps==24:
			expected = game.end
		check(game.end==expected and is_equal_approx(expected.length(),6.8*0.62),"same charge across FPS")
		check(Balance.trajectory(game.route.feet,game.end,0.5).y>1.84,"apex")
		for i in fps+2:
			game.tick(1.0/fps)
		check(game.route.score==1 and game.phase==Session.Phase.READY,"ready after replay")
		var stage := Stage.new()
		root.add_child(stage)
		stage.sync(game.route)
		var old_pos: Vector3 = stage.pieces[1].position
		var old_cam := stage.camera.position
		var basis := stage.camera.basis
		var offset := game.route.land(game.route.target.pos)
		stage.sync(game.route,offset)
		var relative: Vector3 = stage.pieces[1].position-stage.camera.position
		check(relative.is_equal_approx(old_pos-old_cam),"no rebase jump")
		var before := stage.camera.position
		var fixed: Vector3 = stage.pieces[1].position
		for step in 41:
			stage.update_pose(game.route,0,0,1-step/40.0,0,Vector2.ZERO)
			check(stage.camera.basis==basis and is_equal_approx(stage.camera.size,Balance.WIDTH),"fixed projection")
			check(stage.pieces[1].position==fixed and stage.camera.position.distance_to(before)<0.4,"camera continuity")
			before = stage.camera.position
		check(stage.pieces[3].position.y==0,"sky drop")
		stage.free()
	store.close()
	print("identical 620 ms at 24/30/60/90/120/144 simulated FPS, fixed camera and landing")

func tap(app, key: String):
	var hud: Overlay = app.hud
	check(hud.actions.has(key),"missing button "+key+" on "+hud.page)
	if not hud.actions.has(key):
		return
	var p: Vector2 = hud.origin + hud.actions[key].get_center()*hud.unit
	app.touch(0,p,true,false,0)
	app.touch(0,p,false,false,1)
	await process_frame
	await process_frame
