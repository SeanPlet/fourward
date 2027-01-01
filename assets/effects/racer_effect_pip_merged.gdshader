// The three pips of the FLOW effects in the merged layout (scripts/racers/racer_effects.gd, layout
// MERGED; KI-071; task 03-traversal-feedback). TEMPORARY: the effects of Phase 09 replace these shapes;
// nothing here is final art.
//
// One multimesh holds the lit and the unlit pips: its mesh holds the three tier shapes and the ring of an
// unlit pip (`RacerEffects.merged_mesh`), each vertex with the index of its shape in UV2.x, and
// INSTANCE_CUSTOM.x holds the shape of the pip; the vertices of the other shapes are drawn as one point.
// Unshaded, alpha blended, both faces, the instance colour as albedo: as the StandardMaterial3D that
// draws the pips of the layout of one multimesh per shape.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, unshaded;

void vertex() {
	if (abs(UV2.x - INSTANCE_CUSTOM.x) > 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a;
}
