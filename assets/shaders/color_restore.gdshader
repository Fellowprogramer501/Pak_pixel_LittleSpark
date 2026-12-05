shader_type canvas_item;
// Per-group colour restoration. saturation 0 = greyscale, 1 = full colour.
// Operates on texels only, so pixel-art outlines stay crisp.
uniform float saturation : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float g = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	vec3 rgb = mix(vec3(g), tex.rgb, saturation);
	COLOR = vec4(rgb, tex.a) * COLOR;
}
