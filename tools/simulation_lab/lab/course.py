"""Courses: the two the game has, and the text form that the engine reads. Ports the data side of
RaceCourse, TrackAssembler and RouteGraph."""
import copy
from .tres import Obj, load, REPO

KIND = {'low': 1, 'overhead': 2, 'blocks': 3, 'gap': 4}
FORK, MERGE, DROP = 0, 1, 2


def profile(ks, kp, x):
    n = min(len(ks), len(kp))
    if not n:
        return 0.0
    if x <= ks[0]:
        return kp[0]
    for i in range(1, n):
        if x < ks[i]:
            return kp[i-1] + (kp[i] - kp[i-1]) * ((x - ks[i-1]) / (ks[i] - ks[i-1]))
    return kp[n-1]


def assemble(layout, registry):
    """TrackAssembler.assemble, without the world mapping."""
    c = Obj(course_id=layout.course_id, lane_count=5, lane_width_m=layout.lane_width_m,
            countdown_seconds=layout.countdown_seconds, time_limit_seconds=layout.time_limit_seconds,
            shape_keys=layout.shape_keys, shapes=layout.shapes, anchors=[], connectors=[], rails=[],
            rail_transfers=[], opportunities=[], launches=[], tokens=[], markers={}, start_lanes=None)
    drafts = [Obj(lane_count=5, length_m=0.0, row_s=[], row_cells=[], elevation_s=[], elevation_m=[], gate_s=[], gate_stages=[])]
    gates, opened, stage, base_h = [], {}, 0, 0.0
    for pos, sid in enumerate(layout.segment_ids):
        d = registry[sid] if isinstance(sid, str) else sid
        ident = lambda x: (pos + 1) * 1000 + x
        if pos == 0:
            c.start_lanes = list(d.start_lanes); c.lane_count = drafts[0].lane_count = d.tracks[0].lane_count
        routes, starts, first_rows = [], [], []
        for i, t in enumerate(d.tracks):
            if i == 0:
                r = 0
            elif t.enters:
                r = opened[t.branch]
            else:
                drafts.append(Obj(lane_count=t.lane_count, length_m=0.0, row_s=[], row_cells=[], elevation_s=[], elevation_m=[], gate_s=[], gate_stages=[]))
                r = len(drafts) - 1
            routes.append(r); starts.append(drafts[r].length_m); first_rows.append(len(drafts[r].row_s))
        for i, t in enumerate(d.tracks):
            dr, off = drafts[routes[i]], starts[i]
            for s, cells in zip(t.row_s, t.row_cells):
                dr.row_s.append(off + s); dr.row_cells.append(cells)
            def knot(s, h):
                if dr.elevation_s and dr.elevation_s[-1] == s and abs(dr.elevation_m[-1] - h) < 1e-6:
                    return
                dr.elevation_s.append(s); dr.elevation_m.append(h)
            knot(off, base_h + profile(t.elevation_s, t.elevation_m, 0.0))
            for s, h in zip(t.elevation_s, t.elevation_m):
                knot(off + s, base_h + h)
            knot(off + t.length_m, base_h + profile(t.elevation_s, t.elevation_m, t.length_m))
            for g, s in enumerate(t.gate_s):
                if s < 0:
                    continue
                if routes[i] == 0:
                    gates.append(off + s)
                else:
                    dr.gate_stages.append(stage + g); dr.gate_s.append(off + s)
        first_connector = len(c.connectors)
        for q in d.get('connectors') or []:
            k = copy.copy(q)
            k['from_route'], k['from_s'] = routes[q.from_route], starts[q.from_route] + q.from_s
            k['to_route'], k['to_s'] = routes[q.to_route], starts[q.to_route] + q.to_s
            if q.technical:
                k['transition_id'], k['transition_group_id'] = ident(q.transition_id), ident(q.transition_group_id)
            c.connectors.append(k)
        for p in d.get('previews') or []:
            c.markers[first_connector + p.connector] = starts[d.connectors[p.connector].from_route] + p.marker_s
        for a in d.get('anchors') or []:
            c.anchors.append(Obj(route_id=routes[a.route_id], s=starts[a.route_id] + a.s, lane=a.lane))
        for o in d.get('opportunities') or []:
            k = copy.copy(o); tr = o.get('route_id') or 0
            k.update(id=ident(o.id), group_id=ident(o.group_id), route_id=routes[tr], approach_s=starts[tr] + o.approach_s,
                     clearance_s=starts[tr] + o.clearance_s,
                     proxy_ids=[routes[tr] * 100000 + (first_rows[tr] + p // 10) * 10 + p % 10 for p in o.proxy_ids])
            c.opportunities.append(k)
        for l in d.get('launches') or []:
            k = copy.copy(l); r = copy.copy(l.ramp)
            r.update(id=ident(r.id), route_id=0, start_s=starts[0] + r.start_s, lip_s=starts[0] + r.lip_s)
            k.update(ramp=r, landing_id=ident(l.landing_id), group_id=ident(l.group_id),
                     landing_start_s=starts[0] + l.landing_start_s, landing_end_s=starts[0] + l.landing_end_s)
            c.launches.append(k)
        for r in d.get('rails') or []:
            k = copy.copy(r); off = starts[r.route_id]
            k.update(id=ident(r.id), group_id=ident(r.group_id), route_id=routes[r.route_id], start_s=off + r.start_s,
                     end_s=off + r.end_s, entry_s=off + r.entry_s, height_s=[off + x for x in r.height_s])
            c.rails.append(k)
        for x in d.get('rail_transfers') or d.get('transfers') or []:
            k = copy.copy(x); fr = next(r for r in d.rails if r.id == x.from_rail_id)
            k.update(id=ident(x.id), group_id=ident(x.group_id), from_rail_id=ident(x.from_rail_id), to_rail_id=ident(x.to_rail_id),
                     at_s=starts[fr.route_id] + x.at_s)
            c.rail_transfers.append(k)
        for (lane, s, tr) in d.get('tokens') or []:
            c.tokens.append((routes[tr], lane, starts[tr] + s))
        for i, t in enumerate(d.tracks):
            drafts[routes[i]].length_m += t.length_m
            if i and t.leaves:
                opened[t.branch] = routes[i]
            elif i:
                opened.pop(t.branch, None)
        stage += max([len(t.gate_s) for t in d.tracks] + [0])
        base_h += profile(d.tracks[0].elevation_s, d.tracks[0].elevation_m, d.tracks[0].length_m)
    c.update(row_s=drafts[0].row_s, row_cells=drafts[0].row_cells, routes=drafts[1:], checkpoints=gates[:-1], finish_s=gates[-1],
             route_length_m=drafts[0].length_m, elevation_s=drafts[0].elevation_s, elevation_m=drafts[0].elevation_m)
    return c


def game_segments():
    out = {}
    for p in sorted((REPO / 'resources/maps/segments').glob('*.tres')):
        o = load(f'resources/maps/segments/{p.name}')
        if 'tracks' in o:
            out[o.id] = o
    return out


def load_game_course(name):
    if name == 'metro_phase03':
        return assemble(load('resources/maps/phase03_course.tres'), game_segments())
    file = {'greybox_01': 'greybox_course', 'stress_corridor': 'stress_corridor_course'}.get(name, name)
    c = Obj(load(f'resources/maps/{file}.tres'))
    o = c.opportunity_set
    c.update(opportunities=o.opportunities if o else [], launches=(o.get('launches') or []) if o else [], tokens=[], markers={})
    return c


def compile_course(c, name=None):
    """The text the engine reads; RouteGraph's derivations happen here."""
    f = lambda x: 'inf' if x == float('inf') else repr(float(x))
    w = c.lane_width_m
    lanes = [c.lane_count] + [r.lane_count for r in c.routes]
    lengths = [c.route_length_m] + [r.length_m for r in c.routes]
    elev = [(c.elevation_s, c.elevation_m)] + [(r.elevation_s, r.elevation_m) for r in c.routes]
    gates = list(c.checkpoints) + [c.finish_s]
    out = [f'name {name or c.course_id}', f'lane_width {f(w)}', f'countdown {f(c.countdown_seconds)}', f'limit {f(c.time_limit_seconds)}',
           f'finish {f(c.finish_s)}', 'start ' + ' '.join(map(str, c.start_lanes)), 'gates ' + ' '.join(map(f, gates))]
    ks, kp, gs, entry = [[0.0, lengths[0]]], [[0.0, lengths[0]]], [gates], [0]
    def mapped(r, s):
        return s if r == 0 else profile(ks[r], kp[r], s)
    def stage_at(r, s):
        return entry[r] + sum(1 for g in gs[r] if g != float('inf') and g <= s)
    for r in range(1, len(lanes)):
        fork = next(q for q in c.connectors if q.to_route == r and q.kind == FORK)
        leave = next(q for q in c.connectors if q.from_route == r and q.kind != FORK)
        ep, xp = mapped(fork.from_route, fork.from_s), mapped(leave.to_route, leave.to_s)
        entry.append(stage_at(fork.from_route, fork.from_s))
        g = [float('inf')] * len(gates); rt = c.routes[r-1]; a, b = [0.0], [ep]
        for st, s in zip(rt.get('gate_stages') or [], rt.get('gate_s') or []):
            g[st] = s
        for st in range(len(gates)):
            if g[st] != float('inf'):
                a.append(g[st]); b.append(gates[st])
            elif ep < gates[st] < xp:
                raise ValueError(f'route {r} has no position for gate {st}')
        a.append(lengths[r]); b.append(xp); ks.append(a); kp.append(b); gs.append(g)
    for r in range(len(lanes)):
        out.append(f'route {lanes[r]} {f(lengths[r])} {entry[r]} {len(gates)} ' + ' '.join(map(f, gs[r])) + f' {len(ks[r])} ' + ' '.join(map(f, ks[r] + kp[r])))
    center = lambda r, l: (float(l) - 0.5 * float(lanes[r] - 1)) * w
    rows = [(0, c.row_s, c.row_cells)] + [(i + 1, r.row_s, r.row_cells) for i, r in enumerate(c.routes)]
    shape = dict(zip(c.shape_keys, c.shapes))
    for r, rs, cells in rows:
        for row, (s, cs) in enumerate(zip(rs, cells)):
            for lane, ch in enumerate(cs[:lanes[r]]):
                p = shape.get(ch)
                if p is None:
                    continue
                kind = next(KIND[t] for t in p.tags if t in KIND); major = 'major' in p.tags; sch = p.get('schedule')
                if major:
                    kind = 6 if sch else 5
                lc = center(r, lane)
                box = [p.s_min + s, p.s_max + s, p.lateral_min + lc, p.lateral_max + lc, p.height_min, p.height_max]
                sc = [1, sch.start_seconds, sch.travel_seconds, sch.delta_s, sch.delta_lateral, sch.delta_height, int(sch.returns)] if sch else [0, 0, 0, 0, 0, 0, 0]
                out.append(f'proxy {r * 100000 + (row + 1) * 10 + lane} {r} {kind} ' + ' '.join(map(f, box)) + ' ' + ' '.join(map(f, sc)))
    for a in c.anchors:
        out.append(f'anchor {a.route_id} {f(a.s)} {a.lane}')
    for st in range(len(gates)):
        use = [i for i, a in enumerate(c.anchors) if (a.s <= gates[st] if a.route_id == 0 else
               (a.s <= gs[a.route_id][st] if gs[a.route_id][st] != float('inf') else mapped(a.route_id, a.s) <= gates[st]))]
        out.append('stage_anchors ' + ' '.join(map(str, use)))
    for i, q in enumerate(c.connectors):
        fl, tl = q.from_lanes[0], q.to_lanes[0]
        drop = profile(*elev[q.from_route], q.from_s) - profile(*elev[q.to_route], q.to_s) if q.kind == DROP else 0.0
        out.append(f'connector {q.kind} {q.from_route} {f(q.from_s)} {q.to_route} {f(q.to_s)} {fl} {len(q.from_lanes)} {tl - fl} '
                   f'{f(center(q.to_route, tl) - center(q.from_route, fl))} {f(drop)} {int(q.technical)} {q.transition_id} {q.transition_group_id} '
                   f'{f(q.transition_window_seconds)} {f(c.markers.get(i, q.from_s - 32.0))} {int(q.get("risk") or 0)}')
    idx = {}
    for i, r in enumerate(c.rails):
        idx[r.id] = i
        out.append(f'rail {r.id} {r.group_id} {r.route_id} {r.lane} ' + ' '.join(map(f, [r.start_s, r.end_s, r.entry_s, r.entry_s_tolerance_m, r.entry_lateral_tolerance_m,
                   r.entry_height_tolerance_m, r.min_entry_speed_mps, r.speed_cap_mps])) + f' {len(r.height_s)} ' + ' '.join(map(f, list(r.height_s) + list(r.height_m))))
    for x in c.rail_transfers:
        out.append(f'transfer {x.id} {x.group_id} {idx[x.from_rail_id]} {idx[x.to_rail_id]} {f(x.at_s)} {f(x.window_seconds)}')
    mask = lambda ls: ''.join(map(str, ls)) or '-'
    for o in c.opportunities:
        out.append(f'opp {o.id} {o.action or 0} {o.route_id or 0} {o.group_id} {f(o.approach_s)} {f(o.clearance_s)} {mask(o.lanes)} {mask(o.target_lanes)} ' + ' '.join(map(str, o.proxy_ids)))
    for l in c.launches:
        r = l.ramp
        out.append(f'launch {r.id} {r.route_id} {mask(r.lanes)} {f(r.start_s)} {f(r.lip_s)} {f(r.lip_height_m)} {f(r.launch_speed_mps)} {l.landing_id} {mask(l.landing_lanes)} '
                   f'{f(l.landing_start_s)} {f(l.landing_end_s)} {f(l.trick_offset_seconds)} {l.group_id}')
    for i, (r, lane, s) in enumerate(c.tokens):
        out.append(f'token {i} {r} {lane} {f(s)}')
    return '\n'.join(out) + '\n'
