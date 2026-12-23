extends Node

var stage := Stage.new()
var hud := Overlay.new()
var archive := Archive.new()
var audio := Cues.new()
var game: Session
var paused := false
var exit_pending := false
var button_id := -1
var cursors := []
var save_path := "user://jump"

func _ready() -> void:
	add_child(stage)
	add_child(audio)
	add_child(hud)
	hud.prefs = archive.prefs
	if not archive.open(save_path):
		navigate("error")
		return
	apply_settings()
	var saved := archive.active()
	if not saved.is_empty() and saved.intent != null:
		game = Session.new(archive)
		game.resume(saved,ratio())
		if game.phase == Session.Phase.OVER:
			game_over()
			return
	navigate("home")

func ratio() -> float:
	return hud.size.y/maxf(1,hud.size.x)

func apply_settings() -> void:
	audio.toggle(hud.prefs.sound)
	stage.theme(hud.prefs.dark,hud.prefs.color)
	hud.queue_redraw()

func navigate(page: String) -> void:
	if archive.broken:
		page = "error"
	button_id = -1
	if page != "game":
		stage.showcase(true)
		stage.visible = page in ["home","color"]
	if page != "error":
		hud.totals = archive.stats()
	match page:
		"home":
			game = null
			hud.has_save = not archive.active().is_empty()
		"statistics":
			hud.rows = archive.recent()
		"history":
			hud.offset = (cursors.size()-1)*10
			hud.rows = archive.recent(cursors.back())
	hud.show_page(page)

func start(resuming: bool) -> void:
	game = Session.new(archive)
	exit_pending = false
	if resuming:
		game.resume(archive.active(),ratio())
	else:
		game.begin(ratio())
	if game.phase == Session.Phase.OVER:
		game_over()
		return
	game.launched.connect(audio.play.bind(0))
	game.landed.connect(landed)
	game.arrived.connect(audio.play.bind(2))
	game.defeated.connect(game_over)
	hud.score = game.route.score
	stage.visible = true
	stage.sync(game.route)
	navigate("game")

func landed(offset: Vector2) -> void:
	hud.score = game.route.score
	hud.totals = archive.stats()
	hud.queue_redraw()
	stage.sync(game.route,offset)
	audio.play(1)

func game_over() -> void:
	hud.score = game.route.score
	hud.record = game.record
	navigate("over")

func save_exit() -> void:
	if game.phase in [Session.Phase.AIRBORNE,Session.Phase.SETTLING]:
		exit_pending = true
	elif game.phase in [Session.Phase.READY,Session.Phase.CHARGING]:
		game.suspend()
		navigate("home")

func action(key: String) -> void:
	match key:
		"play": start(hud.has_save)
		"again": start(false)
		"new": navigate("confirm")
		"sound","theme":
			var pref := "dark" if key=="theme" else key
			archive.set_pref(pref,not hud.prefs[pref])
			apply_settings()
		"home","statistics","privacy","color","credits","licenses": navigate(key)
		"history":
			cursors = [{}]
			navigate(key)
		"next":
			cursors.append(hud.rows.back())
			navigate("history")
		"previous":
			cursors.pop_back()
			navigate("history")
		"exit": save_exit()
		_:
			if key.begins_with("license"):
				hud.notice_id = int(key.right(1))
				navigate("notice")
			if key.begins_with("paint"):
				archive.set_pref("color",int(key.right(1)))
				apply_settings()

func _input(event: InputEvent) -> void:
	if paused or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenDrag and hud.page=="notice":
		hud.notices.drag(event)
	elif event is InputEventScreenTouch:
		touch(event.index,event.position,event.pressed,event.canceled,Time.get_ticks_usec())
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		touch(0,event.position,event.pressed,event.canceled,Time.get_ticks_usec())

func touch(index: int, at: Vector2, down: bool, canceled: bool, now: int) -> void:
	var key := hud.hit(at)
	if down:
		if key != "":
			if button_id == -1:
				button_id = index
				hud.held = key
				hud.queue_redraw()
		elif hud.page=="game" and not exit_pending and not hud.actions.is_empty():
			game.press(index,now)
	elif index == button_id:
		button_id = -1
		var choice := hud.held
		hud.held = ""
		hud.queue_redraw()
		if not canceled and key==choice:
			action(choice)
	elif hud.page=="game":
		game.release(index,now,canceled)

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST:
			paused = true
			button_id = -1
			hud.held = ""
			hud.queue_redraw()
			if hud.page=="game":
				game.suspend()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			paused = false
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if hud.page=="game":
				save_exit()
			elif hud.page=="notice":
				navigate(hud.notice_parent())
			elif hud.page=="licenses":
				navigate("credits")
			elif hud.page in ["home","error"]:
				get_tree().quit()
			else:
				navigate("home")

func _process(delta: float) -> void:
	if archive.broken and hud.page!="error":
		navigate("error")
	if hud.page!="game" or paused:
		return
	game.tick(delta)
	if hud.page=="game":
		game.draw(stage,Time.get_ticks_usec())
		if exit_pending and game.phase==Session.Phase.READY:
			save_exit()

func _exit_tree() -> void:
	archive.close()
