"""Builds reports/dashboard.html from results/*.json and dashboard/text.json: python3 -m lab.dashboard
Charts show the validation half of each experiment, which was never used for tuning."""
import json
from .engine import ARCH, CARDS, HERE

NICE = {c['id']: c['name'] for c in CARDS}
WHO = {'beginner': 'Beginner', 'casual': 'Casual', 'experienced': 'Experienced', 'expert': 'Expert', 'aggressive': 'Aggressive', 'defensive': 'Defensive', 'risk_taker': 'Risk-taker', 'strategist': 'Strategist', 'unpredictable': 'Unpredictable', 'optimiser': 'Optimiser',
       'hands_off': 'Touches nothing', 'steers_only': 'Dodges, no FLOW', 'perfect': 'Perfect play'}


HABIT = dict(depth='Hazards read ahead', skill_seek='Chases FLOW', risk_weight='Fear of a knock', optimism='Trust in own hands', route_seek='Likes side routes', boost_delay='Waits before boosting (s)', save_od='Saves for Overdrive', powerstep='Uses Powerstep', draft_like='Likes the slipstream', slide_aim='Slides this early (s)', dodge_aim='Dodges this early (s)', token_like='Likes tokens', noise='Random choices', trick='Does tricks', rail='Takes rails')

def main():
    L = {}
    for p in sorted((HERE / 'results').glob('E*.json')):
        d = json.loads(p.read_text()); L[d['id'].split('_')[0]] = d
    V = lambda e: L[e]['runs']['validate']['data']
    pt = lambda c: [round(c['mean'], 4), round(c['lo'], 4), round(c['hi'], 4)] if c else None
    F = json.loads((HERE / 'dashboard/text.json').read_text()); T = F['sections']; S = []
    words = lambda k: str(k).replace('_', ' ').capitalize()
    def add(id, charts=None, finds=None):
        t = T[id]; S.append(dict(id=id, nav=t['nav'], title=t['title'], text=t.get('text', []), **({'finds': finds} if finds else {}), **({'charts': charts} if charts else {})))
    dots = lambda title, rows, series=None, **k: dict(type='dots', title=title, rows=rows, series=series or ['Value'], **k)

    add('findings', finds=F['findings'])
    b = V('E01'); order = sorted(ARCH, key=lambda a: -b['metro'][a]['time']['mean'])
    lad = b['ladder']; m = [[None if a == c else (lad[f'{a}|{c}'] if a < c else 1 - lad[f'{c}|{a}']) for c in order] for a in order]
    add('players', [dots('Race time on Metro Madness', [dict(label=WHO[a], pts=[pt(b['metro'][a]['time'])], note=f"{b['metro'][a]['minor']['mean']:.1f} knocks a race") for a in ['hands_off'] + order[:1] + ['steers_only'] + order[1:] + ['perfect']], unit=' s', sub='Average finish time without cards. Shorter is better.'),
                    dict(type='heat', title='Who beats whom', sub='Chance in 100 that the row’s type wins a race of two against two, without cards, on varied tracks.', cols=[WHO[a][:5] for a in order], names=[WHO[a] for a in order], rows=m),
                    dots('Save up for Overdrive, or boost at once?', [dict(label=F['overdrive_names'].get(k, k), pts=[pt(x[t]['edge']) for t in ('casual', 'experienced', 'expert')], mark=k.startswith('today:')) for k, x in V('E20').items()], ['Casual', 'Experienced', 'Expert'], unit=' s', zero=0, wide=True, sub='Seconds a race gained by always saving for Overdrive, against equals who boost at 40 FLOW. Left of the line, Overdrive is a trap. A real choice sits near the line.')])
    c = V('E03'); CN = F['catchup_names']; W = lambda d, i: pt(d['win_by_seat'][i])
    add('comebacks', [dots('Does the expert still win?', [dict(label=CN[k], pts=[pt(x['win_by_seat'][3])], mark=k == 'pit_draft') for k, x in c['mixed'].items()], unit='%', min=0, max=1, sub='Expert’s share of championships in a mixed group: beginner, casual, experienced, expert. The game’s design is highlighted.'),
                      dots('Does it look close?', [dict(label=CN[k], pts=[pt(c['even'][k]['photo_finish']), pt(c['mixed'][k]['photo_finish'])], mark=k == 'pit_draft') for k in c['mixed']], ['Equal players', 'Mixed group'], unit='%', min=0, sub='Races won by less than a quarter of a second.'),
                      dict(type='lines', title='An agreed handicap', sub='Championship share in a mixed group as the weaker players get a small speed bonus. The size is the casual player’s; the beginner gets 1.3 times as much, the experienced player a third.', x=[f'{k}%' for k in c['handicap']], series=['Beginner', 'Casual', 'Experienced', 'Expert'], unit='%', min=0, rows=[dict(label=f'{k}%', pts=[W(x, i) for i in range(4)]) for k, x in c['handicap'].items()]),
                      dots('Losing the first race on purpose', [dict(label=CN[k], pts=[pt(x['lose_1_10_change']), pt(x['lose_1_20_change'])]) for k, x in V('E04').items()], ['First to 10', 'First to 20'], unit='%', zero=0, sub='Change in championship wins for a player who throws race one against three equals. Right of the line, cheating the draft pays.')])
    e = V('E02'); ids = [k for k in e['expert'] if k[0] != '_']; ids.sort(key=lambda k: -max(e['experienced'][k]['edge']['mean'], e['under_fire'][k]['edge']['mean']))
    p = V('E13'); pairs = sorted(p['pairs'].items(), key=lambda q: -q[1]['edge']['mean'])[:12]; g = V('E14')
    add('cards', [dots('What each card is worth', [dict(label=NICE[k], pts=[pt(e[t][k]['edge']) for t in ('casual', 'experienced', 'expert', 'under_fire')], note=f"{e['experienced'][k]['uses']:.1f} uses, {e['experienced'][k]['hits']:.1f} hits a race") for k in ids], ['Casual players', 'Experienced', 'Experts', 'Rivals with bombs'], unit=' s', zero=0, wide=True, sub='Seconds a race the holder gains on the average rival: own time saved plus rivals’ time lost.'),
                  dots('Strongest pairs', [dict(label=' + '.join(NICE[x] for x in k.split('+')), pts=[pt(v['edge'])], note=f"{v['synergy']['mean']:+.2f} s beyond the two apart") for k, v in pairs], unit=' s', zero=0, sub='Seconds a race gained with both cards, against rivals who carry bombs.'),
                  dots('Full builds against a stronger field', [dict(label=words(k), pts=[pt(g['experienced_vs_expert'][k]['win']), pt(g['casual_vs_experienced'][k]['win'])]) for k in g['experienced_vs_expert']], ['Experienced v experts', 'Casual v experienced'], unit='%', zero=.25, min=0, sub='Share of races won by one four-card build against three cardless players of the level above. The line is an even share.'),
                  dots('Retuning single cards', [dict(label=f'{NICE[c]}: {n}', pts=[pt(v[t]['edge']) for t in ('casual', 'experienced', 'expert')], mark=n.startswith('as read')) for c, d in V('E19').items() for n, v in d.items()], ['Casual', 'Experienced', 'Expert'], unit=' s', zero=0, wide=True, sub='Seconds a race the holder gains on the average rival, for each setting. The design pack’s setting is highlighted.')])
    t = V('E05'); dl = V('E06'); sh = V('E07'); SN = F['section_names']; FN = F['shortcut_names']
    add('tracks', [dots('Skill and the section', [dict(label=SN[k], pts=[pt(x['skill_gap'])], note=f"{x['lead_changes']['mean']:.1f} lead changes, {x['hits_per_racer']['mean']:.1f} hits") for k, x in sorted(t.items(), key=lambda q: -q[1]['skill_gap']['mean'])], unit='%', zero=0, sub='How much faster an expert is than a casual player on a track made only of this section.'),
                   dots('Lead changes and the section', [dict(label=SN[k], pts=[pt(x['lead_changes'])]) for k, x in sorted(t.items(), key=lambda q: -q[1]['lead_changes']['mean'])], min=0, sub='Lead changes a race between four equal players.'),
                   dots('The last shortcut of Metro Madness', [dict(label=FN[k], pts=[pt(x['casual']['gain']), pt(x['experienced']['gain']), pt(x['expert']['gain'])], mark=k == 'as_built', note=f"the unluckiest tenth of experienced players lose {x['experienced']['worst_tenth']:+.2f} s") for k, x in sh.items()], ['Casual', 'Experienced', 'Expert'], unit=' s', zero=0, wide=True, sub='Seconds gained by taking it. As built, it is right for everybody. A real decision sits near the line.'),
                   dots('Track dials', [dict(label=f'{lab} {x}{u}', pts=[pt(v['skill_gap'])], note=f"{v['lead_changes']['mean']:.1f} lead changes, {v['hits_per_racer']['mean']:.1f} hits") for k, lab, u in (('gap', 'Rows every', ' m'), ('fill', 'Lanes blocked:', ''), ('major', 'Blocks that are heavy:', ''), ('token_groups', 'Token groups:', '')) for x, v in dl[k].items()], unit='%', min=0, wide=True, sub='How much faster an expert is than a casual player, as one track setting changes.')])
    f = V('E08'); MN = F['format_names']
    add('formats', [dots('How long a championship takes', [dict(label=MN[k], pts=[pt(f['even'][k]['minutes']), pt(f['mixed'][k]['minutes'])], mark=k == 'first_to_10', note=f"{f['even'][k]['races_per_match']['mean']:.1f} races between equals") for k in f['even']], ['Equal players', 'Mixed group'], unit=' min', min=0, sub='With 25 s of screens between races, part of which is assumed.'),
                    dots('Races that no longer matter', [dict(label=MN[k], pts=[pt(f['even'][k]['hopeless_share']), pt(f['styles'][k]['hopeless_share'])], mark=k == 'first_to_10') for k in f['even']], ['Equal players', 'Mixed styles'], unit='%', min=0, sub='Share of player-races begun with less than a 5% chance of the title.'),
                    dots('Champion came from behind', [dict(label=MN[k], pts=[pt(f['even'][k]['champion_trailed_by_3']), pt(f['styles'][k]['champion_trailed_by_3'])], mark=k == 'first_to_10') for k in f['even']], ['Equal players', 'Mixed styles'], unit='%', min=0, sub='The winner was at least three points behind at some point. Not comparable for other point tables.'),
                    dict(type='lines', title='Length of the track', sub='Share of photo finishes, and of titles won after trailing by three points, between equals. Metro Madness is 680 m.', x=[f'{k} m' for k in f['length']], series=['Photo finish', 'Champion came from behind'], unit='%', min=0, rows=[dict(label=k, pts=[pt(x['photo_finish']), pt(x['champion_trailed_by_3'])]) for k, x in f['length'].items()])])
    n = V('E09'); NN = {'arrival': 'Counts on arrival', 'buffer_33': 'Two-tick buffer', 'buffer_50': 'Three-tick buffer', 'honour_100': 'Press time honoured'}; lp = n['late_press']; dr = V('E10'); DN = F['dropout_names']
    add('online', [dict(type='lines', title='What a connection costs an expert', sub='Seconds lost a race by round-trip time, for four ways of treating a press.', x=['50 ms', '100 ms', '150 ms', '200 ms'], series=list(NN.values()), unit=' s', min=0, rows=[dict(label=r, pts=[pt(n['expert'][f'{k}|{r}']['seconds_lost']) for k in NN]) for r in ('50', '100', '150', '200')]),
                   dict(type='lines', title='Which actions suffer from a late press', sub='Successes that survive when every press lands this much late.', x=[f'{k} ms' for k in lp], series=['Perfect dodges', 'Perfect slides'], unit='%', min=0, rows=[dict(label=k, pts=[[round(x[q], 3)] for q in ('dodge', 'slide')]) for k, x in lp.items()]),
                   dots('When somebody leaves', [dict(label=DN[k], pts=[pt(x['win'])]) for k, x in dr.items()], unit='%', zero=.25, min=0, sub='That player’s share of championships against three equals. An even share is 25%.')])
    q = V('E11'); add('solo', [dots(f'{a.split("_vs_")[0].capitalize()} with a companion', [dict(label=words(k.replace('|', ' x')) if k != 'alone' else 'Alone', pts=[pt(x['race_win'])], mark=k == 'alone') for k, x in d.items()], unit='%', zero=.25, min=0, sub=f'Races won against three {a.split("_vs_")[1]} AI rivals. x0.5, x1 and x2 are the strength of the help.') for a, d in q.items()])
    x = V('E12'); EN = F['exploit_names']; add('exploits', [dots(f'Against three {t}s' if t == 'expert' else 'Against three casual players', [dict(label=EN[k], pts=[pt(v['seconds'])], note=f"wins {v['win']['mean']*100:.0f}% of races") for k, v in sorted(x[t].items(), key=lambda q: -q[1]['seconds']['mean']) if k != 'hands_off'], unit=' s', zero=0, sub='Seconds a race gained by changing only this habit. Touching nothing at all is left out: it loses by far more.') for t in ('casual', 'expert')])
    w18 = V('E18'); levels = list(w18['casual']); AI = [dict(type='lines', title='Finding a fair fight', sub='Races won against three AI rivals, by their difficulty from 0 to 1. An even fight is 25%.', x=levels, series=[WHO[z] for z in w18], unit='%', min=0, rows=[dict(label=q, pts=[pt(w18[z][q]['win']) for z in w18]) for q in levels])]
    if 'E16' in L:
        r = V('E16'); log = L['E16']['log']; top = max(l['generation'] for l in log); st = [1, 2, 4, 6, 8, 12, 16, 24, 32]; st = [i for i in st if i <= min(max(l['generation'] for l in log if l['tier'] == z) for z in r)]; look = {(l['tier'], l['generation']): l for l in log}
        add('ai', AI + [dict(type='lines', title='Evolving better decisions', sub='Seconds by which the evolved player beats three ordinary players of the same skill, generation by generation, on training tracks.', x=[str(i) for i in st], series=[WHO[z] for z in r], unit=' s', rows=[dict(label=str(i), pts=[[round(look[(z, i)]['centre'], 3)] for z in r]) for i in st]),
                   dots('On tracks it has never seen', [dict(label=WHO[z], pts=[pt(v['validate']['win'])]) for z, v in r.items()], unit='%', zero=.25, min=0, sub='Races won against three ordinary players with the same hands.'),
                   dict(type='table', title='What evolution changed', wide=True, cols=['Habit'] + [f'{WHO[z]}: {y}' for z in r for y in ('before', 'after')], rows=[[HABIT[k]] + [f'{r[z][y][k]:.2f}' for z in r for y in ('before', 'genes')] for k in next(iter(r.values()))['genes']])])
    s = V('E15'); PN = F['people_names']; rows = lambda f: [dict(label=PN[k], pts=f(v), mark=k == 'as_assumed') for k, v in s.items()]
    z = V('E24'); st = list(z['no_handicap'])
    add('certainty', [dict(type='lines', title='If people are less steady', sub='Expert’s share of titles in a mixed group on Metro Madness, when every race time gets an extra random share. Our players already vary by about 1%. No cards.', x=[f'+{q}%' for q in st], series=['No handicap', 'Handicap 2%', 'Handicap 4%'], unit='%', min=0, rows=[dict(label=f'+{q}%', pts=[pt(z[h][q]['win_by_seat'][3]) for h in ('no_handicap', 'handicap_2', 'handicap_4')]) for q in st]), dots('Championships the expert wins', rows(lambda v: [pt(v['mixed|none']['win_by_seat'][3]), pt(v['mixed|pit_draft']['win_by_seat'][3])]), ['No cards', 'Pit draft'], unit='%', min=0, max=1, sub='Mixed group, under different assumptions about people.'),
                      dots('Cards', rows(lambda v: [pt(v['card_' + k]) for k in ('time_thief', 'perfect_runner', 'bubble_shield', 'super_spring')]), ['Time Thief', 'Perfect Runner', 'Bubble Shield', 'Super Spring'], unit=' s', zero=0, sub='Seconds a race each card is worth.'),
                      dots('Taking both Metro branches', rows(lambda v: [pt(v['metro_branches_gain'])]), unit=' s', zero=0, sub='Seconds gained over staying on the main road.'), dots('Expert over casual', rows(lambda v: [pt(v['skill_gap'])]), unit='%', zero=0, sub='How much faster the expert is without cards.')])
    if 'E17' in L:
        r = V('E17'); RN = F['recommended_rows']
        u = V('E21'); BN = F['bundle_names']; y = V('E22'); yl = L['E22']['log']; TN = F['target_names']
        u2 = lambda l, k: pt(u[l][k]['hopeless_share'])
        loop = [dict(type='table', title='What the self-running loop kept', wide=True, cols=['Round', 'Change', 'Distance from targets before', 'After'], rows=[[q['round'], ', '.join(f"{F['setting_names'][k]} {a:g} to {b:g}" for k, (a, b) in q['change'].items()), q['before'], q['after']] for q in yl if q['result'] == 'kept']),
                dict(type='table', title='Targets, today and two ways to meet them', wide=True, cols=['Target', 'Wanted', 'Today', 'Found by the loop', 'Picked by hand'], rows=[[TN[k][0], TN[k][1]] + [f"{y[z]['measures'][k]['mean'] * (1 if TN[k][2] == ' s' else 100):{'+.2f' if TN[k][2] == ' s' else '.1f'}}{TN[k][2]}" for z in ('today', 'found', 'hand_picked')] for k in TN])]
        mix = [dots('Who wins in a mixed group', [dict(label=BN[k], pts=[pt(x['win_by_seat'][i]) for i in range(4)], mark=k == 'today') for k, x in u['mixed'].items()], ['Beginner', 'Casual', 'Experienced', 'Expert'], unit='%', min=0, max=1, wide=True, sub='Share of championships on Metro Madness.'),
               dots('Races that no longer matter', [dict(label=BN[k], pts=[u2('mixed', k), u2('close', k)], mark=k == 'today') for k in u['mixed']], ['Mixed group', 'Two casual, two experienced'], unit='%', min=0, sub='Share of player-races begun with less than a 5% chance of the title.')]
        add('proposal', [dict(type='table', title='Today’s design and the proposal', wide=True, cols=['Measure', 'Group', 'Today', 'Proposal', 'Change', 'Seen in both halves'], rows=[[RN[k][0], gname, *(f"{v[z]['mean'] * (100 if RN[k][1] == '%' else 1):.{1 if RN[k][1] else 2}f}{RN[k][1]}" for z in ('now', 'new')), f"{v['change']['mean'] * (100 if RN[k][1] == '%' else 1):+.{1 if RN[k][1] else 2}f}", 'Yes' if v['verdict'] == 'confirmed' else 'No clear change'] for grp, gname in F['groups'].items() for k, v in F_rows(L, grp, RN) if k in F['show'][grp]])] + mix + loop)
    add('history', [dict(type='table', title='Every run behind this page', wide=True, cols=['Experiment', 'Question', 'Races', 'Seconds', 'Engine'], rows=[[L[k]['title'], L[k]['question'], f"{L[k]['races']:,}", L[k]['seconds'], L[k]['engine']] for k in sorted(L)])])
    total = sum(x['races'] for x in L.values()); doc = dict(head=F['head'], lede=F['lede'].replace('{races}', f'{total / 1e6:.1f} million'), sections=S, replays=json.loads((HERE / 'results/replays.json').read_text()), start=F.get('start', 0))
    txt = json.dumps(doc, separators=(',', ':'), ensure_ascii=False).replace('</', '<\\/'); (HERE / 'reports/dashboard.html').write_text((HERE / 'dashboard/template.html').read_text().replace('/*DATA*/null', txt)); print('reports/dashboard.html', len(txt) // 1024, 'KB,', f'{total:,} races')


def F_rows(L, grp, RN):
    """(measure, {now, new, change, verdict}) from the two halves of E17."""
    from .stats import excludes_zero
    a, b = (L['E17']['runs'][h]['data'][grp] for h in ('explore', 'validate'))
    for k in RN:
        if k in b:
            ok = excludes_zero(a[k]['change']) and excludes_zero(b[k]['change']) and a[k]['change']['mean'] * b[k]['change']['mean'] > 0; yield k, {**b[k], 'verdict': 'confirmed' if ok else ''}


if __name__ == '__main__':
    main()
