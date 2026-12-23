class_name Sculpt
extends RefCounted

# Rounded extrusions baked into one vertex-coloured mesh per design.
var tool := SurfaceTool.new()
var paint: Color
var transform := Transform3D.IDENTITY
static var satin: StandardMaterial3D

func _init() -> void:
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish() -> ArrayMesh:
	if not satin:
		satin = StandardMaterial3D.new()
		satin.vertex_color_use_as_albedo = true
		satin.vertex_color_is_srgb = true
		satin.roughness = 0.48
		satin.metallic_specular = 0.28
		satin.cull_mode = BaseMaterial3D.CULL_DISABLED
	tool.set_material(satin)
	tool.index()
	return tool.commit()

func vertex(p: Vector3, n: Vector3) -> void:
	tool.set_color(paint)
	tool.set_normal(transform.basis*n)
	tool.add_vertex(transform*p)

func slab(color: String, w: float, d: float, h: float, y: float, r := 0.08,
		x := 0.0, z := 0.0, rotation := Vector3.ZERO) -> void:
	transform = Transform3D(Basis.from_euler(rotation),Vector3(x,y,z))
	paint = Color(color)
	r = minf(r,minf(w,d))
	var bevel := minf(0.045,minf(h*0.28,r*0.75))
	var count := 9 if r > 0.45 else 3
	var outline: Array[Vector3] = []
	var normals: Array[Vector3] = []
	for i in 4:
		var center := Vector3([1,-1,-1,1][i]*(w-r),0,[1,1,-1,-1][i]*(d-r))
		for j in count+1:
			var a := (i+float(j)/count)*PI*0.5
			var n := Vector3(cos(a),0,sin(a))
			outline.append(center+r*n)
			normals.append(n)
	for i in outline.size():
		var a := outline[i-1]
		var b := outline[i]
		if a.distance_squared_to(b) < 0.0000001:
			continue
		var na := normals[i-1]
		var nb := normals[i]
		var edge := Vector3.UP*(h/2-bevel)
		quad(a-edge,b-edge,a+edge,b+edge,na,nb,na,nb)
		for sign_y in [1,-1]:
			var up: Vector3 = Vector3.UP*sign_y
			var start: Vector3 = edge*sign_y
			var end := up*h/2
			var ta := a+end-na*bevel
			var tb := b+end-nb*bevel
			if sign_y > 0:
				quad(a+start,b+start,ta,tb,na,nb,up,up)
				vertex(end,up)
				vertex(ta,up)
				vertex(tb,up)
			else:
				quad(ta,tb,a+start,b+start,up,up,na,nb)
				vertex(end,up)
				vertex(tb,up)
				vertex(ta,up)

func quad(a,b,c,d,na,nb,nc,nd) -> void:
	vertex(a,na)
	vertex(b,nb)
	vertex(c,nc)
	vertex(c,nc)
	vertex(b,nb)
	vertex(d,nd)

# Capped frustum. Preserve sharp edges on faceted stone and interpolate
# normals between adjacent segments on turned profiles.
func taper(color: String, ring: Array, top: float, height: float,
		upper: float, lower: float, smooth := false) -> void:
	transform = Transform3D.IDENTITY
	paint = Color(color)
	var cap := Vector3.UP*top
	var base := Vector3.UP*(top-height)
	for i in ring.size():
		var a := Vector3(ring[i-1].x,0,ring[i-1].y)
		var b := Vector3(ring[i].x,0,ring[i].y)
		var outward := Vector3.UP.cross(b-a).normalized()
		var slope := Vector3.UP*((lower-upper)/height)
		var na := (a+slope if smooth else outward+slope*outward.dot(a)).normalized()
		var nb := (b+slope).normalized() if smooth else na
		quad(base+a*lower,base+b*lower,cap+a*upper,cap+b*upper,na,nb,na,nb)
		vertex(cap,Vector3.UP)
		vertex(cap+a*upper,Vector3.UP)
		vertex(cap+b*upper,Vector3.UP)
		vertex(base,Vector3.DOWN)
		vertex(base+b*lower,Vector3.DOWN)
		vertex(base+a*lower,Vector3.DOWN)
