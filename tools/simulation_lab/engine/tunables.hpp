// Every number the simulation reads, by name. Python fills these from the game's own
// resources/movement/*.tres and resources/flow/flow_config.tres; the defaults below equal those
// files on dev/fourward-autonomy 9b78c36. Lab-only values carry the prefix x_.
#pragma once
#include <map>
#include <string>
#include <vector>
#define TUNABLES(T) \
 T(ticks_per_second,60) \
 T(base_speed_mps,12.0) T(speed_cap_mps,18.0) T(lane_width_m,2.2) T(lane_change_seconds,0.16) \
 T(jump_apex_m,1.5) T(slide_seconds,0.7) T(jump_buffer_seconds,0.1) T(coyote_seconds,0.08) \
 T(lane_count,5) T(minor_recovery_seconds,0.35) T(major_recovery_seconds,1.2) \
 T(fall_recovery_seconds,1.5) T(recovery_protection_seconds,0.75) T(max_queued_lane_shifts,1) \
 T(jump_air_seconds,0.6) T(acceleration_ease_rate,4.0) T(min_acceleration_mps2,3.0) \
 T(slide_buffer_seconds,0.1) T(racer_width_m,0.6) T(racer_length_m,0.6) T(standing_height_m,1.8) \
 T(sliding_height_m,0.7) T(minor_hit_speed_factor,0.5) \
 T(meter_max_flow,100) T(combo_multiplier_cap,5) T(combo_tier_step,3) T(combo_grace_seconds,5.0) \
 T(group_cap_flow,40) T(launch_group_base_cap_flow,25) T(boost_threshold_flow,40) \
 T(boost_spend_flow,40) T(boost_multiplier,1.2) T(boost_seconds,1.5) \
 T(overdrive_threshold_flow,100) T(overdrive_spend_flow,100) T(overdrive_multiplier,1.25) \
 T(overdrive_seconds,1.8) T(boost_cooldown_seconds,0.5) T(crash_deduction_percent,50) \
 T(token_flow,2) T(perfect_dodge_flow,15) T(perfect_slide_flow,15) T(perfect_window_seconds,0.2) \
 T(trick_flow,10) T(perfect_landing_flow,15) T(trick_window_seconds,0.3) \
 T(landing_window_seconds,0.15) T(rail_grind_flow,10) T(route_transition_flow,20) \
 T(powerstep_flow,10) T(powerstep_chain_gap_seconds,1.8) T(powerstep_max_transitions,3) \
 T(powerstep_mult_1,1.08) T(powerstep_mult_2,1.15) T(powerstep_mult_3,1.25) \
 T(powerstep_sec_1,0.8) T(powerstep_sec_2,1.2) T(powerstep_sec_3,1.8) \
 T(powerstep_lockout_seconds,1.5) T(powerstep_cashout_variant,0) \
 T(powerstep_cash_1,8) T(powerstep_cash_2,24) T(powerstep_cash_3,60) \
 T(draft_min_gap_m,2.0) T(draft_max_gap_m,8.0) T(draft_lateral_tolerance_m,0.8) \
 T(draft_flow_per_second,3) T(draft_delay_seconds,0.5) T(draft_encounter_cap_flow,12) \
 T(draft_renewal_seconds,2.0) T(powerstep_challenge_window_seconds,0.4) \
 T(powerstep_commitment_factor,0.97) T(powerstep_commitment_seconds,0.3) \
 T(landing_penalty_speed_factor,0.85) T(draft_level_tolerance_m,1.8) \
 T(x_finish_grace_seconds,0) \
 T(x_token_radius_m,0.6) T(x_thief_cooldown,10) T(x_thief_targets,3) T(x_perfect_bonus,3) T(x_trick_burst,0.08) T(x_rocket_cooldown,3) T(x_overdrive_keeps_combo,0) \
 T(x_rubber_max_bonus,0) T(x_rubber_start_m,15) T(x_rubber_full_m,60) \
 T(x_rubber_leader_drag,0) \
 T(x_trail_flow_bonus,0) T(x_trail_flow_gap_m,12) \
 T(x_trail_recovery_cut,0) T(x_trail_recovery_gap_m,15) \
 T(x_comeback_tokens,0) \
 T(x_disrupt_seconds_scale,1) T(x_disrupt_immunity_seconds,1.0) T(x_disrupt_crash_flow,0) \
 T(x_attack_cooldown_scale,1) T(x_last_place_guard,0) \
 T(x_finale_from,2) T(x_finale_draft_scale,1) \
 T(x_card_strength,1)
struct Tunables {
#define DECL(n,d) double n = d;
  TUNABLES(DECL)
#undef DECL
  bool set(const std::string& k, double v) {
#define SETV(n,d) if (k == #n) { n = v; return true; }
    TUNABLES(SETV)
#undef SETV
    return false;
  }
};
