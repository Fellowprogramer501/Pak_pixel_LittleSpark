shader_type canvas_item;
// Lamp vignette: transparent in the middle, darker toward the corners.
// Drawn on a full-screen ColorRect; `strength` fades it in and out.
uniform vec2 center = vec2(0.36, 0.8);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float inner = 0.3;
uniform float outer = 1.1;
uniform float max_alpha = 0.65;
uniform vec4 tint : source_color = vec4(0.04, 0.02, 0.08, 1.0);
void fragment() {
	vec2 d = (UV - center) * vec2(1.7778, 1.0);
	float a = smoothstep(inner, outer, length(d)) * max_alpha * strength;
	COLOR = vec4(tint.rgb, a);
}
