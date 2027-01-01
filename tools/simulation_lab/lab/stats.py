"""Small statistics kit: means with intervals, paired differences, clustered by match."""
import numpy as np
Z = 1.959964


def mean_ci(x):
    x = np.asarray(x, float); n = len(x); m = x.mean(); s = x.std(ddof=1) / np.sqrt(n) if n > 1 else float('nan')
    return dict(mean=float(m), lo=float(m - Z * s), hi=float(m + Z * s), n=int(n))


def by_match(rows, value):
    """One number per match: the mean of value over that match's rows. Races of a match share skills and
    builds, so intervals must be taken over matches, never over rows."""
    m = rows.match.astype(int); k = m.max() + 1; s = np.bincount(m, value, k); c = np.bincount(m, minlength=k); return s[c > 0] / c[c > 0]


def match_ci(rows, value):
    return mean_ci(by_match(rows, np.asarray(value, float)))


def paired(a, b):
    """b minus a, match by match, for two batches of the same seed and line-ups."""
    return mean_ci(np.asarray(b, float) - np.asarray(a, float))


def excludes_zero(c):
    return c['lo'] > 0 or c['hi'] < 0


def fmt(c, d=3, pct=False):
    k = 100 if pct else 1; u = '%' if pct else ''
    return f"{c['mean']*k:.{d}f}{u} [{c['lo']*k:.{d}f}, {c['hi']*k:.{d}f}]"


def bonferroni_z(tests, alpha=.05):
    """Critical value when `tests` comparisons are made at once (normal quantile by bisection)."""
    import math
    p = 1 - alpha / tests / 2; lo, hi = 0., 10.
    for _ in range(80):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if .5 * math.erfc(-mid / math.sqrt(2)) < p else (lo, mid)
    return lo
