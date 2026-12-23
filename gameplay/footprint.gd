class_name Footprint
extends RefCounted

const COUNT := 100
# Convex outlines in XZ order, shared by caps and the landing test.
const POLYGONS := {
	52: [Vector2(1,0), Vector2(0.5,0.8660254), Vector2(-0.5,0.8660254),
		Vector2(-1,0), Vector2(-0.5,-0.8660254), Vector2(0.5,-0.8660254)],
	53: [Vector2(1,0.414214), Vector2(0.414214,1), Vector2(-0.414214,1),
		Vector2(-1,0.414214), Vector2(-1,-0.414214), Vector2(-0.414214,-1),
		Vector2(0.414214,-1), Vector2(1,-0.414214)],
	55: [Vector2(1,1), Vector2(-1,1), Vector2(-1,-1), Vector2(1,-1)],
	57: [Vector2(1,0.2), Vector2(0.42,0.72), Vector2(-0.79,0.72),
		Vector2(-1,0.51), Vector2(-1,-0.2), Vector2(-0.42,-0.72),
		Vector2(0.79,-0.72), Vector2(1,-0.51)]
}

# (half width, half depth, corner radius) shared by geometry and landing.
static func spec(model: int) -> Vector3:
	match model:
		1,4,7,12,14,17,20,22,24,26,28,35,39,44,46,48,50,54,56,58,70,71,72,74,76,78,79,96: return Vector3(1,1,1)
		2: return Vector3(1,0.63,0.63)
		3: return Vector3(1,1,0.54)
		5: return Vector3(0.76,1,0.12)
		6: return Vector3(1,0.77,0.31)
		8: return Vector3(0.8,0.8,0.24)
		9: return Vector3(1,1,0.33)
		10,13,15,18,21,25,29,31,33,38,41,45,49,59,60,61,65,66,68,75,77,80,82,87,91,92,93,94,95,98,99: return Vector3(1,0.68,0.09)
		30,32,34,36,37,47,64,73,83,84,97: return Vector3(0.76,1,0.08)
		52: return Vector3(1,0.8660254,0)
		53,55: return Vector3(1,1,0)
		57: return Vector3(1,0.72,0)
		67: return Vector3(1,0.82,0.32)
		_: return Vector3(1,1,0.12)

static func contains(s: Vector3, p: Vector2, model := -1) -> bool:
	if POLYGONS.has(model):
		var points: Array = POLYGONS[model]
		for i in points.size():
			var a: Vector2 = points[i-1]
			if (points[i]-a).cross(p-a) < -0.000001:
				return false
		return true
	var corner := (p.abs()-Vector2(s.x,s.y)+Vector2.ONE*s.z).max(Vector2.ZERO)
	return corner.length_squared() <= s.z*s.z+0.000001
