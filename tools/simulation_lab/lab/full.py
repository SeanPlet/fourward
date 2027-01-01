"""Everything, in order, from nothing: python3 -m lab.full [scale]. About 20 minutes at 0.5 on four cores."""
import subprocess
import sys

scale = sys.argv[1] if len(sys.argv) > 1 else '0.5'
REST = 'E01 E17 E03 E04 E07 E08 E05 E06 E09 E10 E11 E12 E13 E14 E15 E18 E19 E20 E21 E23 E24'.split()
for cmd in (['experiments', 'E02', '--scale', scale], ['rate'], ['experiments', *REST, '--scale', scale], ['evolve', '1.5'], ['cycle', '4'], ['replay'], ['parity']):
    print('>', ' '.join(cmd), flush=True); r = subprocess.run([sys.executable, '-m', 'lab.' + cmd[0], *cmd[1:]])
    if r.returncode:
        sys.exit(f'failed: {cmd}')
print('ALL DONE')
