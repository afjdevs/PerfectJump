class_name Mascot
extends Node3D

var pivot := Node3D.new()
var torso := Node3D.new()
var arms := []
var paint := StandardMaterial3D.new()

func _init() -> void:
	paint.roughness = 0.32
	paint.metallic_specular = 0.36
	paint.rim_enabled = true
	paint.rim = 0.3
	add_child(pivot)
	pivot.position.y = 0.85
	pivot.add_child(torso)
	torso.position.y = -0.85
	var head := SphereMesh.new()
	head.radius = 0.39
	head.height = 0.78
	head.radial_segments = 32
	head.rings = 18
	part(torso,head,Vector3.UP*1.43)
	var body := CylinderMesh.new()
	body.top_radius = 0.205
	body.bottom_radius = 0.36
	body.height = 0.83
	body.radial_segments = 32
	part(torso,body,Vector3.UP*0.53)
	for edge in [0.12,0.94]:
		var cap := SphereMesh.new()
		cap.radius = 0.36 if edge < 0.5 else 0.205
		cap.height = 0.25 if edge < 0.5 else 0.32
		cap.radial_segments = 32
		cap.rings = 10
		part(torso,cap,Vector3.UP*edge)
	for side in [-1,1]:
		var hinge := Node3D.new()
		torso.add_child(hinge)
		hinge.position = Vector3(0.18*side,0.78,0)
		var arm := CapsuleMesh.new()
		arm.radius = 0.116
		arm.height = 0.53
		arm.radial_segments = 20
		arm.rings = 8
		part(hinge,arm,Vector3(0,-0.17,0))
		arms.append(hinge)

func part(parent,mesh,at) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = paint
	node.position = at
	parent.add_child(node)

func pose(t: float, charge: float, flight: float, squash: float, fall: float) -> void:
	var breath := sin(3.4*t)*0.018
	var stretch := 1.0+breath-charge*0.23-squash*0.21+sin(PI*flight)*0.085
	scale = Vector3(1.0/sqrt(stretch),stretch,1.0/sqrt(stretch))
	pivot.rotation.x = TAU*flight+0.88*fall+0.13*charge
	for i in 2:
		var side := i*2-1
		var reach := sin(PI*pow(flight,0.62))
		arms[i].rotation = Vector3(charge*1.02-reach*2.42-fall*1.6,0,
			side*(0.78+breath*4+0.38*squash+fall*0.6))
