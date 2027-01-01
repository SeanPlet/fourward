// Course data as Python compiles it from the game's own .tres files or from the generator.
#pragma once
#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>
constexpr double INF = std::numeric_limits<double>::infinity();
enum Kind { K_FREE = 0, K_LOW, K_OVER, K_BLOCK, K_GAP, K_MAJOR, K_TRAIN };
struct Proxy {
  int id, route, kind; bool gap, major;
  double box[6], delta[3]; double start_sec, travel_sec; bool scheduled, back;
  int start_tick = 0, way_ticks = 0;
};
struct Anchor { int route; double s; int lane; };
struct Connector {
  int kind, from_route; double from_s; int to_route; double to_s; int first, count, offset;
  double shift, drop; bool technical; int tid, tgroup; double twindow; int window_ticks = 0;
  double marker_s; int risk; // lab: what the preview arrow tells the players
};
struct Rail { int id, group, route, lane; double start, end, entry, s_tol, lat_tol, h_tol, min_speed, cap, lateral; std::vector<double> hs, hm; };
struct Transfer { int id, group, from, to; double at, window; double close; int dir; };
struct Opp { int id, action, route, group; double approach, clearance; unsigned lanes, targets; std::vector<int> proxies; };
struct Launch { int id, route; unsigned lanes; double start, lip, lip_h, speed; int landing_id; unsigned landing_lanes; double land0, land1, offset_sec; int group; int offset_ticks = 0; };
struct Token { int id, route, lane; double s; };
struct Route {
  int lanes; double length; double end = INF; int entry_stage = 0;
  std::vector<double> gates, ks, kp; std::vector<int> leaving, rails;
  std::vector<int> order; std::vector<double> reach0, reach1far; // proxies of the route by reach
};
inline double profile(const std::vector<double>& s, const std::vector<double>& m, double x) {
  size_t n = std::min(s.size(), m.size());
  if (!n) return 0.0;
  if (x <= s[0]) return m[0];
  for (size_t i = 1; i < n; i++) if (x < s[i]) {
    double span = s[i] - s[i-1], share = (x - s[i-1]) / span;
    return m[i-1] + (m[i] - m[i-1]) * share;
  }
  return m[n-1];
}
// A stop of the pilot's plan: a hazard row, a fork, a rail entry, a ramp.
struct Stop { int type; double s, front, back; int kind[5]; int ref; bool pay[5]; }; // pay: the lane's hazard has a skill opportunity
enum StopType { ST_ROW = 0, ST_FORK, ST_RAIL, ST_RAMP };
struct Course {
  std::string name; double lane_width = 2.2, countdown = 3, limit = 110, finish = 0;
  std::vector<int> start_lanes; std::vector<double> gates;
  std::vector<Route> routes; std::vector<Proxy> proxies; std::vector<Anchor> anchors;
  std::vector<std::vector<Anchor>> stage_anchors;
  std::vector<Connector> connectors; std::vector<Rail> rails; std::vector<Transfer> transfers;
  std::vector<Opp> opps; std::vector<Launch> launches; std::vector<Token> tokens;
  std::vector<std::vector<Stop>> stops; // per route
  std::unordered_map<int,int> proxy_index;
  double ramps0 = INF, ramps1 = -INF;
  int tps = 0;
  double center(int route, int lane) const { return (double(lane) - 0.5 * double(routes[route].lanes - 1)) * lane_width; }
  double mapped(int route, double s) const { return route == 0 ? s : profile(routes[route].ks, routes[route].kp, s); }
  static int s2t(double sec, int tps) { return std::max(1, (int)std::llround(sec * tps)); }
  void bind(int t) {
    tps = t;
    for (auto& p : proxies) if (p.scheduled) {
      p.start_tick = std::max(0, (int)std::llround(p.start_sec * t)); p.way_ticks = s2t(p.travel_sec, t); }
    for (auto& c : connectors) c.window_ticks = c.technical ? s2t(c.twindow, t) : 0;
    for (auto& l : launches) l.offset_ticks = s2t(l.offset_sec, t);
  }
  void parse(const std::string& text) {
    std::istringstream in(text); std::string line;
    auto lanes_of = [](const std::string& w) { unsigned m = 0; for (char c : w) if (c != '-') m |= 1u << (c - '0'); return m; };
    while (std::getline(in, line)) {
      if (line.empty()) continue;
      std::istringstream l(line); std::string k; l >> k;
      auto num = [&]() { std::string w; l >> w; return w == "inf" ? INF : std::stod(w); };
      if (k == "name") l >> name;
      else if (k == "lane_width") lane_width = num();
      else if (k == "countdown") countdown = num();
      else if (k == "limit") limit = num();
      else if (k == "finish") finish = num();
      else if (k == "start") { int x; while (l >> x) start_lanes.push_back(x); }
      else if (k == "gates") { std::string w; while (l >> w) gates.push_back(std::stod(w)); }
      else if (k == "route") { Route r; l >> r.lanes; r.length = num(); r.entry_stage = (int)num(); int n = (int)num();
        for (int i = 0; i < n; i++) r.gates.push_back(num()); n = (int)num();
        for (int i = 0; i < n; i++) r.ks.push_back(num()); for (int i = 0; i < n; i++) r.kp.push_back(num()); routes.push_back(r); }
      else if (k == "proxy") { Proxy p; l >> p.id >> p.route >> p.kind; for (double& b : p.box) b = num();
        p.scheduled = num() != 0; p.start_sec = num(); p.travel_sec = num(); for (double& d : p.delta) d = num(); p.back = num() != 0;
        p.gap = p.kind == K_GAP; p.major = p.kind == K_MAJOR || p.kind == K_TRAIN; proxy_index[p.id] = (int)proxies.size(); proxies.push_back(p); }
      else if (k == "anchor") { Anchor a; l >> a.route; a.s = num(); l >> a.lane; anchors.push_back(a); }
      else if (k == "stage_anchors") { std::vector<Anchor> v; int i; while (l >> i) v.push_back(anchors[i]); stage_anchors.push_back(v); }
      else if (k == "connector") { Connector c; l >> c.kind >> c.from_route; c.from_s = num(); l >> c.to_route; c.to_s = num();
        l >> c.first >> c.count >> c.offset; c.shift = num(); c.drop = num(); c.technical = num() != 0; l >> c.tid >> c.tgroup; c.twindow = num(); c.marker_s = num(); c.risk = (int)num(); connectors.push_back(c); }
      else if (k == "rail") { Rail r; l >> r.id >> r.group >> r.route >> r.lane; r.start = num(); r.end = num(); r.entry = num(); r.s_tol = num(); r.lat_tol = num(); r.h_tol = num(); r.min_speed = num(); r.cap = num();
        int n = (int)num(); for (int i = 0; i < n; i++) r.hs.push_back(num()); for (int i = 0; i < n; i++) r.hm.push_back(num()); rails.push_back(r); }
      else if (k == "transfer") { Transfer t; l >> t.id >> t.group >> t.from >> t.to; t.at = num(); t.window = num(); transfers.push_back(t); }
      else if (k == "opp") { Opp o; std::string a, b; l >> o.id >> o.action >> o.route >> o.group; o.approach = num(); o.clearance = num(); l >> a >> b; o.lanes = lanes_of(a); o.targets = lanes_of(b); int x; while (l >> x) { auto it = proxy_index.find(x); if (it != proxy_index.end()) o.proxies.push_back(it->second); } opps.push_back(o); }
      else if (k == "launch") { Launch a; std::string m, n; l >> a.id >> a.route >> m; a.lanes = lanes_of(m); a.start = num(); a.lip = num(); a.lip_h = num(); a.speed = num(); l >> a.landing_id >> n; a.landing_lanes = lanes_of(n); a.land0 = num(); a.land1 = num(); a.offset_sec = num(); l >> a.group; launches.push_back(a); }
      else if (k == "token") { Token t; l >> t.id >> t.route >> t.lane; t.s = num(); tokens.push_back(t); }
      else throw std::runtime_error("course: unknown record " + k);
    }
    finish_build();
  }
  void finish_build() {
    for (size_t i = 0; i < connectors.size(); i++) { auto& c = connectors[i]; routes[c.from_route].leaving.push_back((int)i);
      if (c.kind != 0) routes[c.from_route].end = std::min(routes[c.from_route].end, c.from_s); }
    for (size_t i = 0; i < rails.size(); i++) { rails[i].lateral = center(rails[i].route, rails[i].lane); routes[rails[i].route].rails.push_back((int)i); }
    for (auto& t : transfers) { t.close = t.at + rails[t.from].cap * t.window; t.dir = rails[t.to].lane > rails[t.from].lane ? 1 : -1; }
    std::stable_sort(opps.begin(), opps.end(), [](const Opp& a, const Opp& b) { return a.clearance != b.clearance ? a.clearance < b.clearance : a.id < b.id; });
    std::stable_sort(tokens.begin(), tokens.end(), [](const Token& a, const Token& b) { return a.route != b.route ? a.route < b.route : a.s < b.s; });
    for (auto& a : launches) { ramps0 = std::min(ramps0, a.start); ramps1 = std::max(ramps1, a.lip); }
    for (size_t r = 0; r < routes.size(); r++) {
      std::vector<int> idx; for (size_t i = 0; i < proxies.size(); i++) if (proxies[i].route == (int)r) idx.push_back((int)i);
      auto lo = [&](int i) { return proxies[i].box[0] + std::min(proxies[i].delta[0], 0.0); };
      std::sort(idx.begin(), idx.end(), [&](int a, int b) { return lo(a) != lo(b) ? lo(a) < lo(b) : a < b; });
      double far = -INF;
      for (int i : idx) { far = std::max(far, proxies[i].box[1] + std::max(proxies[i].delta[0], 0.0));
        routes[r].order.push_back(i); routes[r].reach0.push_back(lo(i)); routes[r].reach1far.push_back(far); }
    }
    build_stops();
  }
  void build_stops() {
    stops.assign(routes.size(), {});
    for (size_t r = 0; r < routes.size(); r++) {
      std::map<long long, Stop> rows;
      for (auto& p : proxies) if (p.route == (int)r) {
        double mid = 0.5 * (p.box[0] + p.box[1]); long long key = std::llround(mid * 1000);
        auto it = rows.find(key);
        if (it == rows.end()) { Stop st{}; st.type = ST_ROW; st.s = mid; st.front = INF; st.back = -INF; st.ref = (p.id / 10) * 10; it = rows.emplace(key, st).first; }
        int lane = p.id % 10; it->second.kind[lane] = p.kind;
        it->second.front = std::min(it->second.front, p.box[0] + std::min(0.0, p.delta[0]));
        it->second.back = std::max(it->second.back, p.box[1]);
      }
      for (auto& o : opps) if (o.route == (int)r) for (int i : o.proxies) { double mid = 0.5 * (proxies[i].box[0] + proxies[i].box[1]); auto it = rows.find(std::llround(mid * 1000)); if (it != rows.end()) it->second.pay[proxies[i].id % 10] = true; }
      for (auto& kv : rows) stops[r].push_back(kv.second);
      for (size_t i = 0; i < connectors.size(); i++) if (connectors[i].from_route == (int)r && connectors[i].kind == 0) {
        Stop st{}; st.type = ST_FORK; st.s = st.front = st.back = connectors[i].from_s; st.ref = (int)i; stops[r].push_back(st); }
      for (size_t i = 0; i < rails.size(); i++) if (rails[i].route == (int)r) {
        bool second = false; for (auto& t : transfers) if (t.to == (int)i && rails[t.from].end > rails[i].entry + 4) second = true;
        if (second) continue;
        Stop st{}; st.type = ST_RAIL; st.s = st.front = st.back = rails[i].entry; st.ref = (int)i; stops[r].push_back(st); }
      for (size_t i = 0; i < launches.size(); i++) if (launches[i].route == (int)r) {
        Stop st{}; st.type = ST_RAMP; st.s = st.front = launches[i].start; st.back = launches[i].lip; st.ref = (int)i; stops[r].push_back(st); }
      std::stable_sort(stops[r].begin(), stops[r].end(), [](const Stop& a, const Stop& b) { return a.front < b.front; });
    }
  }
};
