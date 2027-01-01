// The simulated players. A mind sees only what a player sees (the track within its reading
// distance, rivals, the HUD), decides with its own idea of its skill, and acts through the same
// eight input bits with human-like timing error. No speed, rule or information advantage.
#pragma once
#include "sim.hpp"
namespace fw {
struct Rng { uint64_t s; explicit Rng(uint64_t x = 1) : s(x) {} uint64_t next() { uint64_t z = (s += 0x9E3779B97F4A7C15ull); z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull; z = (z ^ (z >> 27)) * 0x94D049BB133111EBull; return z ^ (z >> 31); }
  double u() { return double(next() >> 11) * 0x1.0p-53; } int below(int n) { return (int)(u() * n); }
  double n() { double a = u(), b = u(); return std::sqrt(-2 * std::log(1 - a)) * std::cos(6.283185307179586 * b); } };
inline uint64_t mix(uint64_t a, uint64_t b) { Rng r(a * 0x9E3779B97F4A7C15ull ^ (b + 0x632BE59BD9B4E019ull)); r.next(); return r.next(); }
inline double phi(double x) { return 0.5 * std::erfc(-x * 0.7071067811865476); }
#define MINDS(M) \
 M(sigma,0.05) M(bias,0) M(react,0.3) M(lapse,0.03) M(confuse,0.01) M(view,30) M(depth,2) M(noise,0.03) \
 M(skill_seek,1) M(risk_weight,1) M(optimism,1) M(route_seek,0) M(route_noise,0.3) M(boost_delay,0.5) M(save_od,0) \
 M(powerstep,0.3) M(trick,0.7) M(rail,0.7) M(attack,0.5) M(defend,0.7) M(draft_like,0.02) M(pressure,0.1) \
 M(slide_aim,0.13) M(dodge_aim,0.21) M(card_style,0) M(card_noise,0.3) M(sandbag,0) M(variety,0.12) M(form,0.08) \
 M(speed_scale,1) M(jitter_style,0) M(token_like,1) M(short_seek,0)
struct Mind {
#define DECLM(n,d) double n = d;
  MINDS(DECLM)
#undef DECLM
};
constexpr int MIND_N = 0
#define CNT(n,d) +1
  MINDS(CNT)
#undef CNT
  ;
static_assert(sizeof(Mind) == MIND_N * sizeof(double), "a mind is a plain row of doubles");
// What the connection does to a player's presses. mode 0: offline or host. 1: no prediction (input
// takes effect when it arrives, and the picture is late too). 2: prediction with an input buffer:
// only what misses the buffer is late. 3: as 2, and the host honours the press time within a limit.
struct Net { double one_way = 0, jitter = 0, loss = 0, buffer = 0, honour = 0; int mode = 0; double drop_at = -1, afk_at = -1, afk_until = -1; int takeover = 0; };
enum Act { A_NONE, A_JUMP, A_SLIDE, A_SLIDE_P, A_DODGE, A_RAIL, A_TECH };

class Pilot {
 public:
  Mind m; Rng rng{1}; double sig = 0.05; Net net; bool lose = false; int companion = 0;
  // the plan for the next stop
  int route = -1, idx = 0, planned = -1, goal = 2, act = A_NONE, dodge_to = 0; double lead = 0; bool fired = false; int next_think = 0; double noise_z = 0; bool lapse = false, confuse = false; int noise_for = -1, noise_route = -1;
  double lapse_z = 0; int last_press = -100, boost_at = -1, trick_at = -2, land_at = -2, lt = -1, hold = 0, hold_want = 1, card_at = -1, shot_at = -1, transfer_rail = -1; double transfer_aim = 0; int knows_trick = 0; bool use_hold = false;
  double branch_gain[16]; uint32_t branch_known = 0; std::vector<std::pair<int, Input>> wire; int trap_seen = 0; int plans = 0;
  void start(const Mind& mind, uint64_t seed, double match_skill, const Net& n) { m = mind; net = n; rng = Rng(seed); sig = m.sigma * match_skill * std::exp(m.form * rng.n()); rng_save = rng.u() < m.save_od; route = -1; planned = -1; idx = 0; branch_known = 0; wire.clear(); next_think = 0; }
  static double depth_time(double d, double v) { return d / std::max(v, 4.0); }
  struct Ctx { const Race& q; const Racer& a; double v, vf, hit, hmaj, hfall, sg; int mult; };
  Ctx ctx(const Race& q, const Racer& a) const { double v = std::max(a.m.v, 9.0); double vf = 0.0075 * m.skill_seek * std::clamp((105.0 - a.f.meter) / 40.0, 0.1, 1.0); int mu = q.tier_mult(a.f.combo); double lost = 0.5 * a.f.meter * 0.0075 + 0.04 * (mu - 1) + (a.f.boost ? a.f.boost_left * q.base.dt * 0.2 : 0); bool sh = a.e.shield > 0 || a.e.phase > 0; double k = m.risk_weight * (sh ? 0.2 : 1);
    return {q, a, v, vf, k * (0.12 + lost), k * (1.45 + lost), m.risk_weight * (1.9 + lost), std::max(0.004, sig * m.optimism), mu}; }
  double win(double lo, double hi, double aim, double s) const { return phi((hi - aim) / s) - phi((lo - aim) / s); }
  // expected cost in seconds of being in lane j at this stop; fills what to do there
  double cost(const Ctx& x, const Stop& st, int j, int n, int* do_act, int* to) const {
    *do_act = A_NONE; *to = j; const Racer& a = x.a; double base = a.p.lane_change * a.p.dt;
    if (st.type == ST_ROW) { int k = st.kind[j]; if (a.e.giant > 0 && k != K_FREE && k != K_MAJOR && k != K_TRAIN && k != K_GAP && depth_time(st.back - a.m.s, x.v) < a.e.giant * a.p.dt) { double c = row_cost(x, st, j, n, k, do_act, to, base); if (c < 0) return c; *do_act = A_NONE; *to = j; return 0; } // giant: smash it, or still dodge it for FLOW
      return row_cost(x, st, j, n, k, do_act, to, base); }
    return other_cost(x, st, j, do_act); }
  double row_cost(const Ctx& x, const Stop& st, int j, int n, int k, int* do_act, int* to, double base) const { const Racer& a = x.a; double air = 2 * a.p.jump_v / a.p.g;
      switch (k) { case K_FREE: return 0;
        case K_LOW: { *do_act = A_JUMP; double need = depth_time(st.back - st.front + 0.6, x.v); double half = std::max(0.02, (air * 0.775 - need) * 0.5); double p = 2 * phi(-half / x.sg) + m.lapse; if (a.e.air_jumps > 0) p *= 0.5; return p * x.hit + 0.003; }
        case K_OVER: { double ps = m.lapse * x.hit + 0.002; *do_act = A_SLIDE; if (m.skill_seek <= 0 || !st.pay[j]) return ps; double ok = win(0, 0.2, m.slide_aim, x.sg), late = phi(-m.slide_aim / x.sg); double pp = (late + m.lapse) * x.hit - ok * (1 - m.lapse) * (15 * x.mult * x.vf + 0.01 * m.skill_seek); if (pp < ps) { *do_act = A_SLIDE_P; return pp; } return ps; }
        case K_BLOCK: case K_MAJOR: { if (m.skill_seek <= 0) return 3; double best = 3, pays = st.pay[j]; double h = k == K_MAJOR ? x.hmaj : x.hit; for (int d : {-1, 1}) { int e = j + d; if (e < 0 || e >= n || st.kind[e] != K_FREE) continue; double lo = base * 0.6, ok = win(lo, lo + 0.2, m.dodge_aim, x.sg), late = phi((lo - m.dodge_aim) / x.sg); double c = (late + m.lapse) * h - pays * ok * (1 - m.lapse) * (15 * x.mult * x.vf + 0.01 * m.skill_seek); if (c < best) { best = c; *do_act = A_DODGE; *to = e; } } return best; }
        case K_TRAIN: return 4;
        case K_GAP: { *do_act = A_JUMP; double half = std::max(0.01, (air - depth_time(5.0, x.v)) * 0.5); return (2 * phi(-half / x.sg) + m.lapse) * x.hfall + 0.01; } } return 0; }
  double other_cost(const Ctx& x, const Stop& st, int j, int* do_act) const { const Racer& a = x.a; (void)a;
    if (st.type == ST_FORK) { const Connector& c = x.q.c.connectors[st.ref]; if (j < c.first || j >= c.first + c.count) return 0; if (c.technical && m.rail > 0.3) *do_act = A_TECH; return -branch_gain[st.ref & 15]; }
    if (st.type == ST_RAIL) { const Rail& r = x.q.c.rails[st.ref]; if (j != r.lane || x.v < r.min_speed) return 0; double p = 2 * phi(-0.07 / x.sg); *do_act = A_RAIL; return m.rail * (-(1 - p) * (10 * x.mult * x.vf + 0.02)) + (1 - m.rail) * 0.05; }
    if (st.type == ST_RAMP) { const Launch& l = x.q.c.launches[st.ref]; if (!(l.lanes >> j & 1)) return 0; double pt = m.trick * win(-0.15, 0.15, 0, x.sg), pl = m.trick * win(-0.075, 0.075, 0, x.sg); return -(pt * 10 + pl * 15) * x.mult * x.vf + (1 - pl) * 0.05; }
    return 0; }
  double row_best(const Ctx& x, const Stop& st, int n) const { double b = 9; int ac, to; for (int j = 0; j < n; j++) b = std::min(b, cost(x, st, j, n, &ac, &to)); return b > 8 ? 0 : b; }
  void judge_branch(const Ctx& x, int k) { const Course& c = x.q.c; const Connector& f = c.connectors[k]; int br = f.to_route; const Connector* out = nullptr; for (auto& q : c.connectors) if (q.from_route == br && q.kind != 0) out = &q; double g = 0;
    if (out) { double main_len = c.mapped(out->to_route, out->to_s) - c.mapped(f.from_route, f.from_s); g = (main_len - c.routes[br].length) / x.v; double cb = 0, cm = 0; for (auto& st : c.stops[br]) if (st.type != ST_FORK) cb += row_best(x, st, c.routes[br].lanes); for (auto& st : c.stops[f.from_route]) if (st.s > f.from_s && st.s < out->to_s && st.type != ST_FORK) cm += row_best(x, st, c.routes[f.from_route].lanes); g += cm - cb; if (f.technical) g += m.rail * 0.6 * 20 * x.mult * x.vf; }
    branch_gain[k & 15] = g + m.route_seek + (f.technical ? 0 : m.short_seek) + m.route_noise * rng.n(); branch_known |= 1u << k; }
  void plan(const Race& q, const Racer& a) {
    plans++; const Course& c = q.c; int n = c.routes[a.m.route].lanes; const auto& S = c.stops[a.m.route]; Ctx x = ctx(q, a); int depth = std::clamp((int)m.depth, 1, 4); const Stop* st[5]; int cnt = 0;
    Stop trap[1]; int kmax = (int)S.size(); const Trap* seen = nullptr;
    for (auto& t : q.traps) if (t.until > q.tick && t.route == a.m.route && !(t.done >> a.slot & 1) && t.s1 > a.m.s && t.s0 - a.m.s < m.view && q.tick > t.born + (int)((m.react + net.one_way) * q.tps) && (!seen || t.s0 < seen->s0)) { Rng h(mix((uint64_t)t.born * 64 + a.slot, 77)); if (h.u() < m.defend) seen = &t; }
    bool used = !seen; for (int i = idx; i < kmax && cnt < depth; i++) { if (S[i].front - a.m.s > m.view && cnt) break; if (!used && seen->s0 < S[i].front) { trap[0] = Stop{}; trap[0].type = 9; trap[0].front = seen->s0; trap[0].back = seen->s1; trap[0].ref = seen->lane; st[cnt++] = &trap[0]; used = true; if (cnt >= depth) break; } st[cnt++] = &S[i]; }
    if (!cnt) { planned = idx; act = A_NONE; fired = true; return; }
    for (int i = 0; i < cnt; i++) if (st[i]->type == ST_FORK && !(branch_known >> st[i]->ref & 1)) judge_branch(x, st[i]->ref);
    double lcs = a.p.lane_change * a.p.dt; int A[5][5], T[5][5]; double C[5][5];
    for (int k = cnt - 1; k >= 0; k--) for (int j = 0; j < n; j++) { double co; if (st[k]->type == 9) { co = st[k]->ref == j ? 0.3 : 0; A[k][j] = A_NONE; T[k][j] = j; } else co = cost(x, *st[k], j, n, &A[k][j], &T[k][j]); C[k][j] = co; int ex = T[k][j]; double best = 1e9; if (k == cnt - 1) best = 0; else { double av = (st[k+1]->front - st[k]->back - 0.6) / x.v; for (int e = 0; e < n; e++) { int d = std::abs(e - ex); double mv = d * 0.004; double need = d * lcs + (d ? 0.06 : 0); if (need > av) mv += 1.0 + need - av; best = std::min(best, mv + C[k+1][e] + F[k+1][e]); } } F[k][j] = best; }
    double coin[5] = {0}; if (m.token_like > 0 && a.token_route == a.m.route) for (size_t i = a.token_at; i < c.tokens.size() && c.tokens[i].route == a.m.route && c.tokens[i].s < std::min(st[0]->front, a.m.s + m.view); i++) { int l = c.tokens[i].lane; if (c.tokens[i].s > a.m.s + std::abs(l - a.m.lane_to) * lcs * x.v + 1) coin[l] += m.token_like * ((q.t.token_flow + a.cards[C_COIN_FUEL]) * std::max(x.vf, 0.003)); }
    double av0 = (st[0]->front - a.m.s - 0.35) / x.v; int from = a.m.lane_to; double bb = 1e9; int bj = from; for (int j = 0; j < n; j++) { int d = std::abs(j - from); double need = d * lcs + (d ? 0.05 : 0) + (a.m.changing() ? lcs * 0.6 : 0); double mv = d * 0.004; if (d && need > av0) mv += 1.0 + need - av0; double t = mv + C[0][j] + F[0][j] - coin[j]; if (m.draft_like > 0) for (auto& o : q.r) if (o.slot != a.slot && !o.finished && o.m.route == a.m.route && o.m.lane_to == j) { double g = o.m.s - a.m.s; if (g > 1 && g < 10) { t -= m.draft_like; break; } }
      if (m.jitter_style > 0) t += m.jitter_style * 0.2 * rng.u(); t += m.noise * rng.n() * 0.7; if (t < bb) { bb = t; bj = j; } }
    goal = bj; const Stop& f = *st[0]; if (f.type == 9) { act = A_NONE; planned = -1; next_think = q.tick + 6; fired = true; return; }
    if (lose) { goal = from; act = A_NONE; }
    act = A[0][bj]; dodge_to = T[0][bj]; if (lose) act = A_NONE; planned = idx; fired = act == A_NONE;
    if (noise_for != idx || noise_route != a.m.route) { noise_for = idx; noise_route = a.m.route; double pr = 1; if (m.pressure > 0 && a.stage == (int)c.gates.size() - 1 && q.r.size() > 1) { for (auto& o : q.r) if (o.slot != a.slot && std::fabs(o.progress - a.progress) < 8) { pr = 1 + m.pressure; break; } } noise_z = m.bias + sig * pr * rng.n(); lapse = rng.u() < m.lapse; lapse_z = 0.12 + 0.45 * rng.u(); confuse = rng.u() < m.confuse; use_hold = rng.u() < m.powerstep; }
    double aim = 0, v = std::max(a.m.v, 6.0), air = 2 * a.p.jump_v / a.p.g;
    switch (act) { case A_JUMP: if (f.kind[bj] == K_GAP) aim = (air - 5.0 / v) * 0.5; else aim = air * 0.5 - (f.back - f.front + 0.6) / (2 * v); break; case A_SLIDE: aim = 0.34; break; case A_SLIDE_P: aim = m.slide_aim; break; case A_DODGE: aim = m.dodge_aim; break; case A_RAIL: aim = air * 0.84; break; case A_TECH: aim = 0.16; break; default: break; }
    lead = aim + noise_z; if (lapse) lead -= lapse_z; }
  double F[6][5];
  double to_front(const Racer& a, const Stop& st) const { bool pt = st.type != ST_ROW || st.kind[a.m.lane_to] == K_GAP; return (st.front - a.m.s - (pt ? 0 : 0.5 * a.p.len)) / std::max(a.m.v, 4.0); }
  Input think(const Race& q, const Racer& a) {
    Input in; const Motion& mo = a.m; const Course& c = q.c; int tk = q.tick; const auto& S = c.stops[mo.route]; double v = std::max(mo.v, 4.0);
    if (a.f.held || hold) { if (hold && a.f.charge >= hold_want) hold = 0; if (hold && a.f.chain > 0 && tk > a.f.last_q + (int)(1.35 * q.tps)) hold = 0; if (hold && tk > hold + (int)(1.2 * q.tps) && a.f.chain == 0) hold = 0; if (hold) in.held |= I_POWERSTEP; }
    if (mo.route != route) { route = mo.route; idx = 0; planned = -1; while (idx < (int)S.size() && S[idx].back < mo.s - 0.5) idx++; next_think = tk; }
    double rear = mo.s - 0.5 * a.p.len; bool moved = false; while (idx < (int)S.size() && (S[idx].type == ST_ROW ? S[idx].back < rear : S[idx].type == ST_RAIL ? S[idx].front + 2 < mo.s : S[idx].back <= mo.s)) { idx++; moved = true; } if (a.last_bits & (FELL | HIT_MAJOR)) { idx = 0; while (idx < (int)S.size() && S[idx].back < mo.s - 0.4) idx++; planned = -1; next_think = tk + (int)(m.react * q.tps); }
    if (moved || (a.last_bits & (HIT_MINOR | RECOVERY_ENDED | SHIELDED))) { planned = -1; next_think = std::max(next_think, tk + (int)(0.25 * m.react * q.tps * (0.6 + 0.8 * rng.u()))); }
    if (mo.mode == GRINDING) { rail(q, a, in); return boost(q, a, in); }
    if (mo.rec_left > 0 && mo.recovery != R_MINOR) return in;
    if ((planned < 0 || planned != idx) && tk >= next_think) { if (idx < (int)S.size()) plan(q, a); else { planned = idx; act = A_NONE; fired = true; goal = mo.lane_to; } }
    else if (!q.traps.empty() && tk % 12 == a.slot * 3 && act == A_NONE && planned == idx) plan(q, a);
    if (planned == idx && idx < (int)S.size()) { const Stop& st = S[idx]; double tf = to_front(a, st);
      if (mo.lane_to != goal && !fired_dodge(st) && tk - last_press > (int)(0.07 * q.tps) && (!mo.changing() || (mo.queued == 0 && a.p.queue > 0 && std::abs(goal - mo.lane_to) >= 1))) { int fin = mo.lane_to; if (fin != goal) { in.pressed |= goal > fin ? I_RIGHT : I_LEFT; last_press = tk; } }
      if (!fired) { double l = lead; bool go = false; if (act == A_RAIL) go = (st.front - mo.s) / v <= l; else if (act == A_TECH) go = (st.front - mo.s) / v <= l; else go = tf <= l; if (act != A_DODGE && mo.lane_to != goal) go = go && tf < l; if (go) { fired = true; fire(q, a, in); } }
      else if (a.e.air_jumps > 0 && act == A_JUMP && mo.mode == AIRBORNE && mo.vs < 0 && st.type == ST_ROW && st.back > rear) { double left = (st.back + 0.3 - mo.s) / v; double h = mo.height + mo.vs * left - 0.5 * a.p.g * left * left; if (h < 0.62 && mo.height > 0.5 && !lapse) in.pressed |= I_JUMP; } }
    if (a.l.idx >= 0) launch(q, a, in); else lt = -1;
    if (!q.shots.empty()) shots(q, a, in); if (a.active >= 0 && a.e.active_cd <= 0) card(q, a, in);
    return boost(q, a, in); }
  bool fired_dodge(const Stop&) const { return fired && act == A_DODGE; }
  void fire(const Race& q, const Racer& a, Input& in) { int k = act; if (confuse && (k == A_JUMP || k == A_SLIDE || k == A_SLIDE_P)) k = k == A_JUMP ? A_SLIDE : A_JUMP; switch (k) { case A_JUMP: case A_RAIL: case A_TECH: in.pressed |= I_JUMP; break; case A_SLIDE: case A_SLIDE_P: in.pressed |= I_SLIDE; break;
      case A_DODGE: { int d = dodge_to > a.m.lane_to ? I_RIGHT : I_LEFT; in.pressed |= d; last_press = q.tick; goal = dodge_to; if (use_hold && a.f.turbo == 0 && a.f.lockout == 0) { if (!hold) { hold = q.tick; hold_want = a.f.charge + 1 + (rng.u() < 0.3); in.pressed |= I_POWERSTEP; } in.held |= I_POWERSTEP; } break; } default: break; } }
  void launch(const Race& q, const Racer& a, Input& in) { if (lt != a.l.off) { lt = a.l.off; const Launch& l = q.c.launches[a.l.idx]; bool k = rng.u() < m.trick && !lose; trick_at = k ? a.l.off + l.offset_ticks + q.trick_t / 2 + (int)std::lround(sig * 1.3 * rng.n() * q.tps) : -2; land_at = k && a.l.contact >= 0 ? a.l.contact - q.land_t / 2 + (int)std::lround(sig * rng.n() * q.tps) : -2; }
    if (q.tick == trick_at || q.tick == land_at) in.pressed |= I_CONTEXT; }
  void rail(const Race& q, const Racer& a, Input& in) { int r = q.rail_index(a.g.rail); if (r < 0 || a.g.transfer) return; if (transfer_rail != r) { transfer_rail = r; transfer_aim = rng.u() < m.rail ? 0.35 * 0.3 + sig * rng.n() : 9; } for (auto& t : q.c.transfers) if (t.from == r) { double since = (a.m.s - t.at) / std::max(a.m.v, 4.0); if (since >= transfer_aim && since < transfer_aim + 0.05) { in.pressed |= t.dir > 0 ? I_RIGHT : I_LEFT; transfer_aim = 9; } } }
  Input& boost(const Race& q, const Racer& a, Input& in) { const Flow& f = a.f; if (f.meter < (int)q.t.boost_threshold_flow || f.boost || f.cooldown > 0 || a.m.rec_left > 0 || lose) { boost_at = -1; return in; } bool od = f.meter >= (int)q.t.overdrive_threshold_flow; double rest = q.c.finish - a.progress; if (m.save_od > 0 && !od && rest > 130 && a.combo_hint() && rng_save) { return in; } if (boost_at < 0) { rng_save = false; boost_at = q.tick + 1 + (int)(-m.boost_delay * std::log(1 - rng.u()) * q.tps); } if (f.turbo > 0 && m.depth >= 3) return in; if (q.tick >= boost_at) { in.pressed |= I_BOOST; boost_at = -1; rng_save = rng.u() < m.save_od; } return in; }
  bool rng_save = true;
  void shots(const Race& q, const Racer& a, Input& in) { for (auto& s : q.shots) if (s.live && s.target == a.slot) { if (shot_id != s.warn) { shot_id = s.warn; double dly = m.react + net.one_way * 2; shot_at = rng.u() < m.defend ? std::max(s.warn + (int)(dly * q.tps), s.arrive - (int)(0.17 * q.tps) + (int)std::lround(1.5 * sig * rng.n() * q.tps)) : -1; } if (q.tick == shot_at) { int n = q.c.routes[a.m.route].lanes, l = a.m.lane_to; int d = l == 0 ? 1 : l == n - 1 ? -1 : (rng.u() < 0.5 ? 1 : -1); in.pressed |= d > 0 ? I_RIGHT : I_LEFT; planned = -1; next_think = q.tick + 8; } } }
  int shot_id = -1;
  void card(const Race& q, const Racer& a, Input& in) { const Motion& mo = a.m; int k = a.active; if (lose) return; bool go = false; if (k == C_BANANA_TRAIL || k == C_OIL_SLICK) { if (mo.mode != GROUNDED && mo.mode != SLIDING) return; for (auto& o : q.r) if (o.slot != a.slot && !o.finished && o.m.route == mo.route) { double g = mo.s - o.m.s; if (g > 4 && g < 22) go = true; } } else if (k == C_STICKY_BOMB) { for (auto& o : q.r) if (o.slot != a.slot && !o.finished && o.m.route == mo.route) { double g = o.m.s - mo.s; if (g > 2 && g < 28) go = true; } } else if (k == C_EMP) { for (auto& o : q.r) if (o.slot != a.slot && q.near(a, o, 14) && o.active >= 0) go = true; }
    else if (k == C_GHOST_RUNNER) { const auto& S = q.c.stops[mo.route]; if (idx < (int)S.size() && S[idx].type == ST_ROW && !fired && planned == idx && act != A_NONE && S[idx].kind[mo.lane_to] != K_GAP && to_front(a, S[idx]) < 0.07 && rng.u() < 0.5) { in.pressed |= I_CARD; } return; } else if (k == C_GIANT_MODE) go = mo.mode == GROUNDED; else if (k == C_AIR_DASH) { go = mo.mode == AIRBORNE && mo.vs < 1.0 && mo.height > 0.4; if (go && rng.u() < 0.5 * m.trick) in.pressed |= I_CARD; return; } else if (k == C_TURBO_WINGS) { go = mo.mode == AIRBORNE && mo.vs > 0 && mo.height > 0.5; if (go && idx < (int)q.c.stops[mo.route].size() && q.c.stops[mo.route][idx].front - mo.s < 12 && !fired) go = false; }
    if (!go) { card_at = -1; return; } if (card_at < 0) card_at = q.tick + 1 + (int)(-std::log(1 - rng.u()) * (0.3 + 3 * (1 - m.attack)) * q.tps); if (q.tick >= card_at) { in.pressed |= I_CARD; card_at = -1; } }
  // the connection between the press and the host
  Input act_now(const Race& q, const Racer& a) { double now = (q.tick - q.start_tick) * q.base.dt; if (net.drop_at >= 0 && now >= net.drop_at && !net.takeover) return Input(); if (net.afk_at >= 0 && now >= net.afk_at && now < net.afk_until) return Input(); Input in = think(q, a); if (net.mode == 0) return in;
    double d; if (net.mode == 1) { d = 2 * net.one_way * (1 - net.honour) + std::fabs(net.jitter * rng.n()); while (rng.u() < net.loss) d += 2.0 / q.tps; } else { d = net.one_way + std::fabs(net.jitter * rng.n()) ; while (rng.u() < net.loss) d += 2.0 / q.tps; d = std::max(0.0, d - net.one_way - net.buffer); if (net.mode == 3) d = d <= net.honour ? 0 : d - net.honour; }
    int due = q.tick + (int)std::lround(d * q.tps); Input out; if (in.pressed) wire.push_back({due, in}); out.held = in.held; for (size_t i = 0; i < wire.size();) if (wire[i].first <= q.tick) { out.pressed |= wire[i].second.pressed; wire.erase(wire.begin() + i); } else i++; return out; }
};
} // namespace fw
