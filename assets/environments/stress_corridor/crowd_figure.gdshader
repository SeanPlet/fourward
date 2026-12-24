// Near crowd of the stress corridor (09: "simple instanced low-poly figures with shader-driven
// variation"; task 01-stress-corridor). TEMPORARY performance-prototype content, not the art of
// Phase 08. Drawn by MultiMesh chunks; nothing here runs on the CPU per spectator.
// Per instance: COLOR is the shirt colour (given like an albedo colour, sRGB);
// INSTANCE_CUSTOM.r is the phase of the cheer (0 to 1), .g its strength (0 to 1) and .b the shade
// of the trousers (0 to 1). The mesh is a figure 1.68 m tall with its feet at y = 0.
shader_type spatial;
render_mode cull_back, specular_disabled;

uniform float cheer_height = 0.09;
uniform float cheer_rate = 5.5;
uniform vec3 skin_color : source_color = vec3(0.86, 0.68, 0.55);
uniform float head_from = 1.42;
uniform float shirt_from = 0.8;

varying float local_height;
varying vec3 shirt;
varying float trousers;

vec3 srgb_to_linear(vec3 color) {
	vec3 low = color * (1.0 / 12.92);
	vec3 high = pow((color + vec3(0.055)) * (1.0 / 1.055), vec3(2.4));
	return mix(high, low, vec3(lessThan(color, vec3(0.04045))));
}

void vertex() {
	local_height = VERTEX.y;
	shirt = srgb_to_linear(COLOR.rgb);
	trousers = INSTANCE_CUSTOM.b;
	float wave = max(0.0, sin(TIME * cheer_rate + INSTANCE_CUSTOM.r * 6.2831853));
	VERTEX.y += wave * cheer_height * INSTANCE_CUSTOM.g * smoothstep(0.2, 1.6, VERTEX.y);
}

void fragment() {
	vec3 legs = mix(vec3(0.05, 0.06, 0.12), vec3(0.2, 0.18, 0.24), trousers);
	vec3 color = local_height > head_from ? skin_color : (local_height > shirt_from ? shirt : legs);
	ALBEDO = color;
	ROUGHNESS = 0.9;
}
