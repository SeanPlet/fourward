"""Plays the repository's recorded input scripts through the lab engine and compares every result
with what the Godot build measured and committed as evidence."""
import json
import sys
from pathlib import Path
from .tres import REPO, Obj, load, _P
from .course import load_game_course, compile_course
from .engine import add_course, play, HERE

EV = REPO / 'development/autonomy/evidence'
WIP = HERE / 'configs/godot_evidence'
ENGINE_TO_GODOT = {'finish_tick': 'finish_tick', 'granted': 'flow_granted', 'spent': 'flow_spent', 'boosts': 'boosts', 'overdrives': 'overdrives',
                   'mini_turbos': 'mini_turbos', 'cashouts': 'cashouts', 'skids': 'skids', 'multiplier_ticks': 'multiplier_ticks', 'meter_end': 'meter_end',
                   'powersteps': 'qualified', 'penalties': 'landing_penalties'}
TOL = 1e-6


def rows(path):
    return [json.loads(l) for l in Path(path).read_text().splitlines() if l.strip()]


def script(path):
    p = Path(path)
    return load(p.name, p.parent) if p.is_absolute() else load(str(path))


class Parity:
    def __init__(self):
        self.courses, self.rows = {}, []

    def course(self, name, tps):
        if (name, tps) not in self.courses:
            self.courses[name, tps] = add_course(compile_course(load_game_course(name), name), tps)
        return self.courses[name, tps]

    def compare(self, source, name, course, rate, scripts, want, over=None, slot=0):
        res, _ = play(self.course(course, rate), scripts, over, rate, first_slot=scripts[0].slot or 0 if len(scripts) == 1 else 0)
        got = res[slot]; bad = []; n = 0
        for k, g in ENGINE_TO_GODOT.items():
            if isinstance(want.get(g), (int, float)) and not isinstance(want.get(g), bool):
                n += 1
                if got[k] != want[g]:
                    bad.append(f'{k}: lab {got[k]:g}, Godot {want[g]:g}')
        if 'finish_fraction' in want:
            n += 1
            if abs(got['finish_fraction'] - want['finish_fraction']) > TOL:
                bad.append(f"finish_fraction: lab {got['finish_fraction']!r}, Godot {want['finish_fraction']!r}")
        for k, g in (('dodges', 'dodge'), ('slides', 'slide'), ('tricks', 'trick'), ('landings', 'landing')):
            p = want.get('perfect')
            if isinstance(p, dict):
                v = p.get('perfect_' + g, p.get(g, 0)); n += 1
                if got[k] != v:
                    bad.append(f'{k}: lab {got[k]:g}, Godot {v}')
        if 'hit_count' in want:
            n += 2
            if got['minor'] + got['major'] != want['hit_count'] or got['falls'] != want['fall_count']:
                bad.append('hits/falls differ')
        fd = abs(got['finish_fraction'] - want.get('finish_fraction', got['finish_fraction']))
        self.rows.append(dict(source=source, script=name, rate=rate, course=course, values=n, equal=not bad, differences=bad, fraction_error=fd,
                              lab_seconds=got['seconds']))

    def run(self):
        g = 'resources/maps/greybox_scripts/'
        for f in ('02-status-docs/finish_runs.jsonl', '01-race-simulation/finish_runs_120.jsonl', '01-race-simulation/finish_runs_wrong_speed.jsonl'):
            for d in rows(EV / f):
                if 'finish_tick' in d and d.get('course') == 'greybox_01':
                    self.compare(f, d['script'], 'greybox_01', d['tick_rate'], [script(f"{g}{d['script']}.tres")], d, {'base_speed_mps': d['base_speed_mps']})
        for d in rows(EV / '02-status-docs/skill_comparison.jsonl'):
            if 'finish_tick' in d and d.get('configuration') == 'baseline':
                nm = d.get('script') or d.get('run_name') or d.get('line')
                nm = nm if str(nm).startswith('skill') else 'skill_' + str(nm)
                self.compare('02-status-docs/skill_comparison.jsonl', nm, 'greybox_01', d['rate'] if 'rate' in d else d['tick_rate'], [script(f'{g}{nm}.tres')], d)
        for d in rows(WIP / 'route_comparison.jsonl'):
            if d.get('line') == 'run' and (WIP / f"{d['script']}.tres").exists() and d['run'] == 1:
                self.compare('03-route-runs/route_comparison.jsonl', d['script'], 'metro_phase03', d['rate'], [script(WIP / f"{d['script']}.tres")], d,
                             {'base_speed_mps': d['recorded_speed_mps']})
        return self.rows


def main():
    out = Parity().run()
    for r in out:
        print(('ok  ' if r['equal'] else 'DIFF'), f"{r['rate']:3d}", r['script'].ljust(18), f"{r['values']:2d} values", f"frac err {r['fraction_error']:.1e}", r['source'], '; '.join(r['differences'][:6]))
    ok = sum(r['equal'] for r in out)
    print(f'PARITY {ok}/{len(out)} runs equal, {sum(r["values"] for r in out)} values compared')
    return out


if __name__ == '__main__':
    sys.exit(0 if all(r['equal'] for r in main()) else 1)
