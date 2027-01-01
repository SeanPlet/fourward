"""Reads the game's own Godot text resources (.tres), so the lab and the game share one source of
truth. Covers the subset of the format that the repository uses."""
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]


class Obj(dict):
    """A resource: its properties, plus `_script` (the class file) when it has one."""
    def __getattr__(self, k):
        try:
            return self[k]
        except KeyError as e:
            raise AttributeError(k) from e

    def __setattr__(self, k, v):
        self[k] = v


_cache = {}
_defaults = {}
_TOKEN = re.compile(r'\s*(?:(&?"(?:[^"\\]|\\.)*")|(-?(?:\d+\.?\d*(?:e[+-]?\d+)?|inf)|nan)|([A-Za-z_]\w*)|(.))', re.S)


class _P:
    def __init__(self, text, ext, sub):
        self.t, self.i, self.ext, self.sub = text, 0, ext, sub

    def next(self):
        m = _TOKEN.match(self.t, self.i)
        self.i = m.end()
        return m.lastindex, m.group(m.lastindex)

    def peek(self):
        m = _TOKEN.match(self.t, self.i)
        return m.group(m.lastindex) if m else None

    def value(self):
        k, w = self.next()
        if k == 1:
            return w[w.index('"') + 1:-1].replace('\\"', '"')
        if k == 2:
            return float(w) if any(c in w for c in '.ein') else int(w)
        if k == 3:
            if w in ('true', 'false', 'null'):
                return {'true': True, 'false': False, 'null': None}[w]
            if self.peek() == '[':  # Array[Type]([...])
                self.next(); d = 1
                while d:
                    _, x = self.next(); d += (x == '[') - (x == ']')
            self.next()  # (
            args = self.items(')')
            if w == 'ExtResource':
                return self.ext.get(args[0])
            if w == 'SubResource':
                return self.sub[args[0]]
            if w in ('Array', 'PackedStringArray'):
                return args[0] if w == 'Array' and args else args
            if w.startswith('Packed'):
                return args
            return (w, args)
        if w == '[':
            return self.items(']')
        if w == '{':
            out = {}
            while self.peek() != '}':
                a = self.value(); self.next(); out[a] = self.value()
                if self.peek() == ',':
                    self.next()
            self.next()
            return out
        raise ValueError(w)

    def items(self, end):
        out = []
        while self.peek() != end:
            out.append(self.value())
            if self.peek() == ',':
                self.next()
        self.next()
        return out


def script_defaults(path):
    """The @export defaults of a script: a .tres leaves a default value out."""
    if path in _defaults:
        return _defaults[path]
    out = {}
    text = (REPO / path).read_text()
    enums = {}
    for m in re.finditer(r'^enum (\w+) \{([^}]*)\}', text, re.M):
        for i, n in enumerate(x.strip() for x in m.group(2).split(',') if x.strip()):
            enums[f'{m.group(1)}.{n}'] = i
    for m in re.finditer(r'^@export(?:_\w+(?:\([^)]*\))?)? var (\w+): ([\w\[\]\.]+) = (.+)$', text, re.M):
        raw = m.group(3).strip()
        if raw in enums:
            out[m.group(1)] = enums[raw]
            continue
        try:
            v = _P(raw, {}, {}).value()
            out[m.group(1)] = v[0] if isinstance(v, list) and len(v) == 1 and isinstance(v[0], list) else v
        except Exception:
            out[m.group(1)] = None
    _defaults[path] = out
    return out


def load(path, root=REPO):
    path = path.replace('res://', '')
    key = (str(root), path)
    if key in _cache:
        return _cache[key]
    text = (Path(root) / path).read_text()
    ext, sub, main = {}, {}, None
    parts = re.split(r'^(?=\[(?:gd_resource|ext_resource|sub_resource|resource)\b)', text, flags=re.M)
    for part in parts:
        head, _, body = part.partition('\n')
        if head.startswith('[ext_resource'):
            kind = re.search(r'type="(\w+)"', head).group(1)
            p = re.search(r'path="([^"]+)"', head).group(1)
            i = re.search(r' id="([^"]+)"', head).group(1)
            ext[i] = ('script', p.replace('res://', '')) if kind == 'Script' else load(p, root)
        elif head.startswith('[sub_resource') or head.startswith('[resource'):
            o = Obj()
            pos = 0
            while True:
                m = re.compile(r'\s*([A-Za-z_]\w*) = ').match(body, pos)
                if not m:
                    break
                q = _P(body, ext, sub); q.i = m.end()
                o[m.group(1)] = q.value(); pos = q.i
            s = o.pop('script', None)
            if s:
                full = Obj({k: (list(v) if isinstance(v, list) else v) for k, v in script_defaults(s[1]).items()})
                full.update(o); full['_script'] = s[1]; o = full
            if head.startswith('[sub_resource'):
                sub[re.search(r' id="([^"]+)"', head).group(1)] = o
            else:
                main = o
    _cache[key] = main
    return main
