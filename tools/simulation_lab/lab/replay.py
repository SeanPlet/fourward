"""Finds races worth watching and packs them for the 2D viewer: python3 -m lab.replay"""
import json
from .bench import *  # noqa: F401,F403
from .bench import CARD, CARDS, HERE, IX, np, add_course, batch, compile_course, rules_text, spec
from .engine import trace
from .experiments import PARTY
from .tracks import metro, random_track

NAMES = {c['index']: c['name'] for c in CARDS}


def pack_course(c):
    """What the viewer needs to draw a course: hazards, branches, rails, ramps, tokens."""
    w = c.lane_width_m
    return dict(finish=c.finish_s, lane=w, gates=list(c.checkpoints),
                routes=[dict(lanes=c.lane_count, len=c.route_length_m, rows=list(zip(c.row_s, c.row_cells)))] + [dict(lanes=r.lane_count, len=r.length_m, rows=list(zip(r.row_s, r.row_cells))) for r in c.routes],
                forks=[dict(route=q.to_route, s=q.from_s, lane=q.from_lanes[0], back=next(x.to_s for x in c.connectors if x.from_route == q.to_route and x.kind != 0)) for q in c.connectors if q.kind == 0],
                rails=[dict(route=r.route_id, lane=r.lane, a=r.start_s, b=r.end_s) for r in c.rails], ramps=[dict(a=l.ramp.start_s, b=l.ramp.lip_s, lanes=list(l.ramp.lanes)) for l in c.launches], tokens=[list(t) for t in c.tokens])


def pack(title, why, course_obj, cid, entrants, rules, seed, index, race, tun=None):
    S = [spec(e) if isinstance(e, str) else e for e in entrants['specs']]
    v, notes, rows = trace([cid], S, [0, 1, 2, 3], rules, tun, seed, index, race); q = rows.where(rows.race == race); v = v[::2]      # 5 pictures a second
    f = [dict(s=[round(float(x), 2) for x in v[:, i, 0]], y=[round(float(x), 2) for x in v[:, i, 1]], h=[round(float(x), 1) for x in v[:, i, 2]], r=[int(x) for x in v[:, i, 3]], p=[round(float(x), 1) for x in v[:, i, 4]], f=[int(x) for x in v[:, i, 5]],
              m=[round(float(x), 2) for x in v[:, i, 7]]) for i in range(4)]
    cards = [[NAMES[k] for k in range(64) if k in NAMES and int(q.cardmask[i]) >> k & 1] for i in range(4)]
    return dict(title=title, why=why, course=pack_course(course_obj), names=entrants['names'], cards=cards, racers=f, dt=.2, hits=[[int(n[0]) / 60 - 3, int(n[1]), int(n[2]), round(float(n[3]), 1), int(n[5])] for n in notes],
                result=[dict(place=int(q.place[i]), time=round(float(q.time[i]), 3), before=int(q.total_before[i]), after=int(q.total[i])) for i in range(4)], lead_changes=int(q.leadch[0]), seed=dict(seed=int(seed), match=int(index), race=int(race)))


def find(score, cid, specs, rules, seed, n=1500, tun=None):
    r = batch([cid], [spec(e) if isinstance(e, str) else e for e in specs], [[0, 1, 2, 3]] * n, rules, tun, seed); R = r.races(); k = int(np.argmax(score(R))); return int(R[k, 0, IX['match']]), int(R[k, 0, IX['race']])


def main():
    m = metro(tokens=1); mid = add_course(compile_course(m)); g = random_track(5010); gid = add_course(compile_course(g)); out = []
    friends = dict(names=['Beginner', 'Casual', 'Experienced', 'Expert'], specs=['beginner', 'casual', 'experienced', 'expert']); styles = dict(names=['Aggressive', 'Defensive', 'Risk-taker', 'Strategist'], specs=['aggressive', 'defensive', 'risk_taker', 'strategist']); R0 = rules_text()
    c = lambda R, k: R[:, :, IX[k]]
    a = find(lambda R: -(c(R, 'margin12')[:, 0]) - .02 * c(R, 'time').max(1) + .02 * c(R, 'leadch')[:, 0], mid, styles['specs'], R0, 900); out.append(pack('Photo finish', 'Four equal-ish styles on Metro Madness, picked for the smallest winning margin of 1,500 championships.', m, mid, styles, R0, 900, *a))
    a = find(lambda R: ((c(R, 'place') == 1) * c(R, 'worstgap')).sum(1) * ((c(R, 'place') == 1) * (c(R, 'p50') == 4)).any(1), mid, styles['specs'], R0, 901); out.append(pack('Last at half-way, first at the line', 'The winner was fourth at the half-way point and had been the furthest behind of any winner in the batch.', m, mid, styles, R0, 901, *a))
    a = (0, 2); out.append(pack('A typical mixed group', 'Not picked: match 0, race 3 of a beginner, a casual, an experienced player and an expert. Most mixed races look like this.', m, mid, friends, R0, 902, *a))
    P = rules_text(pool=PARTY, attack_from=2, opening=3); a = find(lambda R: c(R, 'disrupted').sum(1) + c(R, 'leadch')[:, 0] * .3, gid, styles['specs'], P, 903); out.append(pack('Everyone has an attack', 'The attack-card variant on a generated track: an opening card for all, and the lower places always see an attack.', g, gid, styles, P, 903, *a))
    (HERE / 'results/replays.json').write_text(json.dumps(out, separators=(',', ':'))); print(len(out), 'replays', (HERE / 'results/replays.json').stat().st_size // 1024, 'KB')
    for r in out:
        print(r['title'], [x['place'] for x in r['result']], [x['time'] for x in r['result']], 'lead changes', r['lead_changes'], r['seed'], r['cards'])


if __name__ == '__main__':
    main()
