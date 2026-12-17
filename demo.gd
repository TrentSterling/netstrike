extends Node3D

const Net = preload("netstrike/net_ripple.gd")
var net := Net.new()
var camera := Camera3D.new()
var lines := ImmediateMesh.new()
var side := true
var punchy := true
var label := Label.new()

func _ready() -> void:
	lines.surface_begin(Mesh.PRIMITIVE_LINES)
	panel(Vector3(-3.66,0,0), Vector3(7.32,0,0), Vector3(0,2.44,0), 60,20)
	panel(Vector3(-3.66,2.44,0), Vector3(7.32,0,0), Vector3(0,0,1.55), 60,13)
	for x in [-3.66,3.66]:
		panel(Vector3(x,0,0), Vector3(0,2.44,0), Vector3(0,0,1.55), 20,13)
		box(Vector3(x,1.22,1.55),Vector3(.09,2.44,.09))
		box(Vector3(x,.02,.775),Vector3(.05,.04,1.55))
	lines.surface_end()
	net.mesh = lines
	add_child(net)
	box(Vector3(0,2.44,1.55), Vector3(7.41,.09,.09))
	box(Vector3(0,-.06,0),Vector3(50,.1,50),Color("#12644c"))
	box(Vector3(0,0,1.55),Vector3(50,.01,.06))
	add_child(camera)
	camera.fov = 36
	add_child(label)
	label.position = Vector2(26,22)
	label.add_theme_font_size_override("font_size",18)
	refresh()
	strike(Vector3(.8,1.45,0))

func refresh() -> void:
	camera.position = Vector3(5,2.8,7) if side else Vector3(0,1.8,9)
	camera.look_at(Vector3(0,1.2,.7))
	net.material.set_shader_parameter("speed",4.6 if punchy else 6.0)
	net.material.set_shader_parameter("frequency",4.0 if punchy else 2.1)
	net.material.set_shader_parameter("damping",6.0 if punchy else 2.7)
	label.text = "NETSTRIKE     /     " + ("Punchy" if punchy else "Classic")
	label.text += "\nClick back net to hit     Space  Burst     C  Camera     P  Preset     S  Slow motion"

func box(p: Vector3, size: Vector3, tint := Color.WHITE) -> void:
	var obj := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	obj.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	obj.material_override = mat
	obj.position = p
	add_child(obj)

func panel(o: Vector3, a: Vector3, b: Vector3, n: int, m: int) -> void:
	grid(o,a,b,n,m)
	grid(o,b,a,m,n)

func grid(o: Vector3, a: Vector3, b: Vector3, n: int, m: int) -> void:
	for i in range(n+1):
		for j in range(m*2):
			for end in range(2):
				var p := o + a * (float(i)/n) + b * (float(j+end)/(2*m))
				var free := smoothstep(0.0,.26,p.y) * smoothstep(0.0,.42,1.55-p.z)
				lines.surface_set_color(Color(free,1,1))
				lines.surface_add_vertex(p)

func strike(p: Vector3) -> void:
	net.hit(p, p - Vector3(0,.12,6), 2.0 if punchy else 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p = Plane(Vector3.BACK,0).intersects_ray(camera.project_ray_origin(event.position),camera.project_ray_normal(event.position))
		if p != null and absf(p.x) <= 3.66 and p.y >= 0 and p.y <= 2.44:
			strike(p)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				for i in range(8):
					strike(Vector3(randf_range(-3.3,3.3),randf_range(.45,2.2),0))
			KEY_C:
				side = not side
				refresh()
			KEY_P:
				punchy = not punchy
				refresh()
			KEY_S:
				Engine.time_scale = .25 if Engine.time_scale == 1.0 else 1.0
