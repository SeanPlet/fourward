"""The experiment loop that runs by itself: python3 -m lab.cycle [minutes]

Each round: measure the incumbent, see which targets it misses, propose a change to one to three settings,
race both on the same fresh seeds, and keep the change only if it wins again on four times as many new races.
The finished configuration is then measured once on validation tracks and seeds the loop never used.
Targets come from the design pack where it gives a number; the others are the lab's own and are marked."""
import json
import sys
import time
from .bench import *  # noqa: F401,F403
from .bench import HERE, IX, LOBBY, card, engine_id, np, rules_text, spec, stages

SPACE = {   # setting: (low, high, whole numbers only)
    'boost_multiplier': (1.10, 1.30, 0), 'boost_seconds': (1.0, 2.5, 0), 'overdrive_multiplier': (1.25, 1.5, 0), 'overdrive_seconds': (1.5, 3.0, 0), 'x_overdrive_keeps_combo': (0, 1, 1),
    'combo_multiplier_cap': (2, 5, 1), 'draft_flow_per_second': (2, 10, 1), 'minor_hit_speed_factor': (.4, .8, 0), 'perfect_dodge_flow': (8, 20, 1), 'perfect_slide_flow': (8, 20, 1)}
TODAY = {'boost_multiplier': 1.2, 'boost_seconds': 1.5, 'overdrive_multiplier': 1.25, 'overdrive_seconds': 1.8, 'x_overdrive_keeps_combo': 0, 'combo_multiplier_cap': 5, 'draft_flow_per_second': 3, 'minor_hit_speed_factor': .5, 'perfect_dodge_flow': 15, 'perfect_slide_flow': 15}
TARGETS = {   # measure: (low, high, size of a serious miss, where the target comes from)
    'skilled_over_safe': (.05, .12, .02, 'design pack'), 'saving_overdrive_s': (-.15, .15, .25, 'lab: saving up should be a choice'), 'photo_finish': (.45, 1, .1, 'lab'), 'late_lead_change': (.40, 1, .1, 'lab'),
    'runaway_win': (0, .05, .05, 'lab'), 'expert_beats_experienced': (.40, .80, .15, 'lab: skill shows, but not every time')}
PERFECT = dict(sigma=.001, lapse=0., confuse=0., form=0., variety=0., noise=0., pressure=0.)
SAFE = dict(skill_seek=0., boost_delay=1e6, trick=0., rail=0., powerstep=0.)


def measure(s, cfg, k, salt):
    """Every target measure for one configuration. The same salt gives the same tracks and players."""
    solo = s.solo_rules(); t = lambda e, n: s.run(e, n, None, solo, cfg, salt).races()
    c = card(s.run(LOBBY['even'], 60 * k, None, rules_text(), cfg, salt)); p = t([spec('optimiser', **PERFECT)] * 4, 30 * k)[:, :, IX['time']].mean(1); q = t([spec('expert', **SAFE)] * 4, 30 * k)[:, :, IX['time']].mean(1)
    o = t([spec('expert', save_od=1., boost_delay=.2)] + [spec('expert', save_od=0., boost_delay=.2)] * 3, 80 * k)[:, :, IX['time']]; x = t(['expert'] + ['experienced'] * 3, 80 * k)
    return dict(skilled_over_safe=mean_ci((q - p) / q), saving_overdrive_s=mean_ci(o[:, 1:].mean(1) - o[:, 0]), photo_finish=c['photo_finish'], late_lead_change=c['late_lead_change'], runaway_win=c['runaway_win'], expert_beats_experienced=mean_ci(x[:, 0, IX['place']] == 1))


def misses(m):
    return {k: max(0., lo - m[k]['mean'], m[k]['mean'] - hi) / d for k, (lo, hi, d, _) in TARGETS.items()}


def score(m):
    return sum(misses(m).values())


def propose(rng, cfg):
    new = dict(cfg)
    for k in rng.choice(list(SPACE), size=int(rng.integers(1, 4)), replace=False):
        lo, hi, whole = SPACE[k]; v = float(np.clip(cfg[k] + rng.normal(0, .25) * (hi - lo), lo, hi)); new[k] = (1 - int(cfg[k]) if (lo, hi) == (0, 1) else int(round(v))) if whole else round(v, 3)
    return new


def main(argv):
    minutes = float(argv[0]) if argv else 1.; a, b = stages(); rng = np.random.default_rng(7); cfg = dict(TODAY); log = []; t0 = time.time(); i = 0
    while time.time() - t0 < minutes * 60:
        i += 1; new = propose(rng, cfg)
        if new == cfg:
            continue
        m0, m1 = measure(a, cfg, 5, 10_000 + i), measure(a, new, 5, 10_000 + i); kept = False; note = 'no better'
        if score(m1) < score(m0) - .05:
            m0, m1 = measure(a, cfg, 20, 500_000 + i), measure(a, new, 20, 500_000 + i); kept = score(m1) < score(m0) - .05; note = 'kept' if kept else 'did not repeat'
        log.append(dict(round=i, change={k: [cfg[k], new[k]] for k in new if new[k] != cfg[k]}, before=round(score(m0), 3), after=round(score(m1), 3), result=note, problem=max(misses(m0), key=misses(m0).get)))
        if kept:
            cfg = new; print(i, log[-1], flush=True)
    now, end = measure(b, TODAY, 100, 1), measure(b, cfg, 100, 1)
    out = dict(today=dict(settings=TODAY, measures=now, score=score(now)), found=dict(settings=cfg, measures=end, score=score(end)))
    try:
        from .experiments_more import TUNED
        hand = {**TODAY, **{k: v for k, v in TUNED.items() if k in TODAY}}; h = measure(b, hand, 100, 1); out['hand_picked'] = dict(settings=hand, measures=h, score=score(h))
    except ImportError:
        pass
    (HERE / 'results/E22_cycle.json').write_text(json.dumps(dict(id='E22_cycle', title='The loop that runs by itself', question='Which speed and FLOW settings meet the targets, found without a person choosing?', engine=engine_id(), races=a.races + b.races, seconds=round(time.time() - t0, 1), targets={k: v[:2] + v[3:] for k, v in TARGETS.items()}, log=log, runs=dict(explore=dict(data={}), validate=dict(data=out))), indent=1, default=float))
    print(len(log), 'rounds', sum(l['result'] == 'kept' for l in log), 'kept'); print(json.dumps({k: (round(v['score'], 2), {q: round(w['mean'], 3) for q, w in v['measures'].items()}) for k, v in out.items()}, indent=0)); print(cfg)


if __name__ == '__main__':
    main(sys.argv[1:])
