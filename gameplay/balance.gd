class_name Balance
extends RefCounted

const SPEED = 6.8
const MAX_HOLD = 1.36
const FLIGHT = 0.52
const APEX = 1.85
const SETTLE = 0.43
const FALL = 0.56
const WIDTH = 11.6
const PITCH = 33.0
const RADII = [1.12, 0.83, 0.54]
const RANGES = [Vector2(3.85,4.65), Vector2(3.55,5.12), Vector2(3.25,5.54)]
const SIZE_CUTS = [[90,100],[23,84],[4,24]]
const BANDS = [[10,100,100],[30,70,100],[50,50,100],[75,45,85],[99,40,75]]
const PALETTE = ["397bd9","d84b45","41a66c","eab83c","8859cd","ee8736","ececec","33363c"]

static func difficulty(n: int, rng: RandomNumberGenerator) -> int:
	for band in BANDS:
		if n <= band[0]:
			return draw(rng, band[1], band[2])
	return rng.randi_range(0,2)

static func draw(rng: RandomNumberGenerator, first: int, second: int) -> int:
	var value := rng.randi_range(0,99)
	return int(value >= first) + int(value >= second)

static func distance(seconds: float) -> float:
	return SPEED * clampf(seconds,0,MAX_HOLD)

static func trajectory(from: Vector2, to: Vector2, q: float) -> Vector3:
	var p := from.lerp(to,q)
	return Vector3(p.x, 4*APEX*q*(1-q), p.y)
