// Tick-exact port of Fourward's as-built race rules (scripts/movement, scripts/flow, scripts/race on
// dev/fourward-autonomy 9b78c36), plus the lab's model of what is designed but not built yet
// (upgrade cards, attacks, tokens, in-race catch-up). Everything lab-only is marked LAB.
#pragma once
#include "course.hpp"
#include "tunables.hpp"
#include <array>
#include <cstdint>
#include <cstring>
namespace fw {
enum Ev : int { JUMP_STARTED = 1, LANDED = 2, LEFT_GROUND = 4, SLIDE_STARTED = 8, SLIDE_ENDED = 16, LANE_STARTED = 32,
  LANE_DONE = 64, HIT_MINOR = 128, HIT_MAJOR = 256, FELL = 512, RECOVERY_ENDED = 1024, PROT_ENDED = 2048, LAUNCHED = 4096,
  ROUTE_CHANGED = 8192, GRIND_STARTED = 1 << 14, GRIND_ENDED = 1 << 15, GRIND_HOPPED = 1 << 16, TRANSFER_STARTED = 1 << 17,
  GRIND_TRANSFERRED = 1 << 18, GRIND_LOST = 1 << 19, TRANSFER_MISSED = 1 << 20, SHIELDED = 1 << 21 };
constexpr int HARM = HIT_MINOR | HIT_MAJOR | FELL;
enum In : int { I_LEFT = 1, I_RIGHT = 2, I_JUMP = 4, I_CONTEXT = 8, I_SLIDE = 16, I_POWERSTEP = 32, I_BOOST = 64, I_CARD = 128 };
enum Mode { GROUNDED, AIRBORNE, SLIDING, RECOVERING, GRINDING };
enum Rec { R_NONE, R_MINOR, R_MAJOR, R_FALL };
constexpr double TOL = 0.000000001;
constexpr int NO_ID = -1;
struct Input { int pressed = 0, held = 0; };

// ---- cards (02). LAB: designed, not built; magnitudes are the pack's starter numbers or, where the
// pack gives none, the lab's own assumption (see reports/ASSUMPTIONS.md).
enum Card { C_DOUBLE_JUMP, C_AIR_DASH, C_ROCKET_SLIDE, C_SUPER_SPRING, C_FEATHERWEIGHT, C_LANE_BLINK, C_LONG_JUMPER,
  C_WALL_RUNNER, C_BUBBLE_SHIELD, C_GHOST_RUNNER, C_QUICK_RECOVERY, C_RUBBER_BODY, C_SECOND_CHANCE, C_REFLECT,
  C_UNSTOPPABLE, C_COIN_FUEL, C_SLIPSTREAM, C_NEAR_MISS, C_PERFECT_RUNNER, C_ADRENALINE, C_UNDERDOG, C_OVERDRIVE,
  C_BANANA_TRAIL, C_SHOCKWAVE, C_STICKY_BOMB, C_RAM, C_EMP, C_OIL_SLICK, C_GIANT_MODE, C_TINY_TERROR, C_TIME_THIEF,
  C_COPYCAT, C_PORTAL_RUNNER, C_TURBO_WINGS, C_TRICKSTER, C_FLOW_MASTER, C_RAIL_KING, C_COUNTERATTACK,
  C_COMBO_INSURANCE, C_PRECISION, C_DRAFT_KICK, C_LAST_LAP, C_PACK_HUNTER, CARD_COUNT };

struct Params {
  double dt; int lane_change, slide, jbuf, sbuf, coyote, air, rminor, rmajor, rfall, prot;
  double base, cap, ease, min_step, jump_v, g, gstep, hstep; int queue; double w, len, stand, low, minor_factor, lane_width;
  void build(const Tunables& t) {
    int tps = (int)t.ticks_per_second; auto s2t = [&](double x) { return Course::s2t(x, tps); };
    dt = 1.0 / tps; lane_change = s2t(t.lane_change_seconds); slide = s2t(t.slide_seconds); jbuf = s2t(t.jump_buffer_seconds);
    sbuf = s2t(t.slide_buffer_seconds); coyote = s2t(t.coyote_seconds); air = s2t(t.jump_air_seconds);
    rminor = s2t(t.minor_recovery_seconds); rmajor = s2t(t.major_recovery_seconds); rfall = s2t(t.fall_recovery_seconds);
    prot = s2t(t.recovery_protection_seconds); base = t.base_speed_mps; cap = t.speed_cap_mps;
    ease = 1.0 - std::exp(-t.acceleration_ease_rate * dt); min_step = t.min_acceleration_mps2 * dt;
    double as = double(air) * dt; jump_v = 4.0 * t.jump_apex_m / as; g = 8.0 * t.jump_apex_m / (as * as);
    gstep = g * dt; hstep = 0.5 * g * dt * dt; queue = (int)t.max_queued_lane_shifts; w = t.racer_width_m; len = t.racer_length_m;
    stand = t.standing_height_m; low = t.sliding_height_m; minor_factor = t.minor_hit_speed_factor; lane_width = t.lane_width_m;
  }
};
struct Motion {
  int route = 0, mode = GROUNDED; double s = 0, lateral = 0, height = 0, v = 0, vs = 0;
  int lane_from = 0, lane_to = 0, lc_done = 0, queued = 0, qbits = 0, jbuf = 0, sbuf = 0, coyote = 0, slide_left = 0;
  bool low = false; int recovery = R_NONE, rec_left = 0, prot_left = 0, spent = NO_ID, lost_proxy = NO_ID; double lost_s = 0;
  bool changing() const { return lane_to != lane_from; }
};
struct GrindSt { int rail = 0, transfer = 0, exit_rail = 0, exit_kind = 0, transition = 0, entry_tick = -1, jump_tick = -1; };
struct Report { int tick = 0, proxy = NO_ID, rail = 0, transfer = 0, missed = 0, connector = -1, anchor = -1; double mapped0 = 0; bool airborne = false; };
struct Group { int id, kind, mult, base, credited; };
struct Flow { int meter = 0, combo = 0, grace = 0; int boost = 0, boost_left = 0, cooldown = 0;
  bool held = false; int chain = 0, charge = 0, last_q = -1, last_id = -1, turbo = 0, turbo_left = 0, lockout = 0, skid = 0;
  std::vector<int> keys; std::vector<Group> groups; };
struct LaunchSt { int idx = -1, off = 0, contact = -1, trick = -1, landing = -1, missed = -1; };
struct DraftSt { int verdict = 0, ticks = 0, accrual = 0, enc = 0, outside = 0, points = 0; };
struct Attempt { int opp, start, last_safe, verdict; bool skid; };
struct Stats { int minor = 0, major = 0, falls = 0, shielded = 0, pdodge = 0, pslide = 0, tricks = 0, landings = 0, penalties = 0, grinds = 0,
  transitions = 0, powersteps = 0, granted = 0, spent = 0, boosts = 0, overdrives = 0, turbos = 0, cashouts = 0, skids = 0,
  draft_flow = 0, token_flow = 0, tokens = 0, mult_ticks = 0, max_combo = 0, attacks = 0, attacks_hit = 0, disrupted = 0, disrupted_ticks = 0,
  lead_ticks = 0, actives = 0, branches = 0, passes = 0, passed = 0, recover_ticks = 0; double vmax = 0; int lost = 0; };
// LAB: effects that cards and attacks put on a racer.
struct Effects {
  int speed_left = 0; double speed_mult = 1; int slow_left = 0; double slow = 1; int immune = 0; int phase = 0; int giant = 0;
  int shield = 0, insurance = 0, reflect = 0, second = 0, air_jumps = 0; int blink_cd = 0, rocket_cd = 0, adrenaline_cd = 0,
  shock_cd = 0, thief_cd = 0, ram_cd = 0, active_cd = 0, suppressed = 0, pack_cd = 0, pack_seen = 0, wings = 0; bool blink_change = false; };

struct Racer {
  int slot = 0; Params p; Motion m; GrindSt g; Flow f; LaunchSt l; DraftSt d; std::vector<Attempt> att; std::vector<int> att_seen; Report rep;
  int stage = 0, stage_entry = 0; double progress = 0, stage_prog = 0; bool finished = false; int finish_tick = 0; double finish_frac = 0; int last_lc = -1000;
  double scale = 1; int last_bits = 0; Stats st; std::array<uint8_t, CARD_COUNT> cards{}; int active = -1; Effects e;
  size_t token_at = 0; int token_route = 0; bool rail_ok = true;
  bool has(int c) const { return cards[c] != 0; }
  bool combo_hint() const { return f.combo >= 3; }
};
struct Trap { int route, lane, owner; double s0, s1; int until, kind; unsigned done; int born; }; // LAB: kind 0 banana, 1 oil
struct Shot { int from, target, arrive, warn; bool dodged = false; bool live = true; int lane; }; // LAB: sticky bomb
struct RowNote { int tick, slot, type; double s, lateral; int route; };

class Race {
 public:
  const Course& c; const Tunables& t; Params base; int tps, start_tick, limit; int tick = 0; bool ended = false; int grace_end = 1 << 30;
  std::vector<Racer> r; std::vector<int> ranking; std::vector<Trap> traps; std::vector<Shot> shots;
  int win_ticks, challenge, grace_t, boost_t, over_t, cool_t, gap_t, lock_t, commit_t, turbo_t[3]; double turbo_m[3];
  int trick_t, land_t, contact_limit, draft_delay, draft_renew; int lead_changes = 0, rank_changes = 0; std::vector<RowNote>* notes = nullptr;
  double last_lead_gap = 0;
  Race(const Course& course, const Tunables& tun, int n) : c(course), t(tun) {
    base.build(t); tps = (int)t.ticks_per_second; auto s2t = [&](double x) { return Course::s2t(x, tps); };
    start_tick = s2t(c.countdown); limit = s2t(c.limit);
    win_ticks = s2t(t.perfect_window_seconds); challenge = s2t(t.powerstep_challenge_window_seconds); grace_t = s2t(t.combo_grace_seconds);
    boost_t = s2t(t.boost_seconds); over_t = s2t(t.overdrive_seconds); cool_t = s2t(t.boost_cooldown_seconds); gap_t = s2t(t.powerstep_chain_gap_seconds);
    lock_t = s2t(t.powerstep_lockout_seconds); commit_t = s2t(t.powerstep_commitment_seconds);
    turbo_t[0] = s2t(t.powerstep_sec_1); turbo_t[1] = s2t(t.powerstep_sec_2); turbo_t[2] = s2t(t.powerstep_sec_3);
    turbo_m[0] = t.powerstep_mult_1; turbo_m[1] = t.powerstep_mult_2; turbo_m[2] = t.powerstep_mult_3;
    trick_t = s2t(t.trick_window_seconds); land_t = s2t(t.landing_window_seconds); contact_limit = s2t(10.0);
    draft_delay = s2t(t.draft_delay_seconds); draft_renew = s2t(t.draft_renewal_seconds);
    r.resize(n);
    for (int i = 0; i < n; i++) { r[i].slot = i; r[i].p = base; int lane = c.start_lanes[i]; r[i].m.lane_from = r[i].m.lane_to = lane; r[i].m.lateral = c.center(0, lane); r[i].f.keys.reserve(64); r[i].f.groups.reserve(64); }
    rank();
  }
  // LAB: derived stats are recomputed from baseline plus cards, as 02 asks.
  void apply_cards(Racer& a) {
    double k = t.x_card_strength; auto s2t = [&](double x) { return Course::s2t(x, tps); };
    a.p = base;
    if (a.has(C_SUPER_SPRING)) { double up = 1 + k * (a.cards[C_SUPER_SPRING] > 1 ? 0.225 : 0.15); double apex = t.jump_apex_m * up; a.p.jump_v = std::sqrt(2 * base.g * apex); }
    if (a.has(C_QUICK_RECOVERY)) { double f = 1 - k * (a.cards[C_QUICK_RECOVERY] > 1 ? 0.235 : 0.15); a.p.rminor = s2t(t.minor_recovery_seconds * f); a.p.rmajor = s2t(t.major_recovery_seconds * f); a.p.rfall = s2t(t.fall_recovery_seconds * f); }
    if (a.has(C_RUBBER_BODY)) a.p.minor_factor = std::min(1.0, base.minor_factor + 0.25 * k);
    a.e.shield = a.has(C_BUBBLE_SHIELD); a.e.insurance = a.has(C_COMBO_INSURANCE); a.e.reflect = a.has(C_REFLECT); a.e.second = a.has(C_SECOND_CHANCE);
    a.e.air_jumps = a.has(C_DOUBLE_JUMP);
  }
  int sec(double x) const { return Course::s2t(x, tps); }
  int lanes_on(int route) const { return c.routes[route].lanes; }
  int nearest(double lateral, int lanes) const { int l = (int)std::llround(lateral / base.lane_width + 0.5 * double(lanes - 1)); return std::clamp(l, 0, lanes - 1); }
  // ---- hazard field
  static double frac(int tk, int first, int way, bool back) { int e = tk - first; if (e <= 0 || way <= 0) return 0.0;
    if (back) { int ph = e % (2 * way); if (ph > way) ph = 2 * way - ph; return double(ph) / double(way); } return e >= way ? 1.0 : double(e) / double(way); }
  double shift(const Proxy& p, int tk) const { return p.way_ticks <= 0 ? 0.0 : frac(tk, p.start_tick, p.way_ticks, p.back); }
  double bound(const Proxy& p, int b, int tk) const { return p.box[b] + p.delta[b >> 1] * shift(p, tk); }
  double sweep(const Proxy& p, int tk, double s0, double l0, double h0, double s1, double l1, double h1, double hl, double hw, double body) const {
    double sh0 = 0, sh1 = 0; if (p.way_ticks > 0) { sh0 = shift(p, tk); sh1 = shift(p, tk + 1); }
    double enter = -INF, leave = INF;
    for (int ax = 0; ax < 3; ax++) {
      double d = p.delta[ax], moved = d * sh0, a0, a1, lo, hi;
      if (ax == 0) { a0 = s0; a1 = s1; lo = s0 - hl; hi = s0 + hl; } else if (ax == 1) { a0 = l0; a1 = l1; lo = l0 - hw; hi = l0 + hw; } else { a0 = h0; a1 = h1; lo = h0; hi = h0 + body; }
      double speed = (a1 - a0) - (d * sh1 - moved), ahead = (p.box[2*ax+1] + moved) - lo, behind = hi - (p.box[2*ax] + moved);
      if (speed > 0.0) { enter = std::max(enter, -behind / speed); leave = std::min(leave, ahead / speed); }
      else if (speed < 0.0) { enter = std::max(enter, ahead / speed); leave = std::min(leave, -behind / speed); }
      else if (ahead <= 0.0 || behind <= 0.0) return -1.0;
    }
    if (enter >= leave || enter >= 1.0 || leave <= 0.0) return -1.0;
    return std::max(enter, 0.0);
  }
  int solid_hit(const Racer& a, int tk, double s0, double l0, double h0, double body) const {
    const Motion& m = a.m; const Route& rt = c.routes[m.route]; double hl = 0.5 * a.p.len, hw = 0.5 * a.p.w;
    double low = std::min(s0, m.s) - hl, high = std::max(s0, m.s) + hl;
    int place = (int)(std::lower_bound(rt.reach0.begin(), rt.reach0.end(), high) - rt.reach0.begin()) - 1, best = -1; double be = INF;
    while (place >= 0 && rt.reach1far[place] > low) { int i = rt.order[place--]; const Proxy& p = c.proxies[i];
      if (p.gap || p.id == m.spent) continue; if (a.e.giant > 0 && !p.major) continue;
      double e = sweep(p, tk, s0, l0, h0, m.s, m.lateral, m.height, hl, hw, body); if (e == -1.0) continue;
      if (e < be || (e == be && i < best)) { best = i; be = e; } }
    return best;
  }
  bool holds(const Proxy& p, int tk, double s, double lat) const { double sh = shift(p, tk), mv = p.delta[0] * sh;
    if (s <= p.box[0] + mv || s >= p.box[1] + mv) return false; mv = p.delta[1] * sh; return lat > p.box[2] + mv && lat < p.box[3] + mv; }
  int gap_at(int route, int tk, double s, double lat, int skip) const { const Route& rt = c.routes[route];
    int place = (int)(std::lower_bound(rt.reach0.begin(), rt.reach0.end(), s) - rt.reach0.begin()) - 1, best = -1;
    while (place >= 0 && rt.reach1far[place] > s) { int i = rt.order[place--]; const Proxy& p = c.proxies[i]; if (!p.gap || p.id == skip) continue;
      if ((best < 0 || i < best) && holds(p, tk, s, lat)) best = i; }
    return best; }
  int overlap(int route, int tk, double s, double lat, double h, double hl, double hw, double body) const { const Route& rt = c.routes[route];
    double low = s - hl; int place = (int)(std::lower_bound(rt.reach0.begin(), rt.reach0.end(), s + hl) - rt.reach0.begin()) - 1, best = -1;
    while (place >= 0 && rt.reach1far[place] > low) { int i = rt.order[place--]; const Proxy& p = c.proxies[i]; if (best >= 0 && i > best) continue;
      if (p.gap) { if (holds(p, tk, s, lat)) best = i; continue; }
      double sh = shift(p, tk), mv = p.delta[0] * sh; if (s + hl <= p.box[0] + mv || s - hl >= p.box[1] + mv) continue;
      mv = p.delta[1] * sh; if (lat + hw <= p.box[2] + mv || lat - hw >= p.box[3] + mv) continue;
      mv = p.delta[2] * sh; if (h + body > p.box[4] + mv && h < p.box[5] + mv) best = i; }
    return best; }
  const Launch* ramp_under(int route, double s, int lane) const { for (auto& a : c.launches) if (route == a.route && s >= a.start && s < a.lip && (a.lanes >> lane & 1)) return &a; return nullptr; }
  static double ramp_h(const Launch& a, double s) { return a.lip_h * (s - a.start) / (a.lip - a.start); }
  // ---- integrator
  int end_slide(Motion& m) { m.mode = GROUNDED; m.low = false; m.slide_left = 0; return SLIDE_ENDED; }
  int leave_ground(Racer& a) { Motion& m = a.m; int e = LEFT_GROUND; if (m.mode == SLIDING) e |= end_slide(m); m.mode = AIRBORNE; m.vs = 0; m.coyote = a.p.coyote; return e; }
  int press_lane(Racer& a, int dir) { Motion& m = a.m; int n = lanes_on(m.route);
    if (!m.changing()) { int to = m.lane_from + dir; if (to < 0 || to >= n) return 0; m.lane_to = to; m.lc_done = 0; return LANE_STARTED; }
    if (m.queued >= a.p.queue) return 0; int fl = m.lane_to + dir; for (int i = 0; i < m.queued; i++) fl += (m.qbits >> i & 1) ? 1 : -1;
    if (fl < 0 || fl >= n) return 0; if (dir > 0) m.qbits |= 1 << m.queued; m.queued++; return 0; }
  int try_jump(Racer& a) { Motion& m = a.m; if (m.jbuf <= 0) return 0;
    if (m.mode == AIRBORNE && m.coyote <= 0) { if (a.e.air_jumps > 0 && m.height > 0.35) { a.e.air_jumps--; m.vs = a.p.jump_v * 0.85; m.jbuf = 0; } return 0; } // LAB: double jump
    int e = JUMP_STARTED; if (m.mode == SLIDING) e |= end_slide(m); m.mode = AIRBORNE; m.vs = a.p.jump_v; m.jbuf = 0; m.coyote = 0; return e; }
  int try_slide(Racer& a) { Motion& m = a.m; if (m.sbuf <= 0 || m.mode != GROUNDED) return 0; m.mode = SLIDING; m.low = true; m.slide_left = a.p.slide; m.sbuf = 0; return SLIDE_STARTED; }
  void forward(Racer& a, double mult, double cap) { Motion& m = a.m; double mu = mult > 0.0 ? mult : 0.0; double target = std::min(a.p.base * mu, cap);
    double old = std::clamp(m.v, 0.0, cap), gap = target - old, ch = std::max(std::fabs(gap) * a.p.ease, a.p.min_step), nv = target;
    if (gap > 0.0) nv = std::min(old + ch, target); else if (gap < 0.0) { nv = std::max(old - ch, target); if (a.cards[C_LONG_JUMPER] && m.mode == AIRBORNE) nv = old; }
    m.v = nv; m.s += 0.5 * (old + nv) * a.p.dt; }
  int lateral(Racer& a) { Motion& m = a.m; if (!m.changing()) return 0; m.lc_done++; double tl = c.center(m.route, m.lane_to);
    int need = a.e.blink_change ? std::max(1, a.p.lane_change * 5 / 8) : a.p.lane_change;
    if (m.lc_done < need) { double sl = c.center(m.route, m.lane_from); double pr = double(m.lc_done) / double(need); m.lateral = sl + (tl - sl) * pr; return 0; }
    m.lateral = tl; m.lane_from = m.lane_to; m.lc_done = 0; a.e.blink_change = false; int e = LANE_DONE;
    if (m.queued > 0) { int d = (m.qbits & 1) ? 1 : -1; m.qbits >>= 1; m.queued--; m.lane_to = m.lane_from + d; e |= LANE_STARTED; } return e; }
  int follow_ramp(Racer& a, double s0, double l0, double h0) { Motion& m = a.m; int n = lanes_on(m.route), lane = nearest(m.lateral, n);
    const Launch* from = ramp_under(m.route, s0, nearest(l0, n));
    if (from && m.s >= from->lip && (from->lanes >> lane & 1)) { int e = LAUNCHED; if (m.mode == SLIDING) e |= end_slide(m);
      double af = a.p.dt * (m.s - from->lip) / (m.s - s0); m.mode = AIRBORNE; m.height = from->lip_h + from->speed * af - 0.5 * a.p.g * af * af; m.vs = from->speed - a.p.g * af; m.coyote = 0; return e; }
    const Launch* un = ramp_under(m.route, m.s, lane); if (un) { m.height = ramp_h(*un, m.s); return 0; }
    return h0 > 0.0 ? leave_ground(a) : 0; }
  void stop_at(Motion& m, double s, double lat, int lane) { m.s = s; m.lateral = lat; m.height = 0; m.v = 0; m.vs = 0; m.mode = RECOVERING; m.low = false; m.lane_from = m.lane_to = lane; m.lc_done = 0; m.queued = m.qbits = 0; m.jbuf = m.sbuf = m.coyote = m.slide_left = m.prot_left = 0; }
  int crash(Racer& a, double cs, double cl) { Motion& m = a.m; int e = HIT_MAJOR; if (m.mode == SLIDING) e |= end_slide(m); int n = lanes_on(m.route);
    stop_at(m, cs, cl, nearest(cl, n)); m.recovery = R_MAJOR; m.rec_left = recovery_ticks(a, a.p.rmajor, true); return e; }
  // LAB: second chance, and the trailing-racer recovery cut.
  int recovery_ticks(Racer& a, int ticks, bool big) { double f = 1; if (big && a.e.second) { a.e.second = 0; f *= 0.5; }
    if (t.x_trail_recovery_cut > 0 && leader_gap(a) > t.x_trail_recovery_gap_m) f *= 1 - t.x_trail_recovery_cut; return f == 1 ? ticks : std::max(1, (int)std::llround(ticks * f)); }
  double leader_gap(const Racer& a) const { double best = a.progress; for (auto& o : r) best = std::max(best, o.finished ? c.finish : o.progress); return best - a.progress; }
  bool lane_meets(const Racer& a, int lane, double lo, double hi) const { double ce = c.center(a.m.route, lane), hw = 0.5 * a.p.w; return ce + hw > lo && ce - hw < hi; }
  int stumble(Racer& a, const Proxy& p, int tk, int before, bool was_changing, int le) { Motion& m = a.m; m.v *= a.p.minor_factor; m.jbuf = m.sbuf = m.coyote = 0; m.queued = m.qbits = 0;
    m.recovery = R_MINOR; m.rec_left = recovery_ticks(a, a.p.rminor, false); m.prot_left = 0; if (!was_changing) return le;
    bool done = (le & LANE_DONE) != 0; int target = done ? m.lane_from : m.lane_to; double lo = bound(p, 2, tk + 1), hi = bound(p, 3, tk + 1); int n = lanes_on(m.route);
    bool turn = before >= 0 && before < n && lane_meets(a, target, lo, hi) && !lane_meets(a, before, lo, hi); int e = le;
    if (done) { e &= ~LANE_STARTED; m.lane_to = m.lane_from; m.lc_done = 0; if (turn) { m.lane_to = before; e |= LANE_STARTED; } }
    else if (turn) { m.lane_from = target; m.lane_to = before; m.lc_done = a.p.lane_change - m.lc_done; if (m.lc_done < 0) m.lc_done = 0; }
    return e; }
  int fall(Racer& a) { Motion& m = a.m; const auto& an = c.stage_anchors[a.stage]; int ch = -1; double ps = m.lost_s; int lane = m.lane_to, n = lanes_on(m.route);
    for (size_t i = 0; i < an.size(); i++) { if (an[i].route != m.route || an[i].s > m.lost_s) continue; if (ch < 0 || an[i].s > ps) { ch = (int)i; ps = an[i].s; lane = std::clamp(an[i].lane, 0, n - 1); } }
    stop_at(m, ps, c.center(m.route, lane), lane); m.recovery = R_FALL; m.rec_left = recovery_ticks(a, a.p.rfall, true); m.spent = m.lost_proxy; a.rep.proxy = m.lost_proxy; return FELL; }
  int end_recovery(Racer& a, int tk) { Motion& m = a.m; if (m.recovery == R_MAJOR) { int lane = free_lane(a, tk); m.lane_from = m.lane_to = lane; m.lateral = c.center(m.route, lane); }
    if (m.recovery == R_MAJOR) { if (a.has(C_ADRENALINE) && a.e.adrenaline_cd <= 0) { speed_up(a, 1.10, 1.0); a.e.adrenaline_cd = sec(12); } if (a.has(C_UNSTOPPABLE)) a.e.immune = std::max(a.e.immune, sec(3.0)); } // LAB
    if (m.mode == RECOVERING) m.mode = GROUNDED; m.recovery = R_NONE; m.prot_left = a.p.prot; return RECOVERY_ENDED; }
  int free_lane(const Racer& a, int tk) const { const Motion& m = a.m; int own = m.lane_to, n = lanes_on(m.route); double hl = 0.5 * a.p.len + TOL, hw = 0.5 * a.p.w; int near = m.lateral > c.center(m.route, own) ? 1 : -1;
    for (int d = 0; d < n; d++) for (int sd : {near, -near}) { int lane = own + sd * d; if (lane < 0 || lane >= n || (d == 0 && sd != near)) continue;
      if (overlap(m.route, tk + 1, m.s, c.center(m.route, lane), 0.0, hl, hw, a.p.stand) < 0) return lane; } return own; }
  void note_lost(Motion& m, int gap, int tk, double s0) { m.lost_proxy = NO_ID; m.lost_s = s0; if (gap >= 0) { const Proxy& p = c.proxies[gap]; m.lost_proxy = p.id; m.lost_s = std::min(s0, bound(p, 0, tk + 1)); } }
  int rail_index(int id) const { for (size_t i = 0; i < c.rails.size(); i++) if (c.rails[i].id == id) return (int)i; return -1; }
  int transfer_index(int id) const { for (size_t i = 0; i < c.transfers.size(); i++) if (c.transfers[i].id == id) return (int)i; return -1; }
  double rail_h(int i, double s) const { return profile(c.rails[i].hs, c.rails[i].hm, s); }
  void release_rail(Racer& a) { a.rep.rail = a.g.rail; a.rep.transfer = a.g.transfer; a.g.rail = 0; a.g.transfer = 0; }

  int integrate(Racer& a, int pressed, double mult, int tk) {
    Motion& m = a.m; GrindSt& g = a.g; const bool rails = !c.rails.empty() || any_technical(); a.rep = Report(); a.rep.tick = tk; int ev = 0; int rail = -1;
    if (m.mode == GRINDING) { rail = rail_index(g.rail); if (rail < 0) { m.mode = AIRBORNE; m.vs = 0; } }
    if (m.mode == SLIDING && m.slide_left <= 0) ev |= end_slide(m);
    int dir = 0; bool L = pressed & I_LEFT, R = pressed & I_RIGHT; if (L != R) dir = R ? 1 : -1;
    if (pressed & (I_JUMP | I_CONTEXT)) m.jbuf = a.p.jbuf + 1; if (pressed & I_SLIDE) m.sbuf = a.p.sbuf + 1;
    if (m.rec_left <= 0) {
      if (rail >= 0 && (pressed & I_CONTEXT)) { release_rail(a); m.mode = AIRBORNE; m.vs = a.p.jump_v; m.jbuf = 0; m.coyote = 0; ev |= GRIND_HOPPED; rail = -1; }
      if (rail >= 0) { if (dir) ev |= press_transfer(a, rail, dir); }
      else { if (dir) { int got = press_lane(a, dir); if ((got & LANE_STARTED) && a.cards[C_LANE_BLINK] && a.e.blink_cd <= 0) { a.e.blink_change = true; a.e.blink_cd = sec(5); } ev |= got; }
        if (m.jbuf > 0) ev |= try_jump(a); if (m.sbuf > 0) ev |= try_slide(a); } }
    if (m.coyote > 0) m.coyote--;
    double s0 = m.s, l0 = m.lateral, h0 = m.height; bool low = m.low; int before = m.lane_from; bool was_changing = m.changing(), was_air = m.mode == AIRBORNE, grinding = rail >= 0; int le = 0;
    if (m.mode != RECOVERING) {
      forward(a, mult, grinding ? std::min(a.p.cap, c.rails[rail].cap) : a.p.cap); if (was_changing) le = lateral(a);
      if (was_air) { double soft = 1; if (m.vs < 0 && (a.cards[C_FEATHERWEIGHT] || a.e.wings > 0)) soft = a.e.wings > 0 ? 0.35 : 0.85; // LAB
        m.height += m.vs * a.p.dt - a.p.hstep * soft; m.vs -= a.p.gstep * soft; }
      else if (grinding) { double h = rail_h(rail, m.s); if (g.transfer) { int ti = transfer_index(g.transfer); if (ti >= 0) { double th = rail_h(c.transfers[ti].to, m.s); h = !m.changing() ? th : h + (th - h) * (double(m.lc_done) / double(a.p.lane_change)); } } m.height = h; }
      else { if (m.mode == SLIDING) m.slide_left--; if (m.s >= c.ramps0 && s0 < c.ramps1 && !c.launches.empty()) ev |= follow_ramp(a, s0, l0, h0); } }
    bool rec_started = false;
    if (m.rec_left <= 0 && m.prot_left <= 0 && a.e.phase <= 0) {
      double body = low ? a.p.low : a.p.stand; int hit = solid_hit(a, tk, s0, l0, h0, body);
      if (hit >= 0) { const Proxy& p = c.proxies[hit];
        if (a.e.shield > 0) { a.e.shield--; m.spent = p.id; ev |= SHIELDED; a.st.shielded++; } // LAB: bubble shield
        else { double e = sweep(p, tk, s0, l0, h0, m.s, m.lateral, m.height, 0.5 * a.p.len, 0.5 * a.p.w, body); double cs = s0 + (m.s - s0) * e, cl = l0 + (m.lateral - l0) * e; a.rep.proxy = p.id;
          if (grinding) { release_rail(a); m.mode = AIRBORNE; m.vs = 0; m.coyote = 0; ev |= GRIND_LOST; }
          if (p.major) { le = 0; ev |= crash(a, cs, cl); } else { le = stumble(a, p, tk, before, was_changing, le); ev |= HIT_MINOR; }
          m.spent = p.id; rec_started = true; } } }
    ev |= le;
    if (grinding && !rec_started) ev = ride(a, rail, ev);
    if (c.routes.size() > 1 && m.mode != RECOVERING) { int k = -1; for (int i : c.routes[m.route].leaving) { const Connector& q = c.connectors[i]; if (s0 < q.from_s && m.s >= q.from_s && m.lane_to >= q.first && m.lane_to < q.first + q.count) { k = i; break; } }
      if (k >= 0 && h0 >= 0.0) { const Connector& q = c.connectors[k]; s0 = q.to_s + (s0 - q.from_s); ev |= take(a, k); a.rep.connector = k; a.rep.mapped0 = s0; } }
    bool snapped = false;
    if (rails) { a.rep.airborne = was_air;
      if (!grinding && !rec_started && m.rec_left <= 0 && !(ev & ROUTE_CHANGED) && (m.mode == GROUNDED || m.mode == AIRBORNE)) { int i = rail_entry(m, h0); if (i >= 0) { ev |= snap(a, i); snapped = true; } } }
    if (m.mode != RECOVERING && !grinding && !snapped) { int gap = -1; bool on = true; if (c.routes.size() > 1 && m.s > c.routes[m.route].end) on = false;
      if (on && m.rec_left <= 0 && m.prot_left <= 0) { gap = gap_at(m.route, tk + 1, m.s, m.lateral, m.spent); on = gap < 0; }
      if (was_air) { double fl = 0; if (!c.launches.empty() && m.s >= c.ramps0 && m.s < c.ramps1) { const Launch* q = ramp_under(m.route, m.s, nearest(m.lateral, lanes_on(m.route))); if (q) fl = ramp_h(*q, m.s); }
        if (m.vs <= 0.0 && h0 >= 0.0 && m.height <= fl + TOL) { if (on) { m.height = fl; m.vs = 0; m.mode = GROUNDED; m.coyote = 0; ev |= LANDED; a.e.air_jumps = a.cards[C_DOUBLE_JUMP] ? 1 : 0; if (m.rec_left <= 0) ev |= try_jump(a); } else note_lost(m, gap, tk, s0); } }
      else if (!on) { ev |= leave_ground(a); note_lost(m, gap, tk, s0); }
      if (!rec_started && m.mode == AIRBORNE && m.height <= TOL && m.vs <= 0.0 && m.coyote <= 0) { ev |= fall(a); rec_started = true; } }
    if (m.jbuf > 0) m.jbuf--; if (m.sbuf > 0) m.sbuf--;
    if (rec_started) return ev;
    if (m.rec_left > 0) { if (--m.rec_left == 0) { ev |= end_recovery(a, tk); a.rep.proxy = m.spent; } }
    else if (m.prot_left > 1) m.prot_left--;
    else if (m.prot_left == 1 && overlap(m.route, tk + 1, m.s, m.lateral, m.height, 0.5 * a.p.len, 0.5 * a.p.w, m.low ? a.p.low : a.p.stand) < 0) { m.prot_left = 0; ev |= PROT_ENDED; }
    return ev;
  }
  int technical_cache = -1; bool any_technical() { if (technical_cache < 0) { technical_cache = 0; for (auto& q : c.connectors) if (q.technical) technical_cache = 1; } return technical_cache; }
  int press_transfer(Racer& a, int rail, int dir) { if (a.g.transfer) return 0; for (size_t i = 0; i < c.transfers.size(); i++) { auto& q = c.transfers[i]; if (q.from == rail && q.dir == dir && a.m.s >= q.at && a.m.s < q.close) { a.m.lane_to = c.rails[q.to].lane; a.m.lc_done = 0; a.g.transfer = q.id; a.rep.transfer = q.id; return TRANSFER_STARTED; } }
    for (auto& q : c.transfers) if (q.from == rail && q.dir == dir) { a.rep.missed = q.id; return TRANSFER_MISSED; } return 0; }
  int ride(Racer& a, int rail, int ev) { Motion& m = a.m; GrindSt& g = a.g;
    if (g.transfer) { if (m.changing()) return ev; int ti = transfer_index(g.transfer); a.rep.rail = g.rail; a.rep.transfer = g.transfer; g.transfer = 0; if (ti < 0) return ev; g.rail = c.rails[c.transfers[ti].to].id; return (ev & ~LANE_DONE) | GRIND_TRANSFERRED; }
    if (m.s < c.rails[rail].end) return ev; release_rail(a); if (m.height <= TOL) { m.height = 0; m.mode = GROUNDED; } else { m.mode = AIRBORNE; m.vs = 0; m.coyote = a.p.coyote; } return ev | GRIND_ENDED; }
  int take(Racer& a, int k) { Motion& m = a.m; const Connector& q = c.connectors[k]; int ev = ROUTE_CHANGED; m.route = q.to_route; m.s = q.to_s + (m.s - q.from_s); m.lateral += q.shift; m.lane_from += q.offset; m.lane_to += q.offset;
    int n = lanes_on(m.route), lane = m.lane_to; for (int i = 0; i < m.queued; i++) { lane += (m.qbits >> i & 1) ? 1 : -1; if (lane < 0 || lane >= n) { m.queued = i; m.qbits &= (1 << i) - 1; break; } }
    if (q.kind == 2) { m.height += q.drop; if (m.mode != AIRBORNE) ev |= leave_ground(a); } return ev; }
  int rail_entry(const Motion& m, double h0) const { if (m.vs > 0.0 || h0 < 0.0) return -1; for (int i : c.routes[m.route].rails) { const Rail& q = c.rails[i];
      if (std::fabs(m.s - q.entry) > q.s_tol || m.lane_to != q.lane || std::fabs(m.lateral - q.lateral) > q.lat_tol || m.v < q.min_speed) continue; double rh = rail_h(i, m.s); if (h0 >= rh - q.h_tol && m.height <= rh + q.h_tol) return i; } return -1; }
  int snap(Racer& a, int i) { Motion& m = a.m; const Rail& q = c.rails[i]; m.mode = GRINDING; m.height = rail_h(i, m.s); m.vs = 0; m.lateral = q.lateral; m.lane_from = m.lane_to = q.lane; m.lc_done = 0; m.queued = m.qbits = 0; m.jbuf = m.sbuf = m.coyote = 0; m.v = std::min(m.v, std::min(a.p.cap, q.cap)); a.g.rail = q.id; a.g.transfer = 0; a.rep.rail = q.id; a.e.air_jumps = a.cards[C_DOUBLE_JUMP] ? 1 : 0; return GRIND_STARTED; }

  // ---- FLOW
  int tier_mult(int prior) const { int step = (int)t.combo_tier_step; int tier = prior / step + 1; tier = std::min(tier, 5); return std::clamp(tier, 1, (int)t.combo_multiplier_cap); }
  void clear_chain(Flow& f) { f.chain = 0; f.charge = 0; f.last_q = -1; f.last_id = -1; }
  void end_boost(Flow& f) { f.boost = 0; f.boost_left = 0; f.cooldown = cool_t; }
  void end_turbo(Flow& f) { f.turbo = 0; f.turbo_left = 0; f.lockout = lock_t; }
  bool before_move(Racer& a, int pressed, int held) { Flow& f = a.f; bool released = false; bool recovering = a.m.rec_left > 0;
    if (f.grace > 0) { if (--f.grace == 0) f.combo = 0; }
    bool cooling = f.cooldown > 0; if (cooling) f.cooldown--; bool locked = f.lockout > 0; if (locked) f.lockout--;
    if (f.chain > 0 && tick > f.last_q + gap_t) clear_chain(f);
    if (pressed & I_BOOST) { if (f.boost || cooling || recovering) {} else if (f.meter >= (int)t.overdrive_threshold_flow) start_boost(a, 2); else if (f.meter >= (int)t.boost_threshold_flow) start_boost(a, 1); }
    bool h = held & I_POWERSTEP, p = pressed & I_POWERSTEP; auto rel = [&]() { released = true; cash(a, locked); };
    if (f.held) { if (p || !h) rel(); if (!h) f.held = false; } else if (p && !h) rel(); else if (h) f.held = true; return released; }
  void start_boost(Racer& a, int kind) { Flow& f = a.f; int sp = std::min((int)(kind == 2 ? t.overdrive_spend_flow : t.boost_spend_flow), f.meter); f.meter -= sp; f.boost = kind; f.boost_left = kind == 2 ? over_t + (a.has(C_OVERDRIVE) ? sec(0.3) : 0) : boost_t; a.st.spent += sp; if (kind == 2) { a.st.overdrives++; if (t.x_overdrive_keeps_combo <= 0) { f.combo = 0; f.grace = 0; } } else a.st.boosts++; }
  void cash(Racer& a, bool locked) { Flow& f = a.f; int tier = f.charge; if (f.chain == 0) return; if (f.turbo > 0 || locked) { clear_chain(f); return; } clear_chain(f); a.st.cashouts++;
    if (t.powerstep_cashout_variant != 0) { f.lockout = lock_t; double v[3] = {t.powerstep_cash_1, t.powerstep_cash_2, t.powerstep_cash_3}; passive(a, (int)v[std::clamp(tier, 1, 3) - 1]); return; }
    f.turbo = tier; f.turbo_left = turbo_t[tier - 1]; a.st.turbos++; }
  double speed_mult(const Racer& a) const { const Flow& f = a.f; const Effects& e = a.e; if (!f.boost && !f.turbo && !f.skid && !e.speed_left && !e.slow_left) return 1.0; double s = 1.0;
    if (f.boost == 1) s = t.boost_multiplier; else if (f.boost == 2) s = t.overdrive_multiplier; if (f.turbo > 0 && turbo_m[f.turbo - 1] > s) s = turbo_m[f.turbo - 1]; if (e.speed_left > 0 && e.speed_mult > s) s = e.speed_mult;
    if (!(s > 1.0)) s = 1.0; if (f.skid > 0 && f.skid <= commit_t) s = s * t.powerstep_commitment_factor; if (e.slow_left > 0) s *= e.slow; return s; }
  void flow_crash(Racer& a) { Flow& f = a.f; if (a.e.insurance > 0) a.e.insurance--; else { f.combo = 0; f.grace = 0; } if (f.boost) end_boost(f); int kept = f.meter * (100 - (int)t.crash_deduction_percent) / 100; a.st.lost += f.meter - kept; f.meter = kept; if (f.chain > 0) clear_chain(f); if (f.turbo > 0) end_turbo(f); f.skid = 0; }
  int passive(Racer& a, int amount) { int paid = std::min(amount, (int)t.meter_max_flow - a.f.meter); a.f.meter += paid; a.st.granted += paid; return paid; }
  bool has_key(const Flow& f, int key) const { for (int k : f.keys) if (k == key) return true; return false; }
  Group* group_of(Flow& f, int id) { for (auto& g : f.groups) if (g.id == id) return &g; return nullptr; }
  // returns -1 for a duplicate, else what was paid
  int skill(Racer& a, int id, int action, int gid, int kind, int base_flow) { Flow& f = a.f; int key = id * 16 + action; if (has_key(f, key)) return -1;
    if (a.has(C_LAST_LAP) && a.stage == (int)c.gates.size() - 1) for (auto& o : r) if (o.slot != a.slot && !o.finished && std::fabs(o.progress - a.progress) < 12) { base_flow += 5; break; } // LAB proposal
    if (a.has(C_UNDERDOG) && leader_gap(a) > t.x_trail_flow_gap_m) base_flow += 3; // LAB
    if (t.x_trail_flow_bonus > 0 && leader_gap(a) > t.x_trail_flow_gap_m) base_flow = (int)std::llround(base_flow * (1 + t.x_trail_flow_bonus)); // LAB
    Group* g = group_of(f, gid); bool first = !g; if (first) { f.groups.push_back({gid, kind, tier_mult(f.combo), 0, 0}); g = &f.groups.back(); }
    if (g->kind == 1) g->base += base_flow; else g->base = std::max(g->base, base_flow); int due = std::max(0, g->base * g->mult - g->credited);
    if (g->kind == 1 && g->base > (int)t.launch_group_base_cap_flow) due = std::min(due, std::max(0, (int)t.launch_group_base_cap_flow * g->mult - g->credited));
    int capf = (int)t.group_cap_flow + (a.has(C_FLOW_MASTER) ? 5 : 0); due = std::min(due, std::max(0, capf - g->credited)); g->credited += due; int paid = std::min(due, (int)t.meter_max_flow - f.meter); f.meter += paid; f.keys.push_back(key); a.st.granted += paid;
    if (first) { f.combo++; f.grace = grace_t + (a.has(C_FLOW_MASTER) ? sec(1.5) : 0); a.st.max_combo = std::max(a.st.max_combo, f.combo); } return paid; }
  void flow_after(Racer& a) { Flow& f = a.f; if (f.skid > 0) f.skid--; if (f.turbo > 0 && --f.turbo_left <= 0) end_turbo(f); if (!f.boost) return; if (--f.boost_left <= 0) end_boost(f); }

  // ---- perfect actions and Powerstep
  std::vector<double> prof; int pcount = 0, ptick = 0, pskip = -1, pmoves = 0; bool phas = false; double plat = 0, pfrom = 0, pto = 0; int plc = 10;
  double lat_at(int b, int delay) const { if (b == 0 && phas) return plat; int mv = pmoves + std::max(0, b - delay); if (mv >= plc) return pto; return pfrom + (pto - pfrom) * (double(mv) / double(plc)); }
  int first_contact(const Racer& a, const Opp& o, int first, int delay, int lf, int lt) const { double hl = 0.5 * a.p.len, hw = 0.5 * a.p.w, now = lat_at(first, delay);
    for (int k = first; k < pcount; k++) { double nx = lat_at(k + 1, delay), body = (k >= lf && k < lt) ? a.p.low : a.p.stand; for (int i : o.proxies) { const Proxy& p = c.proxies[i]; if (p.id == pskip) continue; if (p.way_ticks == 0 && (prof[k + 1] + hl <= p.box[0] || prof[k] - hl >= p.box[1])) continue; if (sweep(p, ptick + k, prof[k], now, 0.0, prof[k+1], nx, 0.0, hl, hw, body) != -1.0) return k; } now = nx; } return -1; }
  std::pair<int,int> judge(const Racer& a, const Opp& o, int rt, double s, double v, int low_until, int skip) { ptick = rt; pskip = skip; plc = a.p.lane_change; double step = std::clamp(v, 0.0, a.p.cap) * a.p.dt, hl = 0.5 * a.p.len; int horizon = std::max(win_ticks, challenge) + a.p.lane_change + a.p.slide + 1;
    prof.resize(1); prof[0] = s; pcount = 0; while (pcount < horizon && prof[pcount] - hl < o.clearance) { prof.push_back(prof[pcount] + step); pcount++; } bool dodge = o.action == 0;
    int top = dodge ? first_contact(a, o, 0, 1 << 30, 0, low_until) : first_contact(a, o, 0, 0, 0, 0); if (top < 0) return {1, -1}; int win = a.has(C_PRECISION) ? (int)std::llround(win_ticks * (1 + 0.1 * t.x_card_strength)) : win_ticks;
    for (int st = top; st >= 0; st--) { int ct = dodge ? first_contact(a, o, st, st, 0, low_until) : first_contact(a, o, st, 0, st, st + a.p.slide); if (ct < 0) return {st < win ? 0 : 1, st}; } return {2, -1}; }
  int match(const Racer& a, int action, double s, int lane, int other, int route, bool& dup) const { dup = false; double rear = s - 0.5 * a.p.len; int d = -1; for (size_t i = 0; i < c.opps.size(); i++) { const Opp& o = c.opps[i]; if (o.clearance <= rear || o.approach > s || o.action != action || o.route != route) continue;
      if (action == 0) { if (!(o.lanes >> lane & 1) || !(o.targets >> other & 1)) continue; } else if (!(o.lanes >> lane & 1) && !(o.lanes >> other & 1)) continue; bool seen = false; for (int q : a.att_seen) if (q == (int)i) seen = true; if (!seen) return (int)i; if (d < 0) d = (int)i; } dup = d >= 0; return d; }
  void validate(Racer& a, int rt, int bits, double s0, double l0, bool prot0, bool released) { Motion& m = a.m; Flow& f = a.f; int harm = bits & (HARM | SHIELDED);
    if (released) for (auto& x : a.att) x.skid = false; bool lc = bits & LANE_STARTED, skid = lc && f.held; int n5 = lanes_on(m.route);
    if (!harm) { if ((bits & SLIDE_STARTED) && !prot0 && !c.opps.empty()) { bool dup; int i = match(a, 1, s0, nearest(l0, n5), m.lane_to, m.route, dup); if (i >= 0 && !dup) { phas = true; plat = l0; pfrom = c.center(m.route, m.lane_from); pto = c.center(m.route, m.lane_to); pmoves = m.changing() ? m.lc_done - 1 : 0; auto j = judge(a, c.opps[i], rt, s0, m.v, 0, m.spent); a.att.push_back({i, tick, j.second >= 0 ? tick + j.second : -1, j.first, false}); a.att_seen.push_back(i); } }
      if (lc) start_dodge(a, rt, bits, s0, l0, prot0, skid); }
    resolve(a, bits); }
  void start_dodge(Racer& a, int rt, int bits, double s0, double l0, bool prot0, bool skid) { Motion& m = a.m; if (m.mode != GROUNDED && m.mode != SLIDING) return; bool q = (bits & LANE_DONE) && m.changing(); int st = tick, srt = rt; double s = s0; int fl = nearest(l0, lanes_on(m.route)), to = m.changing() ? m.lane_to : m.lane_from, lu = m.low ? m.slide_left + 1 : 0; bool pr = prot0;
    if (q) { pr = m.rec_left > 0 || m.prot_left > 0; st++; srt++; s = m.s; fl = m.lane_from; lu = m.low ? m.slide_left : 0; } if (skid) { a.f.skid = std::max(0, st - tick + a.p.lane_change) + commit_t; a.st.skids++; } if (pr || c.opps.empty()) return;
    bool dup; int i = match(a, 0, s, fl, to, m.route, dup); if (i < 0 || dup) return; phas = false; pfrom = c.center(m.route, fl); pto = c.center(m.route, to); pmoves = 0; auto j = judge(a, c.opps[i], srt, s, m.v, lu, m.spent); a.att.push_back({i, st, j.second >= 0 ? st + j.second : -1, j.first, skid}); a.att_seen.push_back(i); }
  void resolve(Racer& a, int bits) { Motion& m = a.m; double rear = m.s - 0.5 * a.p.len; for (size_t i = 0; i < a.att.size();) { Attempt x = a.att[i]; const Opp& o = c.opps[x.opp]; bool done = false, cleared = false;
      if (bits & (HARM | SHIELDED)) done = true; else if (rear >= o.clearance || m.route != o.route) { if (!x.skid || tick >= x.start + a.p.lane_change - 1) { done = cleared = true; if (x.verdict == 0) { int b = (int)(o.action == 0 ? t.perfect_dodge_flow : t.perfect_slide_flow); if (o.action == 0 && a.has(C_NEAR_MISS)) b += 3; if (a.has(C_PERFECT_RUNNER)) b += (int)t.x_perfect_bonus; if (skill(a, o.id, o.action + 1, o.group, 0, b) >= 0) { if (o.action == 0) a.st.pdodge++; else a.st.pslide++; on_perfect(a, o.action); } } } }
      else if (o.action == 1) { if (!m.low) done = true; } else if (o.lanes >> m.lane_to & 1) done = true;
      if (done && x.skid && cleared && x.last_safe >= 0 && x.last_safe - x.start < challenge) { int ps = skill(a, o.id, 4, o.group, 0, (int)t.powerstep_flow); if (ps >= 0) { Flow& f = a.f; f.chain++; f.charge = std::min(f.charge + 1, (int)t.powerstep_max_transitions); f.last_q = tick; f.last_id = o.id; a.st.powersteps++; } }
      if (done) a.att.erase(a.att.begin() + i); else i++; } }
  // ---- launches
  bool air_press(Racer& a) { LaunchSt& l = a.l; const Launch& o = c.launches[l.idx]; int tf = l.off + o.offset_ticks, tl = tf + trick_t - 1; bool in_t = tick >= tf && tick <= tl, in_l = l.contact >= 0 && tick > l.contact - land_t && tick <= l.contact; if (in_l && l.landing < 0) { l.landing = tick; return true; } if (in_t && l.trick < 0) { l.trick = tick; return true; } if (!in_l && !in_t) l.missed = tick; return false; }
  int predict(const Racer& a, double h, double v) const { for (int k = 1; k <= contact_limit; k++) { double st = h, soft = (v < 0 && a.cards[C_FEATHERWEIGHT]) ? 0.85 : 1; h += v * a.p.dt - a.p.hstep * soft; v -= a.p.gstep * soft; if (v <= 0.0 && st >= 0.0 && h <= TOL) return tick + k; } return -1; }
  void after_launch(Racer& a, int bits, double s0, double l0) { LaunchSt& l = a.l; Motion& m = a.m; bool harm = bits & HARM; if (l.idx >= 0) { if (harm) l = LaunchSt(); else if (bits & (LANDED | GRIND_STARTED)) { const Launch& o = c.launches[l.idx]; bool tricked = false; if (l.trick >= 0 && skill(a, o.id, 5, o.group, 1, (int)t.trick_flow) >= 0) { a.st.tricks++; tricked = true; }
        int lane = nearest(m.lateral, lanes_on(m.route)); bool pr = l.landing >= 0 && l.landing <= tick && tick - l.landing < land_t; bool el = !(bits & GRIND_STARTED) && m.route == o.route && m.s >= o.land0 && m.s <= o.land1 && (o.landing_lanes >> lane & 1);
        if (!el) {} else if (pr) { if (skill(a, o.landing_id, 6, o.group, 1, (int)t.perfect_landing_flow) >= 0) a.st.landings++; if (tricked && a.has(C_TRICKSTER)) speed_up(a, 1 + t.x_trick_burst, 0.8); on_strong_landing(a); } else { m.v *= t.landing_penalty_speed_factor; a.st.penalties++; } l = LaunchSt(); } }
    if ((bits & LAUNCHED) && !harm) { const Launch* q = ramp_under(m.route, s0, nearest(l0, lanes_on(m.route))); if (q) { l = LaunchSt(); l.idx = (int)(q - c.launches.data()); l.off = tick; l.contact = predict(a, m.height, m.vs); } } }
  // ---- rails and transitions
  void pay_rail(Racer& a, int id) { int gid = 0; for (auto& q : c.rails) if (q.id == id) gid = q.group; if (skill(a, id, 7, gid, 0, (int)t.rail_grind_flow + (a.has(C_RAIL_KING) ? 4 : 0)) >= 0) a.st.grinds++; }
  void pay_transition(Racer& a, int id, bool rail) { int gid = 0; if (rail) { for (auto& q : c.transfers) if (q.id == id) gid = q.group; } else for (auto& q : c.connectors) if (q.tid == id && q.technical) gid = q.tgroup; if (skill(a, id, 8, gid, 0, (int)t.route_transition_flow + (rail && a.has(C_RAIL_KING) ? 4 : 0)) >= 0) a.st.transitions++; }
  void after_grind(Racer& a, int bits) { GrindSt& g = a.g; Motion& m = a.m; if (bits & (JUMP_STARTED | GRIND_HOPPED)) g.jump_tick = tick; bool harm = bits & HARM;
    if (g.exit_rail || g.transition) { if (harm) { g.exit_rail = 0; g.transition = 0; } else if (bits & (LANDED | GRIND_STARTED)) { if (g.exit_rail) { pay_rail(a, g.exit_rail); g.exit_rail = 0; } if (g.transition) { pay_transition(a, g.transition, false); g.transition = 0; } } }
    if (bits & GRIND_STARTED) g.entry_tick = tick; if (bits & GRIND_TRANSFERRED) { pay_rail(a, a.rep.rail); pay_transition(a, a.rep.transfer, true); g.entry_tick = tick; }
    if (bits & GRIND_HOPPED) { if (!harm) g.exit_rail = a.rep.rail; } if (bits & GRIND_ENDED) { if (m.mode == GROUNDED) pay_rail(a, a.rep.rail); else g.exit_rail = a.rep.rail; }
    if (bits & ROUTE_CHANGED) { int k = a.rep.connector; const Connector& q = c.connectors[k]; if (q.kind == 0) a.st.branches++; if (q.window_ticks > 0 && !harm && a.rep.airborne && g.jump_tick >= 0 && tick - g.jump_tick < q.window_ticks) { if (bits & LANDED) pay_transition(a, q.tid, false); else g.transition = q.tid; } } }
  // ---- slipstream
  bool wall(const Motion& m, const Motion& o, int tk) const { double gap = o.s - m.s, across = o.lateral - m.lateral; const Route& rt = c.routes[m.route]; int place = (int)(std::lower_bound(rt.reach0.begin(), rt.reach0.end(), o.s) - rt.reach0.begin()) - 1;
    while (place >= 0 && rt.reach1far[place] > m.s) { const Proxy& p = c.proxies[rt.order[place--]]; if (p.gap) continue; double en = (bound(p, 0, tk) - m.s) / gap, lv = (bound(p, 1, tk) - m.s) / gap, lo = bound(p, 2, tk) - m.lateral, hi = bound(p, 3, tk) - m.lateral;
      if (across > 0) { en = std::max(en, lo / across); lv = std::min(lv, hi / across); } else if (across < 0) { en = std::max(en, hi / across); lv = std::min(lv, lo / across); } else if (lo >= 0 || hi <= 0) continue; if (en < lv && en < 1.0 && lv > 0.0) return true; } return false; }
  void drafts(int end_tick) { for (auto& a : r) { DraftSt& d = a.d; if (a.finished) { d = DraftSt(); continue; } int v = 0; double maxgap = t.draft_max_gap_m; for (auto& o : r) { if (o.finished || &o == &a) continue; double gap = o.m.s - a.m.s; if (gap < t.draft_min_gap_m || gap > maxgap || std::fabs(o.m.lateral - a.m.lateral) > t.draft_lateral_tolerance_m) continue; int s = o.m.route != a.m.route ? 2 : std::fabs(o.m.height - a.m.height) > t.draft_level_tolerance_m ? 3 : wall(a.m, o.m, end_tick) ? 4 : 1; if (s == 1) { v = 1; break; } v = std::max(v, s); }
      int cap = (int)t.draft_encounter_cap_flow + (a.has(C_SLIPSTREAM) ? 4 : 0), rate = (int)t.draft_flow_per_second + (a.has(C_SLIPSTREAM) ? 1 : 0);
      if (v == 1) { d.verdict = 1; d.outside = 0; d.ticks++; if (d.ticks <= draft_delay || d.enc >= cap) continue; d.accrual += rate; while (d.accrual >= tps && d.enc < cap) { d.accrual -= tps; d.enc++; d.points++; int p = passive(a, 1); a.st.draft_flow += p; } if (d.enc >= cap) d.accrual = 0; if (a.has(C_DRAFT_KICK) && d.enc == cap && d.accrual == 0 && d.ticks > 0) { speed_up(a, 1.12, 1.0); d.ticks = -1000000; } continue; }
      if (d.verdict == 1) { d.ticks = 0; d.accrual = 0; } d.verdict = v; if (d.enc > 0 && ++d.outside >= draft_renew) { d.enc = 0; d.outside = 0; } } }
  // ---- progress
  static bool ahead(const Racer& a, const Racer& b) { if (a.finished != b.finished) return a.finished; if (a.finished) { if (a.finish_tick != b.finish_tick) return a.finish_tick < b.finish_tick; if (a.finish_frac != b.finish_frac) return a.finish_frac < b.finish_frac; return a.slot < b.slot; }
    if (a.stage != b.stage) return a.stage > b.stage; if (a.stage_prog != b.stage_prog) return a.stage_prog > b.stage_prog; if (a.stage_entry != b.stage_entry) return a.stage_entry < b.stage_entry; return a.slot < b.slot; }
  void rank() { std::vector<int>& o = rank_tmp; o.clear(); for (size_t i = 0; i < r.size(); i++) { size_t p = o.size(); while (p > 0 && ahead(r[i], r[o[p-1]])) p--; o.insert(o.begin() + p, (int)i); }
    if (!ranking.empty() && o != ranking) { rank_changes++; if (o[0] != ranking[0]) lead_changes++; for (size_t i = 0; i < o.size(); i++) { int was = 0; while (ranking[was] != o[i]) was++; if (was > (int)i) r[o[i]].st.passes += was - (int)i; else if (was < (int)i) r[o[i]].st.passed += (int)i - was; } } ranking = o; }
  std::vector<int> rank_tmp;
  int place_of(int slot) const { for (size_t i = 0; i < ranking.size(); i++) if (ranking[i] == slot) return (int)i; return -1; }
  void advance(Racer& a, double s0) { const Motion& m = a.m; const std::vector<double>& g = c.routes[m.route].gates; int n = (int)c.gates.size(); a.progress = c.mapped(m.route, m.s);
    while (!a.finished) { double gt = g[a.stage]; if (!(s0 < gt && m.s >= gt)) break; if (a.stage == n - 1) { a.finished = true; a.finish_tick = tick; a.finish_frac = (gt - s0) / (m.s - s0); a.stage_prog = 1; return; } a.stage++; a.stage_entry = tick; }
    double from = a.stage <= 0 ? 0.0 : c.gates[a.stage - 1]; a.stage_prog = std::clamp((a.progress - from) / (c.gates[a.stage] - from), 0.0, 1.0); }

  // ---- LAB: tokens, cards in play, attacks, catch-up
  void speed_up(Racer& a, double mult, double seconds) { double m = 1 + (mult - 1) * t.x_card_strength; if (a.e.speed_left <= 0 || m >= a.e.speed_mult) { a.e.speed_mult = m; a.e.speed_left = std::max(a.e.speed_left, sec(seconds)); } }
  bool disrupt(Racer& a, int from, double seconds, double slow) { if (a.finished || a.e.immune > 0 || a.e.phase > 0 || a.m.rec_left > 0) return false; if (a.e.shield > 0) { a.e.shield--; a.st.shielded++; return false; }
    double sc = t.x_disrupt_seconds_scale * t.x_card_strength; if (sc <= 0) return false; if (t.x_last_place_guard > 0 && place_of(a.slot) == (int)r.size() - 1) return false; int k = sec(seconds * sc); a.e.slow_left = k; a.e.slow = slow; a.e.immune = k + sec(t.x_disrupt_immunity_seconds); a.st.disrupted++; a.st.disrupted_ticks += k; if (t.x_disrupt_crash_flow > 0) { a.f.combo = 0; a.f.grace = 0; } if (from >= 0) { r[from].st.attacks_hit++; r[from].st.attacks += 0; } return true; }
  void on_perfect(Racer& a, int action) { if (action == 1 && a.has(C_ROCKET_SLIDE) && a.e.rocket_cd <= 0) { speed_up(a, 1.10, 0.65); a.e.rocket_cd = sec(t.x_rocket_cooldown); }
    if (action == 0 && a.has(C_TIME_THIEF) && a.e.thief_cd <= 0) { bool any = false; int left = (int)t.x_thief_targets; for (int i : ranking) { Racer& o = r[i]; if (left > 0 && o.slot != a.slot && near(a, o, 10)) { any = true; left--; disrupt(o, a.slot, 0.5, 0.7); } } if (any) { a.e.thief_cd = sec(t.x_thief_cooldown * t.x_attack_cooldown_scale); a.st.attacks++; } } }
  void on_strong_landing(Racer& a) { if (a.has(C_SHOCKWAVE) && a.e.shock_cd <= 0) { bool any = false; for (auto& o : r) if (o.slot != a.slot && near(a, o, 6)) { any = true; disrupt(o, a.slot, 0.4, 0.6); } if (any) { a.e.shock_cd = sec(10 * t.x_attack_cooldown_scale); a.st.attacks++; } } }
  bool near(const Racer& a, const Racer& b, double m) const { return a.m.route == b.m.route && !b.finished && std::fabs(a.m.s - b.m.s) <= m; }
  double active_cooldown(int card) const { double k = t.x_attack_cooldown_scale; switch (card) { case C_AIR_DASH: return 8; case C_GHOST_RUNNER: return 15; case C_BANANA_TRAIL: return 10 * k; case C_OIL_SLICK: return 10 * k; case C_STICKY_BOMB: return 12 * k; case C_EMP: return 15 * k; case C_GIANT_MODE: return 20; case C_TURBO_WINGS: return 15; } return 1e9; }
  bool use_active(Racer& a) { Effects& e = a.e; Motion& m = a.m; int k = a.active; if (k < 0 || e.active_cd > 0 || e.suppressed > 0 || m.rec_left > 0) return false; double st = t.x_card_strength;
    switch (k) { case C_AIR_DASH: if (m.mode != AIRBORNE) return false; speed_up(a, 1.35, 0.35); break; case C_GHOST_RUNNER: e.phase = sec(1.0 * st); break; case C_GIANT_MODE: e.giant = sec(3.0 * st); break; case C_TURBO_WINGS: if (m.mode != AIRBORNE) return false; e.wings = sec(1.2); speed_up(a, 1.15, 1.2); break;
      case C_BANANA_TRAIL: traps.push_back({m.route, m.lane_to, a.slot, m.s - 1.5, m.s - 0.7, tick + sec(8), 0, 1u << a.slot, tick}); a.st.attacks++; break;
      case C_OIL_SLICK: traps.push_back({m.route, m.lane_to, a.slot, m.s - 6.5, m.s - 0.7, tick + sec(6), 1, 1u << a.slot, tick}); a.st.attacks++; break;
      case C_STICKY_BOMB: { int best = -1; double bg = 30; for (auto& o : r) if (o.slot != a.slot && !o.finished && o.m.route == m.route) { double g = o.m.s - m.s; if (g > 1 && g < bg) { bg = g; best = o.slot; } } if (best < 0) return false; Shot sh; sh.from = a.slot; sh.target = best; sh.warn = tick; sh.arrive = tick + sec(1.0); sh.lane = r[best].m.lane_to; shots.push_back(sh); a.st.attacks++; break; }
      case C_EMP: { bool any = false; for (auto& o : r) if (o.slot != a.slot && near(a, o, 15)) { o.e.suppressed = sec(4); any = true; } if (!any) return false; a.st.attacks++; break; } default: return false; }
    e.active_cd = sec(active_cooldown(k)); a.st.actives++; return true; }
  void lab_before(Racer& a) { Effects& e = a.e; auto dn = [](int& x) { if (x > 0) x--; }; dn(e.speed_left); dn(e.slow_left); dn(e.immune); dn(e.phase); dn(e.giant); dn(e.blink_cd); dn(e.rocket_cd); dn(e.adrenaline_cd); dn(e.shock_cd); dn(e.thief_cd); dn(e.ram_cd); dn(e.active_cd); dn(e.suppressed); dn(e.pack_cd); if (a.cards[C_PACK_HUNTER] && a.st.passes > e.pack_seen) { e.pack_seen = a.st.passes; if (e.pack_cd <= 0 && tick > start_tick + sec(4)) { passive(a, 5); e.pack_cd = sec(3); } } dn(e.wings); }
  void lab_after(Racer& a, double s0) { Motion& m = a.m; if (!c.tokens.empty()) { size_t n = c.tokens.size(); if (a.token_route != m.route) { a.token_route = m.route; a.token_at = 0; while (a.token_at < n && (c.tokens[a.token_at].route < m.route || (c.tokens[a.token_at].route == m.route && c.tokens[a.token_at].s < s0 - 1e-9))) a.token_at++; }
      while (a.token_at < n && c.tokens[a.token_at].route == m.route && c.tokens[a.token_at].s <= m.s) { const Token& k = c.tokens[a.token_at++]; if (m.height < 1.6 && m.mode != RECOVERING && std::fabs(m.lateral - c.center(m.route, k.lane)) < t.x_token_radius_m + 0.5 * a.p.w) { int v = (int)t.token_flow + a.cards[C_COIN_FUEL]; if (t.x_comeback_tokens > 0 && place_of(a.slot) >= (int)r.size() / 2 && leader_gap(a) > t.x_trail_flow_gap_m) v = (int)std::llround(v * (1 + t.x_comeback_tokens)); int p = passive(a, v); a.st.token_flow += p; a.st.tokens++; } } }
    for (auto& q : traps) { if (q.until <= tick || (q.done >> a.slot & 1) || q.route != m.route || m.height > 0.5 || m.s < q.s0 || s0 > q.s1 || nearest(m.lateral, lanes_on(m.route)) != q.lane || m.mode == RECOVERING) continue; q.done |= 1u << a.slot; if (q.kind == 0) { if (disrupt(a, q.owner, 0.5, 0.55)) q.until = tick; } else disrupt(a, q.owner, 0.6, 0.7); }
    if (a.has(C_RAM) && a.f.boost && a.e.ram_cd <= 0) for (auto& o : r) if (o.slot != a.slot && o.m.route == m.route && !o.finished && std::fabs(o.m.s - m.s) < 1.2 && std::fabs(o.m.lateral - m.lateral) < 0.9 && std::fabs(o.m.height - m.height) < 1.2) { a.e.ram_cd = sec(8 * t.x_attack_cooldown_scale); a.st.attacks++; disrupt(o, a.slot, 0.4, 0.55); break; } }
  void lab_shots() { for (auto& q : shots) if (q.live && tick >= q.arrive) { q.live = false; Racer& o = r[q.target]; if (o.finished) continue; q.dodged = o.last_lc >= q.arrive - sec(0.35); if (q.dodged) { if (o.has(C_COUNTERATTACK)) passive(o, 8); continue; } if (o.e.reflect > 0) { o.e.reflect--; disrupt(r[q.from], q.target, 0.6, 0.55); continue; } disrupt(o, q.from, 0.6, 0.55); } }
  double assist(const Racer& a) const { if (t.x_rubber_max_bonus <= 0 && t.x_rubber_leader_drag <= 0) return 1; double g = leader_gap(a); double f = std::clamp((g - t.x_rubber_start_m) / std::max(1.0, t.x_rubber_full_m - t.x_rubber_start_m), 0.0, 1.0); double m = 1 + t.x_rubber_max_bonus * f; if (t.x_rubber_leader_drag > 0 && ranking[0] == a.slot) { double sec_gap = 0; if (r.size() > 1 && !r[ranking[1]].finished) sec_gap = a.progress - r[ranking[1]].progress; m *= 1 - t.x_rubber_leader_drag * std::clamp((sec_gap - t.x_rubber_start_m) / std::max(1.0, t.x_rubber_full_m - t.x_rubber_start_m), 0.0, 1.0); } return m; }

  template <class GetInput> void step(GetInput&& get) {
    if (ended) return; if (tick < start_tick) { tick++; return; } int rt = tick - start_tick, left = 0; bool lab = true;
    for (auto& a : r) { Input in; bool racing = !a.finished; double mult = 0; bool rel = false; Motion& m = a.m; if (!racing) { a.last_bits = integrate(a, 0, 0.0, rt); continue; }
      in = get(a, *this); if (lab) { lab_before(a); if (in.pressed & I_CARD) use_active(a); } rel = before_move(a, in.pressed, in.held); double sm = speed_mult(a); mult = a.scale * sm; double as = assist(a); if (as != 1) mult *= as; if (sm > 1.0) a.st.mult_ticks++;
      int pr = in.pressed; if (a.l.idx >= 0 && (pr & I_CONTEXT) && m.mode != GRINDING && air_press(a)) pr &= ~I_CONTEXT;
      double s0 = m.s, l0 = m.lateral; bool prot0 = m.rec_left > 0 || m.prot_left > 0; int bits = integrate(a, pr, mult, rt); double ls0 = s0; if (bits & ROUTE_CHANGED) { s0 = a.rep.mapped0; l0 += c.connectors[a.rep.connector].shift; ls0 = s0; }
      if (bits & HARM) { if (bits & FELL) a.st.falls++; else if (bits & HIT_MAJOR) a.st.major++; else a.st.minor++; flow_crash(a); if (notes) notes->push_back({tick, a.slot, (bits & FELL) ? 2 : (bits & HIT_MAJOR) ? 1 : 0, a.m.s, a.m.lateral, a.m.route}); }
      if ((bits & (LANE_STARTED | SLIDE_STARTED)) || !a.att.empty()) validate(a, rt, bits, s0, l0, prot0, rel); if (a.l.idx >= 0 || (bits & LAUNCHED)) after_launch(a, bits, s0, l0); if (bits & 0x1FE383 || a.g.exit_rail || a.g.transition) after_grind(a, bits);
      flow_after(a); advance(a, s0); a.last_bits = bits; if (bits & LANE_STARTED) a.last_lc = tick; a.st.vmax = std::max(a.st.vmax, m.v); if (m.rec_left > 0) a.st.recover_ticks++; lab_after(a, ls0);
      if (a.finished) { a.f.combo = 0; a.f.boost = 0; a.f.turbo = 0; a.f.skid = 0; a.att.clear(); a.l = LaunchSt(); a.g.exit_rail = a.g.transition = 0; } else left++; }
    if (r.size() > 1) { drafts(rt + 1); if (!shots.empty()) lab_shots(); } rank(); r[ranking[0]].st.lead_ticks++;
    if (t.x_finish_grace_seconds > 0 && grace_end == 1 << 30 && r[ranking[0]].finished) grace_end = tick + sec(t.x_finish_grace_seconds);
    if (left == 0 || rt + 1 >= limit || tick >= grace_end) ended = true; tick++; }
  double time_of(const Racer& a) const { return (double(a.finish_tick - start_tick) + a.finish_frac) * base.dt; }
};
} // namespace fw
