// The streaks of the trail and the accent band of an Overdrive of the FLOW effects
// (scripts/racers/racer_effects.gd; KI-071). TEMPORARY: the effects of Phase 09 replace these shapes;
// nothing here is final art.
//
// Each instance holds a streak or a band as it was laid, and the drawing fades it, so that the
// instance data change only when one is laid or dies (`RacerEffectsModel.write_instances`): the
// transform where it lies, the colour of its source with the alpha it has when it is new (1 for a
// streak, 0.8 for a band), and INSTANCE_CUSTOM.w its birth (race seconds of drawn time). `now` is the
// race time of the drawn moment (`RacerEffectsModel.get_now`), `life` is `trail_seconds`: the
// arithmetic of `RacerEffectsModel.trail_fade` and `accent_fade`. Unshaded, alpha blended, both
// faces: as the StandardMaterial3D that drew them before (vertex colour as albedo).
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, unshaded;

uniform float now = 0.0;
uniform float life = 0.4;

varying flat float fade;

void vertex() {
	fade = max(0.0, 1.0 - (now - INSTANCE_CUSTOM.w) / life);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = clamp(COLOR.a * fade, 0.0, 1.0);
}
