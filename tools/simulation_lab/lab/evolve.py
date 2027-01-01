"""Evolutionary search over a player's decisions: python3 -m lab.evolve [minutes]

Only choices evolve (what to value, when to boost, where to aim, how far to plan). Timing spread,
reaction and lapses stay fixed at a skill tier's level, so a champion is a better thinker and never a
faster machine. Training uses training tracks; the verdict uses tracks and seeds it has never met."""
import json
import sys
import time
from .bench import *  # noqa: F401,F403
from .bench import ARCH, HERE, IX, np, stages, spec

GENES = dict(depth=(1, 4), skill_seek=(0, 3), risk_weight=(0, 3), optimism=(.5, 1.5), route_seek=(-1, 1), boost_delay=(0, 2), save_od=(0, 1), powerstep=(0, 1), draft_like=(0, .2), slide_aim=(.05, .3), dodge_aim=(.11, .35), token_like=(0, 4), noise=(.0, .05), trick=(0, 1), rail=(0, 1))


def evolve(tier, s, seconds, log, size=24):
    rng = np.random.default_rng(5); keys = list(GENES); lo, hi = np.array([GENES[k] for k in keys]).T; base = ARCH[tier]; x0 = np.array([base.get(k, 1.0) for k in keys]); mean = (x0 - lo) / (hi - lo); sd = np.full(len(keys), .22); t0 = time.time(); gen = 0
    make = lambda u: spec({**base, **{k: float(v) for k, v in zip(keys, lo + np.clip(u, 0, 1) * (hi - lo))}})
    while time.time() - t0 < seconds:
        pop = np.clip(mean + sd * rng.standard_normal((size, len(keys))), 0, 1); pop[0] = np.clip(mean, 0, 1); S = [make(u) for u in pop] + [spec(tier)]
        L = [[i, size, size, size] for i in range(size) for _ in range(40)]
        one = s_batch(s, S, L, gen, size)            # every candidate meets the same 40 races, so luck cancels in the ranking
        o = np.argsort(-one)[:size // 4]; w = np.log(size // 4 + .5) - np.log(np.arange(1, size // 4 + 1)); w /= w.sum(); new = (w[:, None] * pop[o]).sum(0); var = (w[:, None] * (pop[o] - mean) ** 2).sum(0); mean = new; sd = np.clip(np.sqrt(.7 * sd ** 2 + .3 * var), .03, .3); gen += 1
        log.append(dict(tier=tier, generation=gen, best=float(one.max()), mean=float(one.mean()), centre=float(one[0])))
    return {k: round(float(v), 4) for k, v in zip(keys, lo + np.clip(mean, 0, 1) * (hi - lo))}


def s_batch(s, S, L, gen, size):
    """Seconds by which each candidate beats its three rivals, averaged over shared races."""
    per = len(L) // size; out = np.empty(size)
    for i in range(size):
        r = batch(s.all, S, L[i * per:(i + 1) * per], s.solo_rules(), None, s.seed + 9000 + gen); s.races += len(r) // 4; t = r.races()[:, :, IX['time']]; out[i] = (t[:, 1:].mean(1) - t[:, 0]).mean()
    return out


def main(argv):
    minutes = float(argv[0]) if argv else 1.0; a, b = stages(); log = []; out = {}; t0 = time.time()
    for tier in ('casual', 'experienced', 'expert'):
        g = evolve(tier, a, minutes * 20, log); new = spec({**ARCH[tier], **g}); d = dict(genes=g, before={k: ARCH[tier].get(k, 1.0) for k in g})
        for st in (a, b):
            r = st.run([new, tier, tier, tier], 1500, None, st.solo_rules()).races(); t = r[:, :, IX['time']]; d[st.name] = dict(win=mean_ci(r[:, 0, IX['place']] == 1), lead=mean_ci(t[:, 1:].mean(1) - t[:, 0]))
        out[tier] = d; print(tier, g, fmt(d['validate']['win']), fmt(d['validate']['lead']))
    (HERE / 'results/E16_evolution.json').write_text(json.dumps(dict(id='E16_evolution', title='Evolved decision making', question='How much can better decisions alone win, and what do they look like?', engine=engine_id(), races=a.races + b.races, seconds=round(time.time() - t0, 1), log=log, runs=dict(explore=dict(data={k: v for k, v in out.items()}), validate=dict(data=out))), indent=1))


if __name__ == '__main__':
    main(sys.argv[1:])
