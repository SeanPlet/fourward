"""ctypes binding of the C++ engine."""
import ctypes as C
import os
import subprocess
from pathlib import Path
import numpy as np
from .tres import load
HERE = Path(__file__).resolve().parents[1]
SO = HERE / 'engine/libfw.so'


def build(force=False):
    src = [p for p in (HERE / 'engine').iterdir() if p.suffix in ('.cpp', '.hpp')]
    if force or not SO.exists() or SO.stat().st_mtime < max(p.stat().st_mtime for p in src):
        tmp = SO.with_suffix(f'.{os.getpid()}.tmp')
        subprocess.run(['g++', '-std=c++17', '-O3', '-march=x86-64-v2', '-ffp-contract=off', '-shared', '-fPIC', '-pthread', '-o', str(tmp), str(HERE / 'engine/api.cpp')], check=True)
        os.replace(tmp, SO)


build()
lib = C.CDLL(str(SO))
lib.fw_error.restype = C.c_char_p


def check(x):
    if x < 0:
        raise RuntimeError(lib.fw_error().decode())
    return x


def game_tunables():
    """The tunables of the game's own resources, under the engine's names."""
    m, f, s = (load(p) for p in ('resources/movement/movement_config.tres', 'resources/flow/flow_config.tres', 'resources/movement/simulation_config.tres'))
    out = {k: v for k, v in m.items() if not k.startswith('_')}
    out['ticks_per_second'] = s.ticks_per_second
    for k, v in f.items():
        if k.startswith('_') or k == 'skill_log_capacity':
            continue
        if k == 'combo_tier_starts':
            assert list(v) == [i * v[1] for i in range(len(v))], 'combo tiers must be evenly spaced'
            out['combo_tier_step'] = v[1]
        elif k == 'powerstep_tier_multipliers':
            out.update({f'powerstep_mult_{i+1}': x for i, x in enumerate(v)})
        elif k == 'powerstep_tier_seconds':
            out.update({f'powerstep_sec_{i+1}': x for i, x in enumerate(v)})
        elif k == 'powerstep_flow_only_cashout_flow':
            out.update({f'powerstep_cash_{i+1}': x for i, x in enumerate(v)})
        else:
            out[k] = v
    return out


def tun_text(over=None):
    t = game_tunables()
    t.update(over or {})
    return ' '.join(f'{k} {float(v)!r}' for k, v in t.items()).encode()


def add_course(text, tps=60):
    return check(lib.fw_course(text.encode(), tps))


PLAY = ('finished finish_tick finish_fraction seconds granted spent boosts overdrives mini_turbos cashouts skids dodges slides tricks landings '
        'powersteps multiplier_ticks minor major falls draft_flow vmax meter_end max_combo place grinds transitions penalties rank_changes s').split()


def play(course, scripts, over=None, tps=60, countdown=3.0, trace_every=0, first_slot=0):
    """scripts: resources of class RaceInputScript, or None, one per slot."""
    t = dict(over or {}); t['ticks_per_second'] = tps
    start = round(countdown * tps); n = len(scripts); ticks = start + 130 * tps
    pr, he = np.zeros((ticks, n), np.int32), np.zeros((ticks, n), np.int32)
    half = lambda x: int(np.floor(x + 0.5))
    for i, q in enumerate(scripts):
        if q is None:
            continue
        for s, b in zip(q.times_seconds, q.pressed):
            pr[start + half(s * tps), i] |= b
        for a, z, b in zip(q.hold_from_seconds or [], q.hold_until_seconds or [], q.hold_bits or []):
            a, z = start + half(a * tps), start + half(z * tps)
            pr[a, i] |= b; he[a:z, i] |= b
    out = np.zeros((n, len(PLAY))); tr = np.zeros((ticks // trace_every + 1, n, 6)) if trace_every else None
    ran = check(lib.fw_play(course, tun_text(t), n, ticks, pr.ctypes.data_as(C.c_void_p), he.ctypes.data_as(C.c_void_p), out.ctypes.data_as(C.c_void_p), len(PLAY),
                            tr.ctypes.data_as(C.c_void_p) if tr is not None else None, trace_every, first_slot))
    res = [dict(zip(PLAY, row)) for row in out]
    return (res, ran, tr) if trace_every else (res, ran)


# ---- batches -------------------------------------------------------------------------------
import json  # noqa: E402
lib.fw_mind_names.restype = C.c_char_p
lib.fw_batch.restype = C.c_long
lib.fw_trace_rows.restype = C.c_long
MIND = lib.fw_mind_names().decode().split()
SPEC_EXTRA = dict(one_way=0., jitter=0., loss=0., buffer=0., honour=0., net_mode=0., drop_at=-1., afk_at=-1., afk_until=-1., takeover=0.,
                  companion=0., companion_strength=1., sandbag_races=0., scale=1., preset=0.)
assert lib.fw_spec_n() == len(MIND) + len(SPEC_EXTRA)
MIND_DEFAULT = dict(bias=0., pressure=.1, variety=.12, form=.08, speed_scale=1., jitter_style=0., sandbag=0., token_like=1., short_seek=0.)
ARCH = {k: v for k, v in json.loads((HERE / 'configs/archetypes.json').read_text()).items() if not k.startswith('_')}
CARDS = json.loads((HERE / 'configs/cards.json').read_text())['cards']
CARD = {c['id']: c['index'] for c in CARDS}
COL = ('match race course slot arch place fin time gap points total total_before cards minor major falls dodge slide grant spent boosts overdrives turbos '
       'draftflow tokens attacks atthit disrupted disticks leadshare passes passed leadch rankch latelead p25 p50 p75 worstgap meangap near alone branch '
       'grinds mult actives maxcombo margin12 spread latehit matchplace matchraces cardmask shielded activecard drafted lost').split()
assert lib.fw_cols() == len(COL)
IX = {k: i for i, k in enumerate(COL)}
CORES = os.cpu_count() or 1


def spec(arch, **over):
    """One kind of entrant: an archetype by name or values, plus overrides of any mind or extra value."""
    a = dict(MIND_DEFAULT); a.update(ARCH[arch] if isinstance(arch, str) else arch); e = dict(SPEC_EXTRA)
    for k, v in over.items():
        if k == 'preset':
            v = float(sum(1 << CARD[c] for c in v)) if not isinstance(v, (int, float)) else v
        (a if k in MIND else e)[k] = v
        assert k in MIND or k in SPEC_EXTRA, k
    return [float(a[k]) for k in MIND] + [float(e[k]) for k in SPEC_EXTRA]


RARITY = {'common': 0, 'rare': 1, 'epic': 2, 'legendary': 3}
PACK_ODDS = [[0, 0, 0, 0], [75, 21, 4, 0], [60, 29, 10, 1], [48, 32, 17, 3]]
STYLE_BONUS = {0: {}, 1: {'speed': .5, 'flow': .5}, 2: {'attack': .9}, 3: {'defence': .7}}


def load_ratings():
    p = HERE / 'configs/card_ratings.json'
    return json.loads(p.read_text())['ratings'] if p.exists() else {}


def rules_text(target=10, fixed_races=0, max_races=40, points=(3, 2, 1, 0), offers=(0, 2, 3, 4), odds=None, draft_by=0, last_mult=1., start_by=1,
               pool='first', ratings=None, ban=(), opening=0, attack_from=9, tiers=None):
    """pool: 'first' (the 15 starred cards), 'all' (every simulated pack card), 'none', or a list of ids. tiers: {card id: rarity} to override."""
    L = [f'target {target}', f'fixed_races {fixed_races}', f'max_races {max_races}', 'points ' + ' '.join(map(str, points)),
         'offers ' + ' '.join(map(str, offers)), f'draft_by {2 if pool == "none" else draft_by}', f'last_mult {last_mult}', f'start_by {start_by}', f'opening {opening}', f'attack_from {attack_from}']
    L += [f'rarity {i} ' + ' '.join(map(str, r)) for i, r in enumerate(odds or PACK_ODDS)]
    rate = load_ratings() if ratings is None else ratings
    for c in CARDS:
        use = (c['first_pool'] if pool == 'first' else c['simulated'] and not c['proposal'] if pool == 'all' else False if pool == 'none' else c['id'] in pool) and c['id'] not in ban
        base = rate.get(c['id'], 0.3 * RARITY[c['rarity']]); rar = RARITY[(tiers or {}).get(c['id'], c['rarity'])]
        L.append(f"card {c['index']} {rar} {c['max_stack']} {int(c['type'] == 'active')} {int(use)} {int(c['category'] == 'attack')} " + ' '.join(str(base + STYLE_BONUS[s].get(c['category'], 0)) for s in range(4)))
    return '\n'.join(L).encode()


class Rows:
    """The rows of a batch: one per racer and race, columns by name."""
    def __init__(self, a):
        self.a = a

    def __getattr__(self, k):
        if k in IX:
            return self.a[:, IX[k]]
        raise AttributeError(k)

    def __len__(self):
        return len(self.a)

    def where(self, m):
        return Rows(self.a[m])

    def races(self, n=4):
        return self.a.reshape(-1, n, len(COL))

    def finals(self):
        """The last race of each match: one row per racer, with the final total and match place."""
        return self.where(self.race == self.matchraces - 1)


def batch(courses, specs, lineups, rules=b'', tun=None, seed=1, threads=None):
    """Runs len(lineups) championships. The same seed and lineups give the same tracks, skills and
    draft offers under every rule set, so variants can be compared pair by pair."""
    S = np.array(specs, float); L = np.array(lineups, np.int32); c = np.array(courses, np.int32)
    n = check(lib.fw_batch(c.ctypes.data_as(C.c_void_p), len(c), tun_text(tun), rules or rules_text(), S.ctypes.data_as(C.c_void_p), L.ctypes.data_as(C.c_void_p),
                           L.shape[1], L.shape[0], C.c_ulonglong(seed), threads or CORES))
    out = np.empty((n, len(COL))); lib.fw_take(out.ctypes.data_as(C.c_void_p)); return Rows(out)


def trace(courses, specs, lineup, rules=b'', tun=None, seed=1, index=0, race=0):
    S = np.array(specs, float); L = np.array(lineup, np.int32); c = np.array(courses, np.int32); n = len(L)
    f = check(lib.fw_trace(c.ctypes.data_as(C.c_void_p), len(c), tun_text(tun), rules or rules_text(), S.ctypes.data_as(C.c_void_p), L.ctypes.data_as(C.c_void_p), n, C.c_ulonglong(seed), index, race))
    v = np.empty((f, n, 9)); k = np.empty((max(1, lib.fw_trace_notes()), 6)); rows = np.empty((lib.fw_trace_rows(), len(COL)))
    m = lib.fw_trace_notes(); lib.fw_trace_take(v.ctypes.data_as(C.c_void_p), k.ctypes.data_as(C.c_void_p)); lib.fw_take(rows.ctypes.data_as(C.c_void_p))
    return v, k[:m], Rows(rows)


def engine_source_id():
    """Fingerprint of everything a result depends on besides the experiment itself."""
    import hashlib
    h = hashlib.sha256()
    for p in sorted((HERE / 'engine').glob('*.[hc]pp')) + [HERE / 'configs/archetypes.json', HERE / 'configs/cards.json', HERE / 'configs/card_ratings.json']:
        h.update(p.read_bytes() if p.exists() else b'')
    return h.hexdigest()[:12]
