"""The experiments. Run: python3 -m lab.experiments [ids...] [--scale 1.0]"""
import sys
from .bench import *  # noqa: F401,F403
from .bench import COL, IX, PACK_ODDS, REGISTRY, LOBBY, agree, card, experiment, run_experiment, wins
from .tracks import MIDDLE, build, layout

TEN = list(ARCH)


@experiment('E01_baseline', 'Baseline without cards', 'How far apart are the player types, and does playing well matter enough?')
def e01(s):
    out = {}
    for where, cs in (('metro', [s.metro]), ('generated', s.tracks)):
        d = {}
        for a in TEN:
            r = s.run([a] * 4, s.n(1500), cs, s.solo_rules()); d[a] = {k: match_ci(r, getattr(r, k)) for k in ('time', 'minor', 'major', 'falls', 'dodge', 'slide', 'grant', 'boosts', 'overdrives', 'turbos', 'branch', 'grinds', 'mult', 'tokens')}
            d[a]['sd_time'] = float(r.time.std())
        for nm, e in (('hands_off', spec('expert', afk_at=0., afk_until=999.)), ('steers_only', spec('expert', skill_seek=0., boost_delay=1e6, trick=0., rail=0., powerstep=0.)), ('perfect', spec('optimiser', sigma=.001, lapse=0., confuse=0., form=0., variety=0., noise=0., pressure=0.))):
            r = s.run([e] * 4, s.n(600), cs, s.solo_rules()); d[nm] = {k: match_ci(r, getattr(r, k)) for k in ('time', 'minor', 'major', 'grant', 'boosts')}; d[nm]['sd_time'] = float(r.time.std())
        out[where] = d
    out['ladder'] = {}
    for a in TEN:
        for b in TEN:
            if a < b:
                r = s.run([a, a, b, b], s.n(300), None, s.solo_rules()); R = r.races(); out['ladder'][f'{a}|{b}'] = float(((R[:, :2, IX['place']] == 1).any(1)).mean())
    return out


SIM = [c for c in CARDS if c['simulated']]


CONTEXT = {   # holder's tier, rivals. 'under_fire' gives each rival a Sticky Bomb, so that defences have something to do
    'casual': ('casual', 'casual'), 'experienced': ('experienced', 'experienced'), 'expert': ('expert', 'expert'),
    'under_fire': ('experienced', spec('experienced', preset=['sticky_bomb'])),
}


@experiment('E02_cards', 'Every card on its own', 'What is each card worth to its holder, in seconds and wins, and what does it do to rivals?')
def e02(s):
    out = {}; n = s.n(1500)
    for k, (me, foe) in CONTEXT.items():
        base = s.run([me, foe, foe, foe], n, None, s.solo_rules()).races(); B = base[:, :, IX['time']]; d = {'_base_win': mean_ci(base[:, 0, IX['place']] == 1)}
        for c in SIM:
            R = s.run([spec(me, preset=[c['id']]), foe, foe, foe], n, None, s.solo_rules()).races(); T = R[:, :, IX['time']]; gain = B[:, 0] - T[:, 0]; loss = (T[:, 1:] - B[:, 1:]).mean(1)
            d[c['id']] = dict(holder_gain=mean_ci(gain), rival_loss=mean_ci(loss), edge=mean_ci(gain + loss), win=mean_ci(R[:, 0, IX['place']] == 1), win_change=paired(base[:, 0, IX['place']] == 1, R[:, 0, IX['place']] == 1),
                              uses=float(R[:, 0, IX['actives']].mean()), attacks=float(R[:, 0, IX['attacks']].mean()), hits=float(R[:, 0, IX['atthit']].mean()), rival_slowed_s=float((R[:, 1:, IX['disticks']] - base[:, 1:, IX['disticks']]).mean() / 60))
        out[k] = d
    return out


# ---- catch-up --------------------------------------------------------------------------------
FLAT = [[75, 21, 4, 0]] * 4
STRONG = [[0, 0, 0, 0], [60, 29, 10, 1], [40, 35, 20, 5], [20, 35, 30, 15]]
PARTY = [c['id'] for c in CARDS if c['first_pool']] + ['oil_slick', 'sticky_bomb', 'ram', 'time_thief', 'reflect', 'counterattack']
CLOSE_BAND = {'x_rubber_start_m': 4., 'x_rubber_full_m': 20.}
CATCHUP = {   # name: (rules, tunables). 'pit_draft' is the game's design as written.
    'pit_draft': ({}, {}),
    'none': (dict(pool='none'), {}),
    'draft_equal': (dict(offers=(3, 3, 3, 3), odds=FLAT), {}),
    'draft_standings': (dict(draft_by=1), {}),
    'draft_winner_one': (dict(offers=(1, 2, 3, 4), odds=[[100, 0, 0, 0]] + PACK_ODDS[1:]), {}),
    'draft_richer': (dict(offers=(0, 2, 4, 5), odds=STRONG), {}),
    'cards_x2': ({}, {'x_card_strength': 2.0}),
    'attack_cards': (dict(pool=PARTY, attack_from=2), {}),
    'attack_cards_opening': (dict(pool=PARTY, attack_from=2, opening=3), {}),
    'rubber_3_far': ({}, {'x_rubber_max_bonus': .03}),
    'rubber_10_far': ({}, {'x_rubber_max_bonus': .10}),
    'rubber_2_close': ({}, {'x_rubber_max_bonus': .02, **CLOSE_BAND}),
    'rubber_4_close': ({}, {'x_rubber_max_bonus': .04, **CLOSE_BAND}),
    'rubber_8_close': ({}, {'x_rubber_max_bonus': .08, **CLOSE_BAND}),
    'leader_drag_4': ({}, {'x_rubber_leader_drag': .04, **CLOSE_BAND}),
    'trail_flow_100': ({}, {'x_trail_flow_bonus': 1.0, 'x_trail_flow_gap_m': 6.}),
    'trail_flow_200': ({}, {'x_trail_flow_bonus': 2.0, 'x_trail_flow_gap_m': 6.}),
    'trail_recovery': ({}, {'x_trail_recovery_cut': .5, 'x_trail_recovery_gap_m': 6.}),
    'trail_tokens': ({}, {'x_comeback_tokens': 3, 'x_trail_flow_gap_m': 6.}),
    'finale_double': (dict(last_mult=2.0), {}),
}


@experiment('E03_catchup', 'Catch-up systems compared', 'Which comeback system gives behind players a real chance without cancelling skill?')
def e03(s):
    out = {}
    for lob in ('even', 'close', 'mixed'):
        d = {}; base = None
        for k, (ru, tu) in CATCHUP.items():
            r = s.run(LOBBY[lob], s.n(1500), None, rules_text(**ru), tu); c = card(r); c['win_by_seat'] = [wins(r, i) for i in range(4)]; c['race_win_by_seat'] = [wins(r, i, col='place') for i in range(4)]; d[k] = c
            b = (r.finals().a.reshape(-1, 4, len(COL))[:, :, IX['matchplace']] == 1)
            if k == 'none':
                base = b
            c['_w'] = b
        for k, c in d.items():
            w = c.pop('_w'); c['win_change_vs_none'] = [paired(base[:, i], w[:, i]) for i in range(4)]
        out[lob] = d
    # a personal handicap agreed before the match: a flat speed bonus for the weaker players of a mixed group
    H = {}
    for pc in (0, 1, 2, 3, 4):
        k = 1 + pc / 100; r = s.run([spec('beginner', scale=1 + 1.3 * pc / 100), spec('casual', scale=k), spec('experienced', scale=1 + .35 * pc / 100), 'expert'], s.n(1500)); c = card(r); c['win_by_seat'] = [wins(r, i) for i in range(4)]; H[str(pc)] = c
    out['handicap'] = H
    return out


@experiment('E04_sandbag', 'Losing on purpose', 'Can a player win more championships by throwing early races for better cards?')
def e04(s):
    out = {}
    for k in ('pit_draft', 'draft_standings', 'draft_winner_one', 'draft_richer', 'cards_x2', 'draft_equal', 'none'):
        ru, tu = CATCHUP[k]; d = {}
        for target in (10, 20):
            b = s.run(['experienced'] * 4, s.n(1500), None, rules_text(**{**ru, 'target': target}), tu); d[f'honest_{target}'] = wins(b, 0); hb = b.finals().a.reshape(-1, 4, len(COL))[:, 0, IX['matchplace']] == 1
            for j in (1, 2):
                r = s.run([spec('experienced', sandbag_races=j)] + ['experienced'] * 3, s.n(1500), None, rules_text(**{**ru, 'target': target}), tu)
                d[f'lose_{j}_{target}'] = wins(r, 0); d[f'lose_{j}_{target}_change'] = paired(hb, r.finals().a.reshape(-1, 4, len(COL))[:, 0, IX['matchplace']] == 1)
        out[k] = d
    return out


def main(argv):
    scale = 1.0
    if '--scale' in argv:
        i = argv.index('--scale'); scale = float(argv[i + 1]); argv = argv[:i] + argv[i + 2:]
    for k in argv or list(REGISTRY):
        for key in [x for x in REGISTRY if x.startswith(k)]:
            run_experiment(key, scale)


if __name__ == '__main__':
    from lab import experiments as me
    from lab import experiments_more  # noqa: F401
    me.main(sys.argv[1:])
