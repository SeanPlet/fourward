"""Tracks, routes, formats, network, companion, exploits, AI and the combined recommendation."""
import itertools
from .bench import *  # noqa: F401,F403
from .bench import COL, IX, LOBBY, card, experiment, wins
from .experiments import CATCHUP
from .tracks import MIDDLE, build, random_track

WIN = lambda r, n=4: r.finals().a.reshape(-1, n, len(COL))[:, :, IX['matchplace']] == 1
SAFE = ('beginner', 'casual', 'experienced', 'expert')


def courses(builder, seeds):
    return [add_course(compile_course(builder(x))) for x in seeds]


def race_card(r, n=4):
    """The race-level part of the score card plus the skill gap of a casual/expert lobby."""
    c = card(r, n); R = r.races(n); t = R[:, :, IX['time']]; out = {k: c[k] for k in ('race_seconds', 'field_seconds', 'margin_1_2', 'photo_finish', 'lead_changes', 'late_lead_change', 'rank_changes', 'leader_at_half_wins', 'alone_share', 'hits_per_racer')}
    for k in ('minor', 'major', 'falls', 'grant', 'boosts', 'dodge', 'slide'):
        out[k] = mean_ci(R[:, :, IX[k]].mean(1))
    return out


@experiment('E05_tracks', 'What each kind of section does', 'Which sections separate skill, which make lead changes, and which only hurt?')
def e05(s):
    out = {}; seeds = [s.seeds[0] + 300 + i for i in range(8)]; n = s.n(600)
    for k in MIDDLE + ['varied']:
        cs = courses(lambda x: random_track(x, shortcut_hazard='M') if k == 'varied' else build(['start'] + [k] * (4 if k in ('shortcut', 'elevated') else 6) + ['sprint'], x, f'only_{k}'), seeds)
        a = s.run(['casual', 'casual', 'expert', 'expert'], n, cs, s.solo_rules()); R = a.races(); t = R[:, :, IX['time']]; gap = (t[:, :2].mean(1) - t[:, 2:].mean(1)) / t[:, :2].mean(1)
        e = race_card(s.run(['experienced'] * 4, n, cs, s.solo_rules())); e['skill_gap'] = mean_ci(gap); e['casual_wins'] = mean_ci((R[:, :2, IX['place']] == 1).any(1)); out[k] = e
    return out


@experiment('E06_dials', 'Track dials', 'How do spacing, density, crash weight and tokens change a race?')
def e06(s):
    out = {}; seeds = [s.seeds[0] + 400 + i for i in range(10)]; n = s.n(500)
    for name, vals in dict(gap=(12, 15, 18, 21, 25), fill=(.25, .4, .55, .7), major=(0, .25, .5, 1.0), token_groups=(0, 1, 2, 4)).items():
        d = {}
        for v in vals:
            cs = courses(lambda x: random_track(x, **{'gap': 18, 'fill': .45, 'major': 0, 'token_groups': 1, 'shortcut_hazard': 'M', name: v}), seeds)
            a = s.run(['casual', 'casual', 'expert', 'expert'], n, cs, s.solo_rules()); R = a.races(); t = R[:, :, IX['time']]
            e = race_card(s.run(['experienced'] * 4, n, cs, s.solo_rules())); e['skill_gap'] = mean_ci((t[:, :2].mean(1) - t[:, 2:].mean(1)) / t[:, :2].mean(1)); e['casual_wins'] = mean_ci((R[:, :2, IX['place']] == 1).any(1)); d[str(v)] = e
        out[name] = d
    return out


F01 = {   # the last shortcut of Metro Madness and ways to change it
    'as_built': {}, 'major_first': dict(cells=['M.', '.B', 'G.']), 'major_all': dict(cells=['M.', '.M', 'M.']), 'longer_6m': dict(extra=6.0), 'longer_8m': dict(extra=8.0), 'longer_10m': dict(extra=10.0),
    'major_longer_6m': dict(cells=['M.', '.M', 'M.'], extra=6.0), 'major_longer_8m': dict(cells=['M.', '.M', 'M.'], extra=8.0), 'longer_10m_rewards': dict(extra=10.0, rewards=True),
    'major_longer_10m_rewards': dict(cells=['M.', '.M', 'M.'], extra=10.0, rewards=True), 'major_longer_8m_rewards': dict(cells=['M.', '.M', 'M.'], extra=8.0, rewards=True),
}


@experiment('E07_shortcut', 'The Metro Madness shortcut', 'Is the last shortcut a decision, or simply the right answer, and what would fix it?')
def e07(s):
    out = {}; n = s.n(700)
    for name, ch in F01.items():
        cs = [add_course(compile_course(metro(**ch)))]; d = {}
        for tier in ('beginner', 'casual', 'experienced', 'expert', 'risk_taker'):
            a = s.run([tier] * 4, n, cs, s.solo_rules()); take = s.run([spec(tier, short_seek=50.)] * 4, n, cs, s.solo_rules()); skip = s.run([spec(tier, short_seek=-50.)] * 4, n, cs, s.solo_rules())
            ta, sk = take.races()[:, :, IX['time']].mean(1), skip.races()[:, :, IX['time']].mean(1); T, K = take.time, skip.time
            both = np.sort(take.races()[:, :, IX['time']] - skip.races()[:, :, IX['time']], axis=None); free = a.branch.mean() - skip.branch.mean(); forced = take.branch.mean() - skip.branch.mean()
            d[tier] = dict(gain=mean_ci(sk - ta), worse_off=mean_ci((take.time > skip.time)), worst_tenth=float(np.quantile(both, .9)), take_rate=float(free / forced), falls=float(take.falls.mean() - skip.falls.mean()), major=float(take.major.mean() - skip.major.mean()), minor=float(take.minor.mean() - skip.minor.mean()))
        out[name] = d
    return out


@experiment('E08_formats', 'Match formats', 'First to 5, 10, 15 or 20, fixed races, other points, fewer players: what does each feel like?')
def e08(s):
    out = {}; n = s.n(1000)
    F = {'first_to_5': dict(target=5), 'first_to_10': {}, 'first_to_15': dict(target=15), 'first_to_20': dict(target=20), 'fixed_3': dict(fixed_races=3), 'fixed_5': dict(fixed_races=5), 'fixed_7': dict(fixed_races=7),
         'points_5310': dict(points=(5, 3, 1, 0), target=16), 'points_4210': dict(points=(4, 2, 1, 0), target=12), 'points_2110': dict(points=(2, 1, 1, 0), target=7), 'winner_only': dict(points=(1, 0, 0, 0), target=3), 'finale_double': dict(last_mult=2.0)}
    for lob in ('even', 'close', 'mixed', 'styles'):
        d = {}
        for k, ru in F.items():
            r = s.run(LOBBY[lob], n, None, rules_text(**ru)); c = card(r); c['win_by_seat'] = [wins(r, i) for i in range(4)]; w = WIN(r); f = r.finals().total.reshape(-1, 4); c['tie_for_first'] = mean_ci((f == f.max(1, keepdims=True)).sum(1) > 1); d[k] = c
        out[lob] = d
    P = {}
    for m, pts, off in ((2, (3, 2, 1, 0), (0, 2, 3, 4)), (2, (3, 1, 0, 0), (0, 3, 3, 4)), (3, (3, 2, 1, 0), (0, 2, 3, 4)), (3, (3, 1, 0, 0), (0, 2, 4, 4)), (4, (3, 2, 1, 0), (0, 2, 3, 4))):
        r = s.run(['experienced'] * m, n, None, rules_text(points=pts, offers=off)); c = card(r, m); f = r.finals().total.reshape(-1, m); c['tie_for_first'] = mean_ci((f == f.max(1, keepdims=True)).sum(1) > 1); c['last_race_ties'] = None; P[f'{m}p_' + ''.join(map(str, pts[:m]))] = {k: v for k, v in c.items() if v}
    out['players'] = P; L = {}
    for metres in (400, 520, 680, 850, 1000):
        from .tracks import layout
        cs = courses(lambda x: build(layout(x, metres), x, f'len{metres}'), [s.seeds[0] + 500 + i for i in range(10)]); r = s.run(['experienced'] * 4, n // 2, cs, rules_text()); c = card(r); q = s.run(LOBBY['close'], n // 2, cs, rules_text()); c['casual_match_wins'] = mean_ci(WIN(q)[:, :2].any(1)); L[str(metres)] = c
    out['length'] = L; return out


NETS = {   # net_mode 1: input counts when it arrives; 2: prediction with an input buffer; 3: and the host honours the press time
    'arrival': dict(net_mode=1.), 'buffer_33': dict(net_mode=2., buffer=.033), 'buffer_50': dict(net_mode=2., buffer=.05), 'honour_100': dict(net_mode=3., buffer=.033, honour=.1),
}


@experiment('E09_network', 'Latency, jitter and loss', 'How much does a connection cost under each way of handling input?')
def e09(s):
    out = {}; n = s.n(700)
    for tier in ('casual', 'expert'):
        base = s.run([tier] * 4, n, None, s.solo_rules()).races(); d = {}
        for mode, kw in NETS.items():
            for rtt, jit, loss in ((50, .005, .0), (100, .01, .01), (150, .02, .02), (200, .03, .05)):
                R = s.run([spec(tier, one_way=rtt / 2000, jitter=jit, loss=loss, **kw), tier, tier, tier], n, None, s.solo_rules()).races(); x = lambda k: paired(base[:, 0, IX[k]], R[:, 0, IX[k]])
                d[f'{mode}|{rtt}'] = dict(seconds_lost=x('time'), win=mean_ci(R[:, 0, IX['place']] == 1), minor=x('minor'), perfects=paired(base[:, 0, IX['dodge']] + base[:, 0, IX['slide']], R[:, 0, IX['dodge']] + R[:, 0, IX['slide']]), flow=x('grant'))
        out[tier] = d
    # which actions suffer: added delay, one at a time
    sens = {}; b = s.run(['expert'] * 4, n, None, s.solo_rules()).races()
    for ms in (17, 33, 50, 67, 100, 133):
        r = s.run([spec('expert', bias=-ms / 1000.), 'expert', 'expert', 'expert'], n, None, s.solo_rules()).races(); sens[str(ms)] = {k: float(r[:, 0, IX[k]].mean() / max(1e-9, b[:, 0, IX[k]].mean())) for k in ('dodge', 'slide', 'grinds', 'branch', 'turbos', 'time')}; sens[str(ms)]['minor'] = float(r[:, 0, IX['minor']].mean()); sens[str(ms)]['minor_base'] = float(b[:, 0, IX['minor']].mean())
    out['late_press'] = sens; return out


@experiment('E10_dropouts', 'Disconnects and absence', 'What happens to the match when somebody leaves or stops playing?')
def e10(s):
    out = {}; n = s.n(1500); base = s.run(['experienced'] * 4, n); out['nobody'] = dict(win=wins(base, 0), card=card(base))
    for k, kw in {'gone_no_bot': dict(drop_at=25.), 'bot_same_skill': dict(drop_at=25., takeover=1.), 'freeze_2s': dict(afk_at=20., afk_until=22.), 'freeze_5s': dict(afk_at=20., afk_until=25.), 'freeze_10s': dict(afk_at=20., afk_until=30.), 'away_all_match': dict(afk_at=0., afk_until=999.)}.items():
        r = s.run([spec('experienced', **kw)] + ['experienced'] * 3, n); R = r.races(); out[k] = dict(win=wins(r, 0), race_win=wins(r, 0, col='place'), place=mean_ci(R[:, 0, IX['place']]), time=mean_ci(R[:, 0, IX['time']] - R[:, :, IX['time']].min(1)), card=card(r), total=mean_ci(r.finals().a.reshape(-1, 4, len(COL))[:, 0, IX['total']]))
    for bot in ('casual', 'expert'):
        r = s.run([bot] + ['experienced'] * 3, n); out[f'bot_is_{bot}'] = dict(win=wins(r, 0))
    return out


@experiment('E11_companion', 'The companion idea', 'What does a helper do to a solo race against AI rivals, and when does it take over?')
def e11(s):
    out = {}; n = s.n(600)
    for tier, foe in (('beginner', 'beginner'), ('casual', 'casual'), ('experienced', 'experienced')):
        base = s.run([tier, foe, foe, foe], n).races(); d = {}
        for k, c in {'pacer': 1, 'scout': 2, 'medic': 3, 'sprinter': 4}.items():
            for st in ((1.,) if k == 'medic' else (.5, 1., 2.)):
                r = s.run([spec(tier, companion=float(c), companion_strength=st), foe, foe, foe], n); R = r.races()
                one = s.run([spec(tier, companion=float(c), companion_strength=st), foe, foe, foe], n, None, s.solo_rules()).races(); b1 = s.run([tier, foe, foe, foe], n, None, s.solo_rules()).races() if 'b1' not in d else None
                d['b1'] = b1 if b1 is not None else d['b1']; B = d['b1']
                d[f'{k}|{st}'] = dict(seconds=mean_ci(B[:, 0, IX['time']] - one[:, 0, IX['time']]), match_win=wins(r, 0), race_win=mean_ci(one[:, 0, IX['place']] == 1), margin=mean_ci(one[:, 0, IX['margin12']]), lead_changes=mean_ci(one[:, 0, IX['leadch']]))
        B = d.pop('b1'); d['alone'] = dict(match_win=mean_ci(base[:, 0, IX['matchplace']] == 1) if 0 else None, race_win=mean_ci(B[:, 0, IX['place']] == 1), margin=mean_ci(B[:, 0, IX['margin12']]), lead_changes=mean_ci(B[:, 0, IX['leadch']]))
        r = s.run([tier, foe, foe, foe], n); d['alone']['match_win'] = wins(r, 0); d['alone'] = {k: v for k, v in d['alone'].items() if v}; out[f'{tier}_vs_{foe}'] = d
    return out


@experiment('E12_exploits', 'Ways to cheat the design', 'Does any lazy or strange way of playing do better than it should?')
def e12(s):
    out = {}; n = s.n(1000); V = {
        'hands_off': dict(afk_at=0., afk_until=999.), 'never_boosts': dict(boost_delay=1e6), 'boost_at_once': dict(boost_delay=0., save_od=0.), 'saves_overdrive': dict(save_od=1.), 'ignores_flow': dict(skill_seek=0.), 'double_flow_greed': dict(skill_seek=2.5), 'never_powerstep': dict(powerstep=0.), 'always_powerstep': dict(powerstep=1.),
        'no_branches': dict(route_seek=-50.), 'all_branches': dict(route_seek=50.), 'ignores_crashes': dict(risk_weight=0.), 'fears_crashes': dict(risk_weight=4.), 'no_tricks_no_rails': dict(trick=0., rail=0.), 'hugs_slipstream': dict(draft_like=.3), 'no_tokens': dict(token_like=0.), 'token_hunter': dict(token_like=6.)}
    for tier in ('casual', 'expert'):
        b = s.run([tier] * 4, n, None, s.solo_rules()).races(); d = {}
        for k, kw in V.items():
            R = s.run([spec(tier, **kw), tier, tier, tier], n, None, s.solo_rules()).races(); d[k] = dict(seconds=mean_ci(b[:, 0, IX['time']] - R[:, 0, IX['time']]), win=mean_ci(R[:, 0, IX['place']] == 1))
        out[tier] = d
    return out


@experiment('E13_pairs', 'Card pairs', 'Do any two cards together do far more than the two apart?')
def e13(s):
    pool = [c['id'] for c in CARDS if c['first_pool']] + ['rocket_slide', 'time_thief', 'ram', 'shockwave', 'overdrive', 'flow_master', 'counterattack', 'rubber_body']; pool = list(dict.fromkeys(pool)); n = s.n(450); foe = spec('experienced', preset=['sticky_bomb'])
    T = lambda pre: (lambda x: (x[:, 1:].mean(1) - x[:, 0]))(s.run([spec('experienced', preset=pre), foe, foe, foe], n, None, s.solo_rules()).races()[:, :, IX['time']])
    b = T([]); one = {c: T([c]) - b for c in pool}; out = {}; active = {c['id'] for c in CARDS if c['type'] == 'active'}
    for x, y in itertools.combinations(pool, 2):
        if x in active and y in active:
            continue
        v = T([x, y]) - b; out[f'{x}+{y}'] = dict(edge=mean_ci(v), synergy=mean_ci(v - one[x] - one[y]))
    return dict(pairs=out, single={k: mean_ci(v) for k, v in one.items()}, tests=len(out))


@experiment('E14_builds', 'Full builds', 'What can a whole pile of cards do, and can it beat a better player?')
def e14(s):
    B = {'none': [], 'flying_menace': ['double_jump', 'air_dash', 'super_spring', 'trickster'], 'demolition_train': ['giant_mode', 'ram', 'adrenaline', 'quick_recovery'], 'untouchable': ['bubble_shield', 'ghost_runner', 'reflect', 'combo_insurance'], 'speed_demon': ['rocket_slide', 'near_miss', 'perfect_runner', 'overdrive'],
         'rail_specialist': ['rail_king', 'double_jump', 'precision', 'trickster'], 'absolute_menace': ['banana_trail', 'shockwave', 'sticky_bomb', 'oil_slick'], 'flow_engine': ['perfect_runner', 'near_miss', 'coin_fuel', 'flow_master'], 'control': ['time_thief', 'ram', 'shockwave', 'sticky_bomb']}
    out = {}; n = s.n(1000)
    for tier, foe in (('experienced', 'experienced'), ('experienced', 'expert'), ('casual', 'experienced'), ('beginner', 'casual')):
        d = {}; base = s.run([tier, foe, foe, foe], n, None, s.solo_rules()).races()[:, :, IX['time']]
        for k, p in B.items():
            R = s.run([spec(tier, preset=p), foe, foe, foe], n, None, s.solo_rules()).races(); t = R[:, :, IX['time']]; d[k] = dict(win=mean_ci(R[:, 0, IX['place']] == 1), edge=mean_ci((t[:, 1:].mean(1) - t[:, 0]) - (base[:, 1:].mean(1) - base[:, 0])), own=mean_ci(base[:, 0] - t[:, 0]))
        out[f'{tier}_vs_{foe}'] = d
    return out


@experiment('E15_sensitivity', 'If the players are not like that', 'Which conclusions change when the assumptions about people change?')
def e15(s):
    out = {}; n = s.n(600); V = {'as_assumed': {}, 'timing_x0.7': dict(sigma=.7), 'timing_x1.5': dict(sigma=1.5), 'twice_the_lapses': dict(lapse=2.), 'steadier_people': dict(variety=.5, form=.5), 'moodier_people': dict(variety=2.5, form=2.5), 'less_flow_minded': dict(skill_seek=.5)}
    for k, mul in V.items():
        M = lambda a, **o: spec({**MIND_DEFAULT, **ARCH[a], **{q: {**MIND_DEFAULT, **ARCH[a]}[q] * f for q, f in mul.items()}}, **o); d = {}
        for lob in ('close', 'mixed'):
            for cu in ('none', 'pit_draft'):
                ru, tu = CATCHUP[cu]; r = s.run([M(a) for a in LOBBY[lob]], n, None, rules_text(**ru), tu); d[f'{lob}|{cu}'] = dict(win_by_seat=[wins(r, i) for i in range(4)])
        g = s.run([M('casual'), M('casual'), M('expert'), M('expert')], n, None, s.solo_rules()).races()[:, :, IX['time']]; d['skill_gap'] = mean_ci((g[:, :2].mean(1) - g[:, 2:].mean(1)) / g[:, :2].mean(1)); b = s.run([M('experienced')] * 4, n, None, s.solo_rules()).races()[:, :, IX['time']]
        for c in ('time_thief', 'perfect_runner', 'bubble_shield', 'super_spring', 'rocket_slide', 'ram', 'banana_trail'):
            t = s.run([M('experienced', preset=[c])] + [M('experienced')] * 3, n, None, s.solo_rules()).races()[:, :, IX['time']]; d['card_' + c] = mean_ci((b[:, 0] - t[:, 0]) + (t[:, 1:] - b[:, 1:]).mean(1))
        h = s.run([M('experienced', sandbag_races=1)] + [M('experienced')] * 3, n); d['sandbag_win'] = wins(h, 0); m = add_course(compile_course(metro())); a = s.run([M('experienced', route_seek=50.)] * 4, n, [m], s.solo_rules()); q = s.run([M('experienced', route_seek=-50.)] * 4, n, [m], s.solo_rules()); d['metro_branches_gain'] = mean_ci(q.races()[:, :, IX['time']].mean(1) - a.races()[:, :, IX['time']].mean(1)); out[k] = d
    return out


def difficulty(x):
    """AI rival at difficulty x from 0 to 1: the same player with steadier hands, faster eyes and a longer plan.
    It walks beginner - casual - experienced - expert. Speed and rules never change."""
    ladder = ['beginner', 'casual', 'experienced', 'expert']; p = x * 3; i = min(2, int(p)); f = p - i; a, b = ({**MIND_DEFAULT, **ARCH[k]} for k in ladder[i:i + 2]); return {k: a[k] + (b[k] - a[k]) * f for k in a}


@experiment('E18_difficulty', 'AI difficulty', 'Which difficulty gives each player a fair fight?')
def e18(s):
    out = {}; n = s.n(1200)
    for tier in SAFE:
        d = {}
        for x in (0., .15, .3, .45, .6, .75, .9, 1.):
            r = s.run([spec(tier)] + [spec(difficulty(x))] * 3, n, None, s.solo_rules()); d[str(x)] = dict(win=wins(r, 0, col='place'), place=mean_ci(r.races()[:, 0, IX['place']]), gap=mean_ci(r.races()[:, 0, IX['gap']]))
        out[tier] = d
    return out


@experiment('E19_retune', 'Retuning single cards', 'Which setting brings the strongest and weakest cards into line?')
def e19(s):
    out = {}; n = s.n(1500); K = {'time_thief': {'as read': {}, '20 s cooldown': {'x_thief_cooldown': 20}, 'one target': {'x_thief_targets': 1}, 'one target, 15 s': {'x_thief_targets': 1, 'x_thief_cooldown': 15}},
        'perfect_runner': {'as read (+3)': {}, '+2': {'x_perfect_bonus': 2}, '+1': {'x_perfect_bonus': 1}}, 'rocket_slide': {'as read (3 s)': {}, '6 s cooldown': {'x_rocket_cooldown': 6}, '9 s cooldown': {'x_rocket_cooldown': 9}}, 'trickster': {'as read (8%)': {}, '15% burst': {'x_trick_burst': .15}, '30% burst': {'x_trick_burst': .30}}}
    for c, V in K.items():
        d = {}
        for name, tu in V.items():
            e = {}
            for tier in ('casual', 'experienced', 'expert'):
                b = s.run([tier] * 4, n, None, s.solo_rules(), tu).races()[:, :, IX['time']]; R = s.run([spec(tier, preset=[c]), tier, tier, tier], n, None, s.solo_rules(), tu).races(); t = R[:, :, IX['time']]; e[tier] = dict(edge=mean_ci((b[:, 0] - t[:, 0]) + (t[:, 1:] - b[:, 1:]).mean(1)), win=mean_ci(R[:, 0, IX['place']] == 1))
            d[name] = e
        out[c] = d
    return out


OVERDRIVE = {   # name: (speed, seconds, keeps combo)
    'today: +25%, 1.8 s': (1.25, 1.8, 0), 'today, combo kept': (1.25, 1.8, 1), '+30%, 2.5 s': (1.3, 2.5, 0), '+35%, 2.5 s': (1.35, 2.5, 0), '+35%, 2.5 s, combo kept': (1.35, 2.5, 1), '+40%, 2.5 s': (1.4, 2.5, 0),
    '+40%, 2.5 s, combo kept': (1.4, 2.5, 1), '+40%, 3.0 s': (1.4, 3.0, 0), '+45%, 3.0 s': (1.45, 3.0, 0), '+50%, 3.0 s': (1.5, 3.0, 0),
}


@experiment('E20_overdrive', 'Boost now or save for Overdrive', 'Which Overdrive makes saving up a real choice?')
def e20(s):
    out = {}; n = s.n(1200)
    for name, (mul, sec, keep) in OVERDRIVE.items():
        tu = {'overdrive_multiplier': mul, 'overdrive_seconds': sec, 'x_overdrive_keeps_combo': keep}; d = {}
        for tier in ('casual', 'experienced', 'expert'):
            spend = spec(tier, save_od=0., boost_delay=.2); R = s.run([spec(tier, save_od=1., boost_delay=.2), spend, spend, spend], n, None, s.solo_rules(), tu).races(); t = R[:, :, IX['time']]
            d[tier] = dict(edge=mean_ci(t[:, 1:].mean(1) - t[:, 0]), win=mean_ci(R[:, 0, IX['place']] == 1), overdrives=float(R[:, 0, IX['overdrives']].mean()), boosts=float(R[:, 1:, IX['boosts']].mean()))
        out[name] = d
    return out


# ---- the proposal ----------------------------------------------------------------------------
from .experiments import PARTY  # noqa: E402
TUNED = {'overdrive_multiplier': 1.35, 'overdrive_seconds': 2.5, 'x_overdrive_keeps_combo': 1, 'x_thief_targets': 1, 'x_thief_cooldown': 15, 'x_perfect_bonus': 1, 'x_rocket_cooldown': 6}
NEW_F01 = dict(cells=['M.', '.M', 'M.'], extra=8.0, rewards=True)
ATTACK = dict(pool=PARTY, attack_from=2, opening=3)
HANDICAP = {'beginner': 1.3, 'casual': 1.0, 'experienced': .35, 'expert': 0.}   # shares of the agreed percentage
MEASURES = ('minutes', 'races_per_match', 'lead_changes', 'late_lead_change', 'photo_finish', 'runaway_win', 'alone_share', 'attacked_per_racer', 'hit_twice_plus', 'leader_hit_late', 'champion_trailed_by_3', 'contenders_last_race', 'hopeless_share', 'last_three_in_a_row')


def with_handicap(names, pc):
    return [spec(a, scale=1 + HANDICAP[a] * pc / 100) for a in names]


@experiment('E21_bundles', 'Putting changes together', 'Which mix of changes gives friends of different skill a party without handing out wins?')
def e21(s):
    old = [add_course(compile_course(metro(tokens=1)))]; new = [add_course(compile_course(metro(tokens=1, **NEW_F01)))]; out = {}; n = s.n(1500)
    B = {'today': (old, {}, {}, 0), 'tuned': (new, {}, TUNED, 0), 'tuned_attacks': (new, ATTACK, TUNED, 0), 'handicap_2': (new, ATTACK, TUNED, 2), 'handicap_3': (new, ATTACK, TUNED, 3), 'handicap_4': (new, ATTACK, TUNED, 4), 'handicap_5': (new, ATTACK, TUNED, 5),
         'handicap_3_finale': (new, {**ATTACK, 'last_mult': 2.0}, TUNED, 3), 'handicap_4_finale': (new, {**ATTACK, 'last_mult': 2.0}, TUNED, 4), 'handicap_4_no_attacks': (new, {}, TUNED, 4)}
    for lob in ('mixed', 'close'):
        d = {}
        for k, (cs, ru, tu, pc) in B.items():
            r = s.run(with_handicap(LOBBY[lob], pc), n, cs, rules_text(**ru), tu); c = card(r); d[k] = {**{q: c[q] for q in MEASURES}, 'win_by_seat': [wins(r, i) for i in range(4)]}
        out[lob] = d
    return out


def change(a, b):
    """b minus a for two separate intervals (wider than a paired interval, never narrower)."""
    h = float(np.hypot(a['hi'] - a['mean'], b['hi'] - b['mean'])); m = b['mean'] - a['mean']; return dict(mean=m, lo=m - h, hi=m + h, n=min(a['n'], b['n']))


PARTY_RULES = dict(**ATTACK, last_mult=2.0); PARTY_HANDICAP = 4


@experiment('E17_proposal', 'The proposal against today', 'Does the recommended configuration beat the design as written, in every kind of group?')
def e17(s):
    old = [add_course(compile_course(metro(tokens=1)))]; new = [add_course(compile_course(metro(tokens=1, **NEW_F01)))]; out = {}; n = s.n(3000)
    G = {'league_even': ('even', old, new, {}, 0), 'league_styles': ('styles', old, new, {}, 0), 'league_varied': ('even', s.tracks, s.tracks, {}, 0), 'friends_mixed': ('mixed', old, new, PARTY_RULES, PARTY_HANDICAP), 'friends_close': ('close', old, new, PARTY_RULES, PARTY_HANDICAP)}
    for g, (lob, ca, cb, ru, pc) in G.items():
        L = LOBBY[lob]; a = s.run(L, n, ca, rules_text()); b = s.run(with_handicap(L, pc) if pc else L, n, cb, rules_text(**ru), TUNED); A, B = card(a), card(b)
        for c, r in ((A, a), (B, b)):
            if lob in ('mixed', 'close'):
                w = WIN(r); c['weaker_half_wins'] = mean_ci(w[:, :2].any(1)); c['best_player_wins'] = mean_ci(w[:, 3]) if lob == 'mixed' else None
        for c, cs, rr, tt, q in ((A, ca, {}, None, 0), (B, cb, ru, TUNED, pc)):
            if lob == 'even':
                h = s.run([spec('experienced', sandbag_races=1)] + ['experienced'] * 3, n, cs, rules_text(**rr), tt); c['thrower_wins'] = wins(h, 0)
        out[g] = {k: dict(now=A[k], new=B[k], change=change(A[k], B[k])) for k in MEASURES + ('weaker_half_wins', 'best_player_wins', 'thrower_wins') if A.get(k) and B.get(k)}
    d = {}; k_ = {}; perfect = spec('optimiser', sigma=.001, lapse=0., confuse=0., form=0., variety=0., noise=0., pressure=0.); safe = spec('expert', skill_seek=0., boost_delay=1e6, trick=0., rail=0., powerstep=0.)
    for nm, cs, tu in (('now', old, None), ('new', new, TUNED)):
        T = lambda a: s.run([a] * 4, s.n(800), cs, s.solo_rules(), tu).races()[:, :, IX['time']].mean(1)
        t = {k: T(v) for k, v in dict(perfect=perfect, safe=safe, casual='casual', expert='expert').items()}; d[nm] = dict(skilled_over_safe=mean_ci((t['safe'] - t['perfect']) / t['safe']), expert_over_casual=mean_ci((t['casual'] - t['expert']) / t['casual']))
        x = s.run([spec('expert', save_od=1., boost_delay=.2)] + [spec('expert', save_od=0., boost_delay=.2)] * 3, s.n(1500), cs, s.solo_rules(), tu).races()[:, :, IX['time']]; d[nm]['saving_overdrive'] = mean_ci(x[:, 1:].mean(1) - x[:, 0])
    out['skill'] = {k: dict(now=d['now'][k], new=d['new'][k], change=change(d['now'][k], d['new'][k])) for k in d['now']}
    return out


BY_STRENGTH = {'perfect_runner': 'legendary', 'rocket_slide': 'legendary', 'bubble_shield': 'epic', 'ghost_runner': 'epic', 'air_dash': 'epic', 'near_miss': 'rare', 'banana_trail': 'rare', 'coin_fuel': 'rare', 'slipstream': 'rare',
               'combo_insurance': 'common', 'precision': 'common', 'quick_recovery': 'common', 'double_jump': 'common', 'super_spring': 'common', 'trickster': 'common'}


@experiment('E23_rarity', 'Rarity that means something', 'Does the pit draft help the last player more when rare cards are also the strong ones?')
def e23(s):
    out = {}; n = s.n(3000); V = {'today': {}, 'by_strength': dict(tiers=BY_STRENGTH), 'by_strength_richer': dict(tiers=BY_STRENGTH, odds=[[0, 0, 0, 0], [75, 21, 4, 0], [50, 30, 15, 5], [25, 30, 30, 15]]), 'no_cards': dict(pool='none')}
    for lob in ('even', 'mixed'):
        d = {}
        for k, ru in V.items():
            r = s.run(LOBBY[lob], n, None, rules_text(**ru)); c = card(r); R = r.races(); later = R[1:][R[1:, 0, IX['race']] > 0]; prev = R[:-1][R[1:, 0, IX['race']] > 0]; was = prev[:, :, IX['place']]; now = later[:, :, IX['place']]
            d[k] = dict(win_by_seat=[wins(r, i) for i in range(4)], next_place_of_last=mean_ci(now[was == 4]), next_win_of_last=mean_ci(now[was == 4] == 1), next_win_of_winner=mean_ci(now[was == 1] == 1), champion_trailed_by_3=c['champion_trailed_by_3'], hopeless_share=c['hopeless_share'], photo_finish=c['photo_finish'])
        out[lob] = d
    return out


@experiment('E24_steadiness', 'How steady are people?', 'How much would real players have to vary from race to race before a mixed group is open by itself?')
def e24(s):
    """Races without cards, with an extra random share added to every finish time, then played out first to 10."""
    out = {}; n = s.n(8000); rng = np.random.default_rng(s.seed); m = [s.metro_tokens]
    for name, pc in (('no_handicap', 0), ('handicap_2', 2), ('handicap_4', 4)):
        T = s.run(with_handicap(LOBBY['mixed'], pc), n, m, s.solo_rules()).races()[:, :, IX['time']]; d = {}
        for sd in (0., .01, .02, .03, .04, .06):
            t = T * (1 + sd * rng.standard_normal(T.shape)); order = np.argsort(t, 1); place = np.argsort(order, 1); won = []; tot = np.zeros(4)
            for p, o in zip(place, order):
                tot += 3 - p
                if tot.max() >= 10:
                    c = np.flatnonzero(tot == tot.max()); w = np.zeros(4); w[min(c, key=lambda i: p[i])] = 1; won.append(w); tot = np.zeros(4)
            W = np.array(won); d[str(round(sd * 100))] = dict(win_by_seat=[mean_ci(W[:, i]) for i in range(4)], race_win_expert=mean_ci(place[:, 3] == 0))
        out[name] = d; out[name + '_own_sd'] = float(np.mean(T.std(0) / T.mean(0)))
    return out
