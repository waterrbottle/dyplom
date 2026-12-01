shader_type canvas_item;

uniform float surface_y = 0.0;       // World Y coordinate where darkening starts
uniform float max_depth_y = 2000.0;  // World Y coordinate where tiles reach full darkness
uniform float min_brightness = 0.05; // Minimum brightness at max depth (0.0 = pure black)
uniform float falloff_curve = 1.5;   // 1.0 = linear, >1.0 = stays bright near surface then drops

varying vec2 world_pos;

void vertex() {
	// Convert vertex position to global world space
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	
	// Calculate normalized depth (0.0 at surface, 1.0 at max_depth_y)
	float depth_t = clamp((world_pos.y - surface_y) / (max_depth_y - surface_y), 0.0, 1.0);
	depth_t = pow(depth_t, falloff_curve);
	
	float brightness = mix(1.0, min_brightness, depth_t);
	
	// Darken RGB while keeping original alpha and vertex modulate intact
	COLOR = vec4(tex_color.rgb * COLOR.rgb * brightness, tex_color.a * COLOR.a);
}