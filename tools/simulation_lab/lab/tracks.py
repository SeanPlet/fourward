"""Track generator: seeded layouts from configurable segments, in the game's own segment format.

Every generated row keeps at least one empty lane that baseline movement can reach from any lane, no
gate falls inside a branch, and nothing needs a card: 03_METRO_MADNESS.md's rules. Templates marked
with a pack ID follow that entry; the numbers inside them are the lab's.
Moving trains (U02, I01, N03), wallruns, breakable walls and portals are not generated."""
import random
from .course import assemble, compile_course, game_segments, load
from .tres import Obj

ROLL = 38.847272247712255                      # the game's own elevated entry length (U06)
_SHAPES = None


def shapes():
    """The game's collision shapes: L low, O overhead, B block, G gap, M major block."""
    global _SHAPES
    if _SHAPES is None:
        L = load('resources/maps/phase03_course.tres'); _SHAPES = L
    return _SHAPES


def track(lanes, length, rows, branch='', enters=True, leaves=True, gates=()):
    rows = sorted(rows)
    return Obj(lane_count=lanes, length_m=float(length), branch=branch, enters=enters, leaves=leaves, row_s=[float(s) for s, _ in rows],
               row_cells=[c for _, c in rows], elevation_s=[], elevation_m=[], gate_s=[float(g) for g in gates])


def opportunities(tracks, branches=True):
    """A perfect dodge for each block beside an empty lane, a perfect slide for each overhead gate."""
    out, n = [], 1
    for ti, t in enumerate(tracks):
        if ti and not branches:
            break
        for r, (s, cells) in enumerate(zip(t.row_s, t.row_cells)):
            for lane, ch in enumerate(cells):
                free = [x for x in (lane - 1, lane + 1) if 0 <= x < len(cells) and cells[x] == '.']
                if (ch in 'BM' and free) or ch == 'O':
                    dodge = ch in 'BM'; half = 0.5 if dodge else 0.2
                    out.append(Obj(id=n, group_id=n, action=0 if dodge else 1, route_id=ti, approach_s=max(0.1, s - 12 - half), clearance_s=s + half,
                                   lanes=[lane], target_lanes=free if dodge else [], proxy_ids=[(r + 1) * 10 + lane])); n += 1
    return out


def connector(kind, fr, fs, to, ts, fl, tl, tech=False, n=0):
    return Obj(kind=kind, from_route=fr, from_s=float(fs), to_route=to, to_s=float(ts), from_lanes=fl, to_lanes=tl, technical=tech,
               transition_id=870 + n if tech else 0, transition_group_id=870 + n if tech else 0, transition_window_seconds=0.3)


def segment(tracks, tokens=(), branch_rewards=True, **extra):
    return Obj(tracks=tracks, start_lanes=[0, 1, 3, 4], opportunities=opportunities(tracks, branch_rewards), tokens=list(tokens), **extra)


def rows(rng, lanes, a, b, gap, mix, fill):
    """Obstacle rows from a to b. mix: weights of L O B G M; fill: share of lanes taken."""
    out, s = [], a; kinds, w = zip(*mix.items())
    while s <= b:
        k = max(1, min(lanes - 1, round(lanes * fill + rng.uniform(-.8, .8)))); cells = ['.'] * lanes
        for lane in rng.sample(range(lanes), k):
            cells[lane] = rng.choices(kinds, w)[0]
        out.append((round(s, 2), ''.join(cells))); s += max(11.0, rng.uniform(.85, 1.2) * gap)
    return out


def coins(rng, length, count, lanes=5, tr=0):
    out = []
    for _ in range(count):
        lane, s = rng.randrange(lanes), rng.uniform(6, length - 12)
        out += [(lane, round(s + 2 * i, 2), tr) for i in range(3)]
    return out


DEFAULT = dict(gap=18.0, fill=.45, major=.0, token_groups=1, branch_rewards=True, shortcut_cut=12.0, shortcut_hazard='B', shortcut_fill=.5,
               elevated_rail=True, elevated_cut=2.0)


def make(kind, rng, p):
    """One segment of a kind, with parameters p."""
    g, f = p['gap'], p['fill']; coin = lambda L: coins(rng, L, p['token_groups']); M = p['major']
    if kind == 'start':                        # S01
        return segment([track(5, 60, rows(rng, 5, 30, 50, 18, {'L': 1, 'O': 1}, .3))], coin(60))
    if kind == 'slalom':                       # S02, I01 without the moving cargo
        return segment([track(5, 90, rows(rng, 5, 14, 80, g, {'B': 1 - M, 'M': M}, f), gates=[86])], coin(90))
    if kind == 'signs':                        # S03, N02
        return segment([track(5, 90, rows(rng, 5, 14, 80, g, {'O': 1}, f + .15), gates=[86])], coin(90))
    if kind == 'mixed':                        # M01, M02
        return segment([track(5, 90, rows(rng, 5, 14, 80, g, {'L': .8, 'O': 1, 'B': 1, 'M': M}, f + .1), gates=[86])], coin(90))
    if kind == 'scurve':                       # U05
        a, L = rng.choice(['B.B..', '..B.B']), []
        for i in range(4):
            L.append((14 + i * max(13, g * .9), a if i % 2 == 0 else '.B.B.'))
        return segment([track(5, 90, [x for x in L if x[0] < 82], gates=[86])], coin(90))
    if kind == 'gaps':                         # R01
        return segment([track(5, 90, rows(rng, 5, 16, 78, g * 1.15, {'G': 1}, f), gates=[86])], coin(90))
    if kind == 'trains':                       # U01: parked trains, a crash costs about 1.45 s
        return segment([track(5, 90, rows(rng, 5, 16, 78, g * 1.15, {'M': 1}, f), gates=[86])], coin(90))
    if kind == 'breather':                     # recovery section with FLOW to pick up
        return segment([track(5, 60, [(30, '.L.L.')], gates=[56])], coins(rng, 60, p['token_groups'] + 1))
    if kind == 'sprint':                       # F02
        return segment([track(5, 80, rows(rng, 5, 14, 40, 18, {'O': 1, 'B': 1}, f), gates=[60])], coin(50))
    if kind == 'shortcut':                     # F01, I05: a shorter two-lane branch
        ins, out = 30.0, 110.0; length = out - ins - p['shortcut_cut']; h = p['shortcut_hazard']; br, s = [], 18.0
        while s < length - 10:
            c = ['.', '.']; c[rng.randrange(2)] = h if rng.random() < .999 else h; br.append((round(s, 2), ''.join(c))); s += 11 / max(.35, p['shortcut_fill']) * .62
        main = [(14, '..L..')] + rows(rng, 5, 48, 92, g, {'B': 1, 'O': 1, 'L': .5}, f)
        return segment([track(5, 124, main, gates=[120]), track(2, length, br, 'shortcut', False, False)], coin(40), p['branch_rewards'],
                       connectors=[connector(0, 0, ins, 1, 0, [0, 1], [0, 1]), connector(1, 1, length, 0, out, [0, 1], [0, 1])],
                       previews=[Obj(connector=0, marker_s=0.5)])
    if kind == 'elevated':                     # U06 + R02 + R04 in one piece: technical entry, rail, rejoin
        ins, out = 40.0, 150.0; length = out - ins - p['elevated_cut']
        br = [(70, 'L.O'), (90, 'O.L')]; main = [(18, '.O.O.')] + rows(rng, 5, 60, 136, g, {'B': 1, 'O': 1, 'L': .5}, f)
        rail = Obj(id=801, group_id=801, route_id=1, start_s=20.0, end_s=62.0, lane=1, height_s=[20.0], height_m=[0.8], entry_s=22.0, entry_s_tolerance_m=2.0,
                   entry_lateral_tolerance_m=.55, entry_height_tolerance_m=.3, min_entry_speed_mps=9.0, speed_cap_mps=18.0)
        return segment([track(5, 170, main, gates=[166]), track(3, length, br, 'elevated', False, False)], coin(40), p['branch_rewards'],
                       connectors=[connector(0, 0, ins, 1, 0, [2, 3, 4], [0, 1, 2], True, 1), connector(1, 1, length, 0, out, [0, 1, 2], [2, 3, 4])],
                       previews=[Obj(connector=0, marker_s=8.0)], rails=[rail] if p['elevated_rail'] else [])
    if kind == 'ramp':                         # U03, M03: a jump ramp with a trick and a landing
        la = Obj(ramp=Obj(id=901, route_id=0, lanes=[1, 2, 3], start_s=38.0, lip_s=54.0, lip_height_m=3.2, launch_speed_mps=1.0), landing_id=902, landing_lanes=[1, 2, 3],
                 landing_start_s=54.0, landing_end_s=68.0, trick_offset_seconds=.05, group_id=900)
        return segment([track(5, 90, [(18, '..B..'), (80, 'O...O')], gates=[86])], coin(30), launches=[la])
    raise ValueError(kind)


MIDDLE = ['slalom', 'signs', 'mixed', 'scurve', 'gaps', 'trains', 'breather', 'shortcut', 'elevated', 'ramp']


def build(kinds, seed=0, name='gen', **params):
    """A whole course from a list of segment kinds; params override DEFAULT for every segment."""
    rng = random.Random(f'{name}:{seed}'); p = {**DEFAULT, **params}; base = shapes()
    lay = Obj(course_id=name, lane_width_m=base.lane_width_m, countdown_seconds=base.countdown_seconds, time_limit_seconds=base.time_limit_seconds,
              shape_keys=base.shape_keys, shapes=base.shapes, segment_ids=[make(k, rng, p) for k in kinds])
    c = assemble(lay, {}); c.kinds = list(kinds); return c


def layout(seed, metres=680, weights=None, sprint=True):
    """A random list of segment kinds of about that length, without the same kind twice in a row."""
    rng = random.Random(f'layout:{seed}'); w = {k: 1.0 for k in MIDDLE}; w.update(weights or {}); size = dict(shortcut=124, elevated=170, breather=60)
    out, L, last = ['start'], 60, None
    while L < metres - 110:
        opts = [k for k in MIDDLE if k != last and w[k] > 0]; k = rng.choices(opts, [w[x] for x in opts])[0]; out.append(k); L += size.get(k, 90); last = k
    return out + (['sprint'] if sprint else ['mixed'])


def random_track(seed, **params):
    """A varied course: the layout and its parameters both come from the seed."""
    rng = random.Random(f'params:{seed}')
    p = dict(gap=rng.uniform(14, 23), fill=rng.uniform(.35, .6), major=rng.choice([0, 0, .2, .4]), token_groups=rng.choice([0, 1, 2]),
             shortcut_cut=rng.uniform(4, 16), shortcut_hazard=rng.choice('BBMMG'), shortcut_fill=rng.uniform(.4, .9), elevated_cut=rng.uniform(0, 5)); p.update(params)
    c = build(layout(seed), seed, f'gen_{seed}', **p); c.params = p; return c


def metro(**change):
    """The Metro Madness course of phase 03, with optional changes to its final shortcut (F01)."""
    import copy
    seg = {k: copy.deepcopy(v) for k, v in game_segments().items()}; f = seg['F01']
    if 'cells' in change:
        f.tracks[1].row_cells = list(change['cells'])
    if 'extra' in change:                      # metres added to the shortcut, hazards spread to match
        t = f.tracks[1]; k = (t.length_m + change['extra']) / t.length_m; t.length_m += change['extra']; t.row_s = [s * k for s in t.row_s]
        for q in f.connectors:
            if q.from_route == 1:
                q.from_s = t.length_m
    if change.get('rewards'):
        new = [o for o in opportunities(f.tracks) if o.route_id == 1]
        for i, o in enumerate(new):
            o.id = o.group_id = 400 + i
        f.opportunities = list(f.opportunities) + new
    if change.get('tokens'):
        import random as _r
        rng = _r.Random('metro tokens')
        for k, s in seg.items():
            s.tokens = coins(rng, s.tracks[0].length_m, change['tokens'])
    return assemble(load('resources/maps/phase03_course.tres'), seg)
