shader_type spatial;
render_mode cull_disabled, unshaded;

// All distances are in mesh-local units. Red vertex color = mobility.
uniform vec4 cord_color : source_color = vec4(0.93, 0.97, 1.0, 1.0);
uniform sampler2D cord_mask : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_mask = false;
uniform bool use_vertex_pins = true;
uniform float speed : hint_range(1.0, 20.0) = 6.0;
uniform float frequency : hint_range(0.5, 6.0) = 2.1;
uniform float damping : hint_range(0.8, 10.0) = 2.7;
uniform float spread_loss : hint_range(0.1, 3.0) = 0.69;
uniform float max_stretch : hint_range(0.1, 3.0) = 1.6;
uniform float elapsed;
uniform int active_count;
uniform vec4 hits[8];   // xyz = point on resting mesh, w = time
uniform vec4 pushes[8]; // xyz = unit direction, w = strength

void vertex() {
    vec3 offset = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        if (i >= active_count) { break; }
        float age = elapsed - hits[i].w;
        float r = distance(VERTEX, hits[i].xyz);
        float t = age - r / max(speed, 0.001);
        if (t <= 0.0) { continue; }
        float wave = sin(6.2831853 * frequency * t) * exp(-damping * t - spread_loss * r);
        float dent = exp(-2.7 * r * r) * smoothstep(0.0, 0.105, age)
                   * exp(-7.0 * max(0.0, age - 0.11));
        float fade = 1.0 - smoothstep(5.0, 6.0, age);
        offset += pushes[i].xyz * pushes[i].w * (0.52 * wave + 0.65 * dent) * fade;
    }
    float mobility = use_vertex_pins ? clamp(COLOR.r, 0.0, 1.0) : 1.0;
    float len = length(offset);
    VERTEX += mobility * offset / max(1.0 + 0.15 * len, len / max(max_stretch, 0.001));
}

void fragment() {
    if (use_mask && texture(cord_mask, UV).a < 0.5) { discard; }
    ALBEDO = cord_color.rgb;
}
