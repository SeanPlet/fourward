"""The experiment bench: fixed track sets, lobbies, score card, and the explore / validate discipline.

Every experiment function gets a Stage and returns plain data. The bench runs it twice: on the
exploration seeds and tracks, and on validation seeds and tracks it has never seen. A claim is
'confirmed' only when both runs give an interval on the same side of zero."""
import json
import time
from .engine import *  # noqa: F401,F403
from .engine import engine_source_id, HERE, IX, np, add_course, batch, rules_text, spec
from .course import compile_course
from .stats import *  # noqa: F401,F403
from .tracks import metro, random_track

LOBBY = {
    'even': ['experienced'] * 4,
    'mixed': ['beginner', 'casual', 'experienced', 'expert'],
    'close': ['casual', 'casual', 'experienced', 'experienced'],
    'styles': ['aggressive', 'defensive', 'risk_taker', 'strategist'],
}
OVERHEAD = dict(countdown=3.0, loading=5.0, results=5.0, draft=12.0)   # seconds round a race; loading and draft are assumptions


class Stage:
    def __init__(self, name, seed, tracks, scale=1.0):
        self.name, self.seed, self.scale = name, seed, scale
        self.metro = add_course(compile_course(metro(), 'metro')); self.metro_tokens = add_course(compile_course(metro(tokens=1), 'metro_tokens'))
        self.tracks = [add_course(compile_course(random_track(s))) for s in tracks]; self.seeds = list(tracks); self.all = [self.metro_tokens] + self.tracks; self.races = 0

    def n(self, x):
        return max(50, int(x * self.scale))

    def run(self, entrants, matches, courses=None, rules=None, tun=None, salt=0, **kw):
        """entrants: four specs or archetype names (one line-up repeated), run for `matches` championships."""
        S = [e if isinstance(e, list) else spec(e) for e in entrants]
        r = batch(courses or self.all, S, [list(range(len(S)))] * matches, rules or rules_text(**kw), tun, self.seed + salt); self.races += len(r) // len(S); return r

    def solo_rules(self, **kw):
        return rules_text(**{**dict(fixed_races=1, pool='none'), **kw})


def stages(scale=1.0):
    return [Stage('explore', 11_000_000, range(0, 24), scale), Stage('validate', 519_000_000, range(9000, 9024), scale)]


def match_minutes(rows, n=4, o=OVERHEAD):
    """Minutes of each championship: runs, 12 s finish grace, and the screens between races."""
    R = rows.races(n); t = R[:, :, IX['time']]; run = np.minimum(t.max(1), t.min(1) + 12); m = R[:, 0, IX['match']].astype(int); k = np.bincount(m)
    return (np.bincount(m, run) + k * (o['countdown'] + o['loading'] + o['results']) + (k - 1) * o['draft']) / 60


def hopeless(rows, n=4):
    """Share of player-races (from race 2) started with under 5% chance of the championship, where the
    chance is counted from this very batch by points still needed by the player and by the best rival."""
    R = rows.races(n); b = R[:, :, IX['total_before']]; best = np.stack([np.delete(b, i, 1).max(1) for i in range(n)], 1); later = R[:, 0, IX['race']] > 0
    key = (b * 100 + best)[later].round().astype(int).ravel(); won = (R[:, :, IX['matchplace']] == 1)[later].ravel(); k, inv, cnt = np.unique(key, return_inverse=True, return_counts=True)
    p = np.bincount(inv, won) / cnt; return ((p[inv] < .05).reshape(-1, n)).mean(1), R[later][:, 0, IX['match']].astype(int)


def card(rows, n=4):
    """The score card of a batch: measurable proxies, each a mean with a 95% interval over matches."""
    out = {}; R = rows.races(n); m = R[:, 0, IX['match']].astype(int); K = np.bincount(m)
    per = lambda v: mean_ci(np.bincount(m, np.asarray(v, float)) / K)
    c = lambda k: R[:, :, IX[k]]; place, t = c('place'), c('time')
    out['races_per_match'] = mean_ci(K); out['minutes'] = mean_ci(match_minutes(rows, n))
    out['race_seconds'] = per(t.min(1)); out['field_seconds'] = per(t.max(1) - t.min(1)); out['margin_1_2'] = per(c('margin12')[:, 0]) if n > 1 else None
    out['photo_finish'] = per(c('margin12')[:, 0] < .25); out['runaway_win'] = per(c('margin12')[:, 0] > 1.5)
    out['lead_changes'] = per(c('leadch')[:, 0]); out['late_lead_change'] = per(c('latelead')[:, 0] > 0); out['rank_changes'] = per(c('rankch')[:, 0])
    w = place == 1; out['winner_from_back_at_half'] = per((c('p50') * w).sum(1) >= 3) if n >= 3 else None; out['leader_at_half_wins'] = per((c('p50') * w).sum(1) == 1)
    out['alone_share'] = per(c('alone').mean(1)); out['near_share'] = per(c('near').mean(1)); out['hits_per_racer'] = per((c('minor') + c('major') + c('falls')).mean(1))
    out['attacked_per_racer'] = per(c('disrupted').mean(1)); out['hit_twice_plus'] = per((c('disrupted') >= 2).mean(1)); out['leader_hit_late'] = per((c('latehit') * (c('p75') == 1)).sum(1) > 0)
    f = rows.finals(); F = f.a.reshape(-1, n, len(COL)); tot = F[:, :, IX['total']]; fm = F[:, 0, IX['match']].astype(int); s = np.sort(tot, 1)
    out['final_points_gap'] = mean_ci(s[:, -1] - s[:, -2]); champ = F[:, :, IX['matchplace']] == 1
    gap = (c('total_before').max(1, keepdims=True) - c('total_before')); wp = (c('matchplace') == 1); cb = np.zeros(len(K)); np.maximum.at(cb, m, (gap * wp).max(1)); out['champion_trailed_by_3'] = mean_ci(cb >= 3)
    alive = (F[:, :, IX['total_before']] + 3 >= tot.max(1, keepdims=True)).sum(1); out['contenders_last_race'] = mean_ci(alive)
    h, hm = hopeless(rows, n)
    if len(hm):
        k = np.bincount(hm, minlength=len(K)); ok = k > 0; out['hopeless_share'] = mean_ci((np.bincount(hm, h, len(K))[ok] / k[ok]))
    if n == 4:
        run = np.zeros((len(K), n)); cur = np.zeros((len(K), n))
        for r in range(int(R[:, 0, IX['race']].max()) + 1):
            x = R[:, 0, IX['race']] == r; mm = m[x]; l = place[x] == n; cur[mm] = np.where(l, cur[mm] + 1, 0); run[mm] = np.maximum(run[mm], cur[mm])
        out['last_three_in_a_row'] = mean_ci((run >= 3).any(1))
    return {k: v for k, v in out.items() if v}


def wins(rows, i, n=4, col='matchplace'):
    """Interval of entrant i's share of championships (or races, col='place')."""
    if col == 'matchplace':
        return mean_ci(rows.finals().a.reshape(-1, n, len(COL))[:, i, IX['matchplace']] == 1)
    R = rows.races(n); m = R[:, 0, IX['match']].astype(int); return mean_ci(np.bincount(m, R[:, i, IX['place']] == 1) / np.bincount(m))


engine_id = engine_source_id
REGISTRY = {}


def experiment(key, title, question):
    def deco(fn):
        REGISTRY[key] = (title, question, fn); return fn
    return deco


def agree(a, b):
    """Confirmed: both intervals lie on the same side of zero. Unclear otherwise."""
    return 'confirmed' if excludes_zero(a) and excludes_zero(b) and a['mean'] * b['mean'] > 0 else 'not confirmed'


def run_experiment(key, scale=1.0):
    title, question, fn = REGISTRY[key]; out = dict(id=key, title=title, question=question, engine=engine_id(), scale=scale, runs={}); t0 = time.time(); total = 0
    for s in stages(scale):
        out['runs'][s.name] = dict(seed=s.seed, track_seeds=[s.seeds[0], s.seeds[-1]], data=fn(s), races=s.races); total += s.races
    out['races'] = total; out['seconds'] = round(time.time() - t0, 1)
    p = HERE / f'results/{key}.json'; p.write_text(json.dumps(out, indent=1, default=float))
    with open(HERE / 'results/history.jsonl', 'a') as h:
        h.write(json.dumps(dict(id=key, title=title, engine=out['engine'], scale=scale, races=total, seconds=out['seconds'], when=time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime()))) + '\n')
    print(f'{key}: {total} races in {out["seconds"]} s'); return out
