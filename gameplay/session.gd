class_name Session
extends RefCounted

enum Phase { READY, CHARGING, AIRBORNE, SETTLING, FALLING, OVER }
signal launched
signal landed(offset: Vector2)
signal arrived
signal defeated

var archive: Archive
var route := Route.new()
var phase := Phase.READY
var timer := 0.0
var finger := -1
var pressed_at := 0
var end := Vector2.ZERO
var record := false

func _init(store: Archive) -> void:
	archive = store

func begin(ratio: float) -> void:
	route.start(randi(),ratio)
	archive.save(route,null,true)

func resume(item: Dictionary, ratio: float) -> void:
	route.restore(item.state,ratio)
	if item.intent != null:
		end = route.destination(item.intent)
		resolve()
		phase = Phase.OVER if phase == Phase.FALLING else Phase.READY

func press(index: int, now: int) -> void:
	if phase == Phase.READY:
		finger = index
		phase = Phase.CHARGING
		pressed_at = now

func cancel() -> void:
	if phase == Phase.CHARGING:
		finger = -1
		phase = Phase.READY

func release(index: int, now: int, canceled := false) -> void:
	if phase != Phase.CHARGING or index != finger:
		return
	cancel()
	if canceled:
		return
	var held := (now-pressed_at)/1000000.0
	if not archive.save(route,held):
		return
	end = route.destination(held)
	phase = Phase.AIRBORNE
	timer = 0
	launched.emit()

func resolve() -> void:
	if route.hit(end):
		var offset := route.land(end)
		archive.save(route)
		phase = Phase.SETTLING
		landed.emit(offset)
	else:
		record = route.score > archive.stats().get("best",0)
		archive.finish(route)
		phase = Phase.FALLING

func tick(delta: float) -> void:
	if phase in [Phase.OVER,Phase.FALLING]:
		if phase == Phase.FALLING:
			timer += delta
			if timer >= Balance.FALL:
				phase = Phase.OVER
				defeated.emit()
		return
	route.elapsed += delta
	timer += delta
	if phase == Phase.AIRBORNE and timer >= Balance.FLIGHT:
		timer = 0
		resolve()
	elif phase == Phase.SETTLING:
		if timer-delta < Balance.SETTLE*0.8 and timer >= Balance.SETTLE*0.8:
			arrived.emit()
		if timer >= Balance.SETTLE:
			phase = Phase.READY

func draw(stage: Stage, now: int) -> void:
	var charge := clampf((now-pressed_at)/1000000.0 / Balance.MAX_HOLD,0,1) if phase == Phase.CHARGING else 0.0
	var flight := timer/Balance.FLIGHT if phase == Phase.AIRBORNE else 0.0
	var settling := 1-timer/Balance.SETTLE if phase == Phase.SETTLING else 0.0
	var fall := timer/Balance.FALL if phase == Phase.FALLING else 0.0
	stage.update_pose(route,charge,1.0 if phase == Phase.FALLING else flight,settling,fall,end)

func suspend() -> void:
	cancel()
	if phase in [Phase.READY,Phase.SETTLING]:
		archive.save(route)
