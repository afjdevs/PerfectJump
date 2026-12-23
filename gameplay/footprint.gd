class_name Footprint
extends RefCounted

# (half width, half depth, corner radius) shared by geometry and landing.
static func spec(model: int) -> Vector3:
	match model:
		1,4,7,12,14,17,20,22,24,26,28,35,39,44,46,48: return Vector3(1,1,1)
		2: return Vector3(1,0.63,0.63)
		3: return Vector3(1,1,0.54)
		5: return Vector3(0.76,1,0.12)
		6: return Vector3(1,0.77,0.31)
		8: return Vector3(0.8,0.8,0.24)
		9: return Vector3(1,1,0.33)
		10,13,15,18,21,25,29,31,33,38,41,45,49: return Vector3(1,0.68,0.09)
		30,32,34,36,37,47: return Vector3(0.76,1,0.08)
		_: return Vector3(1,1,0.12)

static func contains(s: Vector3, p: Vector2) -> bool:
	var corner := (p.abs()-Vector2(s.x,s.y)+Vector2.ONE*s.z).max(Vector2.ZERO)
	return corner.length_squared() <= s.z*s.z+0.000001
