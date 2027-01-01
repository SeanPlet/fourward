// The C interface that Python loads with ctypes.
#include "match.hpp"
#include <atomic>
#include <thread>
#include <cstdio>
#include <memory>
#include <mutex>
using namespace fw;
static std::vector<std::unique_ptr<Course>> g_courses; static std::string g_error;
extern "C" {
const char* fw_error() { return g_error.c_str(); }
int fw_course(const char* text, int tps) { try { auto c = std::make_unique<Course>(); c->parse(text); c->bind(tps); g_courses.push_back(std::move(c)); return (int)g_courses.size() - 1; } catch (std::exception& e) { g_error = e.what(); return -1; } }
void fw_clear() { g_courses.clear(); }
static bool tunables(Tunables& t, const char* text) { std::istringstream in(text); std::string k; double v; while (in >> k >> v) if (!t.set(k, v)) { g_error = "unknown tunable " + k; return false; } return true; }
// Plays recorded input scripts: pressed/held are [ticks*racers] bit fields. Returns ticks run.
int fw_play(int course, const char* tun, int racers, int ticks, const int* pressed, const int* held, double* out, int out_stride, double* trace, int trace_every, int first_slot) {
  Tunables t; if (!tunables(t, tun)) return -1; Race race(*g_courses[course], t, racers); int n = 0;
  if (first_slot) for (auto& a : race.r) { int lane = race.c.start_lanes[a.slot + first_slot]; a.m.lane_from = a.m.lane_to = lane; a.m.lateral = race.c.center(0, lane); }
  while (!race.ended && race.tick < ticks + race.limit) {
    race.step([&](Racer& a, Race& q) { Input i; if (q.tick < ticks) { i.pressed = pressed[q.tick * racers + a.slot]; i.held = held[q.tick * racers + a.slot]; } return i; });
    if (trace && race.tick % trace_every == 0) for (auto& a : race.r) { double* p = trace + (n * racers + a.slot) * 6; p[0] = a.m.s; p[1] = a.m.lateral; p[2] = a.m.height; p[3] = a.m.route; p[4] = a.f.meter; p[5] = a.m.v; }
    if (trace && race.tick % trace_every == 0) n++; }
  for (auto& a : race.r) { double* p = out + a.slot * out_stride; const Stats& s = a.st; double v[] = {double(a.finished), double(a.finish_tick), a.finish_frac, a.finished ? race.time_of(a) : -1, double(s.granted), double(s.spent), double(s.boosts), double(s.overdrives), double(s.turbos), double(s.cashouts), double(s.skids), double(s.pdodge), double(s.pslide), double(s.tricks), double(s.landings), double(s.powersteps), double(s.mult_ticks), double(s.minor), double(s.major), double(s.falls), double(s.draft_flow), s.vmax, double(a.f.meter), double(s.max_combo), double(race.place_of(a.slot)), double(s.grinds), double(s.transitions), double(s.penalties), double(race.rank_changes), a.m.s }; for (int i = 0; i < (int)(sizeof v / sizeof *v) && i < out_stride; i++) p[i] = v[i]; }
  return race.tick; }

int fw_cols() { return COLS; }
int fw_mind_n() { return MIND_N; }
const char* fw_mind_names() { static std::string s;
#define NM(n,d) s += #n " ";
  if (s.empty()) { MINDS(NM) }
  return s.c_str(); }
static bool rules(Rules& R, const char* text) { std::istringstream in(text); std::string line; while (std::getline(in, line)) { std::istringstream l(line); std::string k; l >> k; if (k.empty()) continue; if (k == "target") l >> R.target; else if (k == "fixed_races") l >> R.fixed_races; else if (k == "max_races") l >> R.max_races; else if (k == "points") for (double& p : R.points) l >> p; else if (k == "offers") for (int& p : R.offers) l >> p; else if (k == "rarity") { int i; l >> i; for (double& p : R.rarity[i]) l >> p; } else if (k == "draft_by") l >> R.draft_by; else if (k == "last_mult") l >> R.last_mult; else if (k == "opening") l >> R.opening; else if (k == "attack_from") l >> R.attack_from; else if (k == "start_by") l >> R.start_by; else if (k == "card") { int i; l >> i; CardInfo& c = R.cards[i]; int a, ok, at; l >> c.rarity >> c.max_stack >> a >> ok >> at; c.attack = at; c.active = a; c.allowed = ok; for (double& r : c.rating) l >> r; } else { g_error = "unknown rule " + k; return false; } } return true; }
// spec: MIND_N mind values, then one_way jitter loss buffer honour mode drop_at afk_at afk_until takeover companion strength sandbag scale preset_mask
static Entrant entrant(const double* p, int arch) { Entrant e; std::memcpy(static_cast<void*>(&e.mind), p, sizeof(Mind)); p += MIND_N; e.arch = arch; e.net.one_way = p[0]; e.net.jitter = p[1]; e.net.loss = p[2]; e.net.buffer = p[3]; e.net.honour = p[4]; e.net.mode = (int)p[5]; e.net.drop_at = p[6]; e.net.afk_at = p[7]; e.net.afk_until = p[8]; e.net.takeover = (int)p[9]; e.companion = (int)p[10]; e.companion_strength = p[11]; e.sandbag_races = (int)p[12]; e.scale = p[13]; uint64_t m = (uint64_t)p[14]; for (int i = 0; i < CARD_COUNT; i++) if (m >> i & 1) e.preset.push_back(i); return e; }
constexpr int SPEC = MIND_N + 15;
int fw_spec_n() { return SPEC; }
static std::vector<std::vector<double>> g_rows;
// Runs matches in parallel; each match depends only on its seed, never on the thread that ran it.
long fw_batch(const int* courses, int n_courses, const char* tun, const char* rule, const double* specs, const int* lineups, int n, int matches, unsigned long long seed, int threads) {
  Tunables t; Rules R; if (!tunables(t, tun) || !rules(R, rule)) return -1; std::vector<const Course*> cs; for (int i = 0; i < n_courses; i++) cs.push_back(g_courses[courses[i]].get()); g_rows.assign(matches, {}); std::atomic<int> next{0};
  auto work = [&]() { for (int i; (i = next.fetch_add(1)) < matches;) { std::vector<Entrant> en; for (int k = 0; k < n; k++) en.push_back(entrant(specs + (size_t)lineups[i * n + k] * SPEC, lineups[i * n + k])); run_match(cs, t, R, en, mix(seed, i), i, g_rows[i]); } };
  std::vector<std::thread> th; for (int k = 1; k < threads; k++) th.emplace_back(work); work(); for (auto& x : th) x.join(); long total = 0; for (auto& v : g_rows) total += (long)v.size() / COLS; return total; }
void fw_take(double* out) { for (auto& v : g_rows) { std::memcpy(out, v.data(), v.size() * sizeof(double)); out += v.size(); } g_rows.clear(); g_rows.shrink_to_fit(); }
static Trace g_trace;
// Replays race `race` of match `index` of a batch with a trace. Returns frames.
int fw_trace(const int* courses, int n_courses, const char* tun, const char* rule, const double* specs, const int* lineup, int n, unsigned long long seed, int index, int race) { Tunables t; Rules R; if (!tunables(t, tun) || !rules(R, rule)) return -1; std::vector<const Course*> cs; for (int i = 0; i < n_courses; i++) cs.push_back(g_courses[courses[i]].get()); std::vector<Entrant> en; for (int k = 0; k < n; k++) en.push_back(entrant(specs + (size_t)lineup[k] * SPEC, lineup[k])); std::vector<double> rows; g_trace = Trace(); run_match(cs, t, R, en, mix(seed, index), index, rows, &g_trace, race); g_rows.assign(1, rows); return g_trace.frames; }
int fw_trace_notes() { return (int)g_trace.notes.size(); }
long fw_trace_rows() { return (long)g_rows[0].size() / COLS; }
void fw_trace_take(double* v, double* notes) { std::memcpy(v, g_trace.v.data(), g_trace.v.size() * sizeof(double)); for (auto& k : g_trace.notes) { *notes++ = k.tick; *notes++ = k.slot; *notes++ = k.type; *notes++ = k.s; *notes++ = k.lateral; *notes++ = k.route; } }
}
