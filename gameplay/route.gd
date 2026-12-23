class_name Route
extends RefCounted

# X and Z in world coordinates. The current block is always at the origin.
var rng := RandomNumberGenerator.new()
var blocks: Array = []
var feet := Vector2.ZERO
var score := 0
var elapsed := 0.0
var id := ""
var focus := Vector2.ZERO
var aspect := 2.0
var target: Dictionary:
	get: return blocks[-1]
var current: Dictionary:
	get: return blocks[-2]

func start(seed_value: int, ratio: float) -> void:
	rng.seed = seed_value
	aspect = ratio
	id = Crypto.new().generate_random_bytes(16).hex_encode()
	blocks = [block(0,0,Vector2.ZERO)]
	generate()

func block(model: int, size: int, pos: Vector2) -> Dictionary:
	return {"model":model, "size":size, "radius":Balance.RADII[size], "pos":pos,
		"surface":Footprint.spec(model)}

static func across(p: Vector2) -> float:
	return (p.x-p.y)*sqrt(0.5)

static func depth(p: Vector2) -> float:
	return (p.x+p.y)*sqrt(0.5)

func framing(candidate: Dictionary) -> Vector2:
	var low := INF
	var high := -INF
	for b in blocks.slice(-2) + [candidate]:
		var x := across(b.pos)
		var extent: float = b.radius * sqrt(2.0)
		low = minf(low,x-extent)
		high = maxf(high,x+extent)
	return Vector2((low+high)*0.5,depth(candidate.pos)*0.32)

func feasible(b: Dictionary) -> bool:
	if feet.distance_to(b.pos)+b.radius*sqrt(2.0) >= Balance.distance(Balance.MAX_HOLD):
		return false
	var frame := framing(b)
	for old in blocks:
		if old.pos.distance_to(b.pos) <= (old.radius+b.radius)*sqrt(2.0):
			return false
	for item in blocks.slice(-2) + [b]:
		if absf(across(item.pos)-frame.x)+item.radius*sqrt(2.0) > Balance.WIDTH*0.48:
			return false
	return true

func generate(direction := 0) -> void:
	var level := Balance.difficulty(score+1,rng)
	var cuts: Array = Balance.SIZE_CUTS[level]
	var size := Balance.draw(rng,cuts[0],cuts[1])
	var model := rng.randi_range(0,Footprint.COUNT-1)
	var limits: Vector2 = Balance.RANGES[level]
	var left := rng.randi_range(0,1) == 0 if direction == 0 else direction < 0
	var axis := Vector2.LEFT if left else Vector2.UP
	var b := block(model,size,axis*4.0)
	for attempt in 8:
		b.pos = axis*rng.randf_range(limits.x,limits.y)
		if feasible(b):
			break
		b.pos = axis*4.0
	assert(feasible(b))
	focus = framing(b)
	blocks.append(b)

func destination(seconds: float) -> Vector2:
	return feet + feet.direction_to(target.pos)*Balance.distance(seconds)

func hit(end: Vector2) -> bool:
	return Footprint.contains(target.surface,(end-target.pos)/target.radius,target.model)

func land(end: Vector2, direction := 0) -> Vector2:
	assert(hit(end))
	var offset: Vector2 = target.pos
	feet = end-offset
	score += 1
	for b in blocks:
		b.pos -= offset
	# Only retire below the visible bottom, even during camera interpolation.
	var bottom := Balance.WIDTH*aspect*0.5/sin(deg_to_rad(Balance.PITCH))+9.0
	while depth(blocks.front().pos) > bottom:
		blocks.pop_front()
	generate(direction)
	return offset

func snapshot() -> Dictionary:
	return {"schema":1,"generator":1,"catalog":2,"blocks":blocks.duplicate(true),
		"feet":feet,"score":score,"elapsed":elapsed,"id":id,"focus":focus,
		"pitch":Balance.PITCH,"width":Balance.WIDTH,"rng":rng.state}

func restore(s: Dictionary, ratio: float) -> void:
	aspect = ratio
	blocks = s.blocks.duplicate(true)
	feet = s.feet
	score = s.score
	elapsed = s.elapsed
	id = s.id
	focus = s.focus
	rng.state = s.rng
