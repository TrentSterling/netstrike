extends SceneTree
func _initialize() -> void:
	call_deferred("test")
func test() -> void:
	var demo = load("res://demo.tscn").instantiate()
	root.add_child(demo)
	var net = demo.net
	print(net.material.shader.get_shader_uniform_list().map(func(v): return v.name))
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.pressed = true
	demo._unhandled_input(e)
	assert(net.material.get_shader_parameter("active_count") == 8)
	net.rotation.y = 1.2
	net.position = Vector3(2,3,4)
	net.clear_hits()
	net.hit(net.to_global(Vector3.ONE),net.global_basis * Vector3.FORWARD * 17.0)
	assert(net._hits[0].is_equal_approx(Vector4(1,1,1,0)))
	assert(net._pushes[0].is_equal_approx(Vector4(0,0,-1,1)))
	net._process(6.1)
	assert(net._count == 0 and not net.is_processing())
	print("PASS")
	quit()
