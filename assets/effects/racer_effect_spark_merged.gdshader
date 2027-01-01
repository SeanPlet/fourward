// The sparks of the FLOW effects in the merged layout (scripts/racers/racer_effects.gd, layout MERGED;
// KI-071; task 03-traversal-feedback). TEMPORARY: the effects of Phase 09 replace these shapes; nothing
// here is final art.
//
// The arithmetic of racer_effect_spark.gdshader, for one multimesh that holds the sparks of every kind:
// its mesh holds every spark shape (`RacerEffects.merged_mesh`: the three tier shapes, then the star of
// a grind spark), each vertex with the index of its shape in UV2.x, and the alpha of the instance colour
// holds the shape of the spark (index x 0.25; every spark is born with alpha 1, so the drawing takes
// alpha 1). The vertices of the other shapes are drawn as one point, so they cover no pixel.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, unshaded, world_vertex_coords;

uniform float now = 0.0;
uniform float life = 0.3;
uniform float gravity = 6.0;
uniform float reference_age = 0.15;

varying flat float fade;

void vertex() {
	float age = max(now - INSTANCE_CUSTOM.w, 0.0);
	fade = max(0.0, 1.0 - (now - INSTANCE_CUSTOM.w) / life);
	vec3 reference = MODEL_MATRIX[3].xyz;
	VERTEX = reference + (VERTEX - reference) * (0.5 + 0.5 * fade)
			+ INSTANCE_CUSTOM.xyz * (age - reference_age)
			+ vec3(0.0, -0.5 * gravity * (age * age - reference_age * reference_age), 0.0);
	if (abs(UV2.x - COLOR.a * 4.0) > 0.5) {
		VERTEX = reference;
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = clamp(fade, 0.0, 1.0);
}
