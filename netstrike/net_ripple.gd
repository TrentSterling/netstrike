extends MeshInstance3D
## Attach to the visual mesh only. A separate collider handles gameplay.
const RIPPLE = preload("net_ripple.gdshader")
const CAPACITY := 8
const LIFETIME := 6.0
var material: ShaderMaterial
var _hits := PackedVector4Array()
var _pushes := PackedVector4Array()
var _elapsed := 0.0
var _count := 0
var _next := 0
var _last := 0.0

func _ready() -> void:
	if material_override is ShaderMaterial and material_override.shader == RIPPLE:
		material = material_override.duplicate() as ShaderMaterial
	else:
		material = ShaderMaterial.new()
		material.shader = RIPPLE
	material_override = material
	_hits.resize(CAPACITY)
	_pushes.resize(CAPACITY)
	extra_cull_margin = maxf(extra_cull_margin, 3.0)
	clear_hits()

func clear_hits() -> void:
	_count = 0
	_next = 0
	_elapsed = 0.0
	material.set_shader_parameter("active_count", 0)
	material.set_shader_parameter("elapsed", 0.0)
	set_process(false)

## Call once on contact, with incoming velocity before bounce, in world space.
func hit(world_point: Vector3, incoming_velocity: Vector3, strength := -1.0) -> void:
	if incoming_velocity.is_zero_approx():
		return
	var p := to_local(world_point)
	var d := (global_transform.basis.inverse() * incoming_velocity).normalized()
	var force := incoming_velocity.length() / 17.0 if strength < 0.0 else strength
	_hits[_next] = Vector4(p.x, p.y, p.z, _elapsed)
	_pushes[_next] = Vector4(d.x, d.y, d.z, clampf(force, 0.0, 2.0))
	_next = (_next + 1) % CAPACITY
	_count = mini(_count + 1, CAPACITY)
	_last = _elapsed
	material.set_shader_parameter("hits", _hits)
	material.set_shader_parameter("pushes", _pushes)
	material.set_shader_parameter("active_count", _count)
	set_process(true)

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed - _last >= LIFETIME:
		clear_hits()
	else:
		material.set_shader_parameter("elapsed", _elapsed)
