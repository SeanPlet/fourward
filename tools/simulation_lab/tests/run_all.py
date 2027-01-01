"""Lab self-tests: python3 tests/run_all.py. Exit code 1 on any failure."""
import pathlib
import sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
from lab.engine import *  # noqa
from lab.course import compile_course, load_game_course
from lab.tracks import MIDDLE, build, metro, random_track
fails = 0


def check_that(ok, what, note=''):
    global fails
    fails += not ok; print('ok  ' if ok else 'FAIL', what, note)


names = list(ARCH); S = [spec(a) for a in names]; rng = np.random.default_rng(1)
T = [add_course(compile_course(random_track(s))) for s in range(12)]; M = add_course(compile_course(metro()))
check_that(compile_course(metro(), 'm') == compile_course(load_game_course('metro_phase03'), 'm'), 'metro() without changes is the game course')
L = [list(map(int, rng.permutation(10)[:4])) for _ in range(200)]
a = batch(T, S, L, seed=3, threads=1); b = batch(T, S, L, seed=3, threads=4); c = batch(T, S, L, seed=4)
check_that(np.array_equal(a.a, b.a), 'same seed, any thread count: same rows'); check_that(not np.array_equal(a.a[:400], c.a[:400]), 'another seed: other rows')
R = a.races(); p = R[:, :, IX['place']]; check_that((np.sort(p, 1) == [1, 2, 3, 4]).all(), 'places are 1 to 4 in every race')
check_that((R[:, :, IX['points']] == 4 - p).all(), 'points are 3, 2, 1, 0'); t = R[:, :, IX['time']]; o = np.take_along_axis(t, np.argsort(p, 1), 1)
check_that((np.diff(o, axis=1) >= 0).all(), 'finish times follow the places'); f = a.finals(); tot = f.total.reshape(-1, 4)
check_that((tot.max(1) >= 10).all() and (f.total_before.reshape(-1, 4).max(1) < 10).all(), 'a championship ends with the race that reaches 10, never later')
last = R[:-1][R[1:, 0, IX['race']] > 0]; nxt = R[1:][R[1:, 0, IX['race']] > 0]
check_that((nxt[:, :, IX['drafted']][last[:, :, IX['place']] == 1] == 0).all(), 'the winner of a race drafts nothing')
check_that(((nxt[:, :, IX['drafted']] > 0)[last[:, :, IX['place']] > 1]).mean() > .999, 'everyone else gets a card')
ones = batch(T, S, [[2] * 4] * 1500, rules_text(fixed_races=1, pool='none'), seed=8); share = [(ones.place[ones.slot == k] == 1).mean() for k in range(4)]
check_that(max(abs(x - .25) for x in share) < .05, 'start slots are close to fair for equal players', ' '.join(f'{x:.3f}' for x in share))
ix = [(ones.races()[:, k, IX['place']] == 1).mean() for k in range(4)]; check_that(max(abs(x - .25) for x in ix) < .04, 'entrant order gives no edge', ' '.join(f'{x:.3f}' for x in ix))
v, k, r = trace([M], S, [3, 9, 2, 6], rules_text(fixed_races=1, pool='none'), seed=2); full = batch([M], S, [[3, 9, 2, 6]], rules_text(fixed_races=1, pool='none'), seed=2)
check_that(np.array_equal(r.a, full.a), 'a replay is the race the batch ran'); dv = np.diff(v[:, :, 4], axis=0) * 10; run = dv[20:][v[21:, :, 4] < 680 - 2]
tun = game_tunables(); cap = tun['speed_cap_mps'] if 'speed_cap_mps' in tun else 18.0; check_that(run.max() <= cap * 1.35, 'no player outruns the speed cap (branch mapping allowed for)', f'{run.max():.1f} m/s')
for seed in range(40):
    q = random_track(1000 + seed)
    for cells in [q.row_cells] + [x.row_cells for x in q.routes]:
        if not all('.' in c for c in cells):
            check_that(False, 'every row leaves an empty lane', str(seed))
safe = spec('optimiser', sigma=.001, lapse=0, confuse=0, form=0, variety=0, noise=0, pressure=0); G = [add_course(compile_course(random_track(s))) for s in range(2000, 2120)]
q = batch(G, [safe], [[0]] * 1200, rules_text(fixed_races=1, pool='none'), seed=5)
check_that(q.fin.all() and q.falls.sum() == 0, 'a near-perfect pilot finishes 120 generated tracks without a fall', f'minor/race {q.minor.mean():.3f} major/race {q.major.mean():.3f}')
# attacks: bounded, warned, immune
bomb = spec('aggressive', preset=['sticky_bomb', 'ram', 'shockwave', 'time_thief']); h = batch(T, [bomb], [[0] * 4] * 800, rules_text(fixed_races=1, pool='none'), seed=6)
check_that(h.disrupted.max() * 0.7 * 60 >= h.disticks.max() and h.disrupted.mean() > 0, 'disruption is bounded per hit', f'{h.disrupted.mean():.2f} hits/race, {h.disticks.mean()/60:.2f} s slowed')
for act, seen in (('sticky_bomb', 'attacks'), ('banana_trail', 'attacks'), ('oil_slick', 'attacks'), ('emp', 'actives'), ('ghost_runner', 'actives'), ('air_dash', 'actives'), ('giant_mode', 'actives'), ('turbo_wings', 'actives')):
    rival = spec('experienced', preset=['sticky_bomb']); u = batch(T, [spec('experienced', preset=[act]), rival], [[0, 1, 1, 1]] * 200, rules_text(fixed_races=1, pool='none'), seed=6); q = getattr(u.where(u.arch == 0), seen).mean()
    check_that(q > .1, f'{act} is used in play', f'{q:.2f} a race')
off = batch(T, S, L, seed=3, tun={'x_rubber_max_bonus': 0.0}); check_that(np.array_equal(off.a, a.a), 'catch-up switched off changes nothing')
on = batch(T, S, L, seed=3, tun={'x_rubber_max_bonus': 0.05}); check_that(on.spread.mean() < a.spread.mean(), 'a rubber band closes the field', f'{a.spread.mean():.1f} m to {on.spread.mean():.1f} m')
afk = batch([M], [spec('expert'), spec('expert', afk_at=0., afk_until=999.)], [[0, 0, 0, 1]] * 200, rules_text(fixed_races=1, pool='none'), seed=5); w = afk.where(afk.arch == 1)
check_that(w.place.mean() > 3.5, 'a player away from the keyboard comes last', f'finishes {w.fin.mean():.2f}, {w.time.mean():.1f} s')
lag = batch([M], [spec('expert'), spec('expert', one_way=.1, net_mode=1.)], [[0, 0, 1, 1]] * 600, rules_text(fixed_races=1, pool='none'), seed=5); check_that(lag.time[lag.arch == 1].mean() > lag.time[lag.arch == 0].mean(), 'unhandled latency costs time')
for c in MIDDLE:
    compile_course(build(['start', c, 'sprint'], 1))
print('FAILED' if fails else 'ALL PASSED', fails); sys.exit(bool(fails))
