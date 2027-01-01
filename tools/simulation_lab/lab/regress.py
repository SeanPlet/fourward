"""Regression check for the whole lab: python3 -m lab.regress save | check

'save' copies the means and intervals of every experiment to results/reference.json. 'check' compares the
current results with them and lists every measure that moved by more than both runs' luck explains, with the
threshold raised for the number of comparisons. Exit code 1 if anything moved."""
import json
import math
import sys
from .engine import HERE
from .stats import Z, bonferroni_z

REF = HERE / 'results/reference.json'


def walk(x, path=''):
    if isinstance(x, dict):
        if {'mean', 'lo', 'hi', 'n'} <= set(x):
            yield path, x
        else:
            for k, v in x.items():
                yield from walk(v, f'{path}/{k}')
    elif isinstance(x, list):
        for i, v in enumerate(x):
            yield from walk(v, f'{path}/{i}')


def collect():
    out = {}
    for p in sorted((HERE / 'results').glob('E*.json')):
        d = json.loads(p.read_text())
        for k, v in walk(d['runs']['validate']['data'], d['id']):
            out[k] = [round(v['mean'], 6), round(v['hi'] - v['mean'], 6) if v['hi'] == v['hi'] else 0]
    return out


def main(argv):
    now = collect()
    if argv[:1] == ['save']:
        REF.write_text(json.dumps(now, separators=(',', ':'))); print('saved', len(now), 'measures'); return 0
    ref = json.loads(REF.read_text()); both = [k for k in now if k in ref]; z = bonferroni_z(max(1, len(both))) / Z; moved = []
    for k in both:
        (a, ha), (b, hb) = ref[k], now[k]; h = math.hypot(ha, hb) * z
        if abs(b - a) > max(h, 1e-9):
            moved.append((abs(b - a) / max(h, 1e-9), k, a, b))
    for _, k, a, b in sorted(moved, reverse=True)[:40]:
        print(f'MOVED {k}: {a:g} -> {b:g}')
    print(f'{len(both)} measures compared, {len(moved)} moved'); return 1 if moved else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
