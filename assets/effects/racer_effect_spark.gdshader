// The Powerstep sparks of the FLOW effects (scripts/racers/racer_effects.gd; KI-071). TEMPORARY: the
// effects of Phase 09 replace these shapes; nothing here is final art.
//
// Each instance holds a spark as it was born, and the drawing moves it, so that the instance data
// change only when a spark is born or dies (`RacerEffectsModel.write_instances`):
// - the transform: the scale `spark_size_m`, at the place of the spark at the age `reference_age`
//   (`RacerEffectsModel.spark_reference`: the middle of its life, so that the bounds of the
//   multimesh, which the renderer makes from these places and sorts the transparent objects by,
//   lie where the sparks are drawn, as before the sparks moved here);
// - the colour: the colour of its tier, alpha 1;
// - INSTANCE_CUSTOM: xyz its velocity (m/s, world), w its birth (race seconds of drawn time).
// `now` is the race time of the drawn moment (`RacerEffectsModel.get_now`), `life` is
// `spark_seconds`, `gravity` is `spark_gravity_mps2`. The arithmetic is that of
// `RacerEffectsModel.spark_fade` and `spark_position`: the spark shrinks to half its size and fades
// out over its life, and flies from the shoe under gravity. Unshaded, alpha blended, both faces:
// as the StandardMaterial3D that drew the sparks before (vertex colour as albedo).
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
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * clamp(fade, 0.0, 1.0);
}
