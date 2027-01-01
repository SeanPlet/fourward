"""Turns E02's exploration half into the ratings that drafting players use: python3 -m lab.rate"""
import json
from .engine import HERE


def main():
    y = json.loads((HERE / 'results/E02_cards.json').read_text())['runs']['explore']['data']
    R = {c: (y['experienced'][c]['edge']['mean'] + y['under_fire'][c]['edge']['mean']) / 2 for c in y['expert'] if c[0] != '_'}; m = max(R.values())
    (HERE / 'configs/card_ratings.json').write_text(json.dumps({'_about': 'How good an informed player thinks each card is: the seconds-per-race edge measured in E02 (exploration half only), scaled so that the best card is 1.5. Drafting players add their own taste and error.', 'ratings': {k: round(1.5 * v / m, 3) for k, v in R.items()}}, indent=1))
    print('rated', len(R), 'cards')


if __name__ == '__main__':
    main()
