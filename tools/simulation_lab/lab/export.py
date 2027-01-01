"""Writes the lab's numbers as Godot-readable JSON: python3 -m lab.export

export/current.json      what the game and the design pack say today, as the lab reads them
export/recommended.json  the same document with the lab's proposals (configs/recommended.json) applied
Names of movement and FLOW values are the property names of the game's own resources."""
import json
from .engine import ARCH, CARDS, HERE, PACK_ODDS, engine_source_id, game_tunables, load_ratings


def document(rec):
    t = game_tunables(); p = rec or {}
    return dict(schema=1, kind='recommended' if rec else 'current', engine=engine_source_id(), note='Simulation output. Values are hypotheses until people have played them.',
                tunables={k: v for k, v in t.items() if not k.startswith('x_')} | p.get('tunables', {}),
                scoring=dict(points_by_place=[3, 2, 1, 0], target_points=10, target_options=[5, 10, 15, 20], finish_grace_seconds=12, tie_break='total points, then latest finishing order') | p.get('scoring', {}),
                catch_up=dict(system='pit_draft', offers_by_place=[0, 2, 3, 4], rarity_weights_by_place={str(i + 1): dict(zip(('common', 'rare', 'epic', 'legendary'), o)) for i, o in enumerate(PACK_ODDS)}, in_race_assist=None) | p.get('catch_up', {}),
                disruption=dict(seconds_min=.3, seconds_max=.6, immunity_seconds=1.0) | p.get('disruption', {}),
                power_ups=[{k: c[k] for k in ('id', 'name', 'rarity', 'type', 'max_stack', 'category', 'simulated')} | dict(lab_rating=load_ratings().get(c['id'])) | p.get('power_ups', {}).get(c['id'], {}) for c in CARDS if rec or not c['proposal']],
                ai_personalities={k: v for k, v in ARCH.items()} | p.get('ai_personalities', {}), ai_difficulty=p.get('ai_difficulty', {}), track_rules=p.get('track_rules', {}), network=p.get('network', {}))


def main():
    rec = json.loads((HERE / 'configs/recommended.json').read_text()) if (HERE / 'configs/recommended.json').exists() else None
    for name, d in (('current', document(None)), ('recommended', document(rec) if rec else None)):
        if d:
            (HERE / f'export/{name}.json').write_text(json.dumps(d, indent=1)); print('wrote', f'export/{name}.json')


if __name__ == '__main__':
    main()
