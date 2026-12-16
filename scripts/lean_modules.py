"""Order project modules from their imports, without rebuilding shared Mathlib."""
from pathlib import Path
import json
import re
import sys


def without_comments(source):
    out = []
    depth = index = 0
    while index < len(source):
        pair = source[index:index + 2]
        if pair == '/-':
            depth += 1
            index += 2
        elif depth and pair == '-/':
            depth -= 1
            index += 2
        elif depth:
            index += 1
        elif pair == '--':
            end = source.find('\n', index)
            index = len(source) if end < 0 else end
        else:
            out.append(source[index])
            index += 1
    if depth:
        raise ValueError('Unclosed Lean comment')
    return ''.join(out)


def programme_namespaces(lean):
    path = Path(lean) / 'programs.json'
    value = json.loads(path.read_text()) if path.exists() else {'namespaces': {'janus': 'JanusAudit'}}
    roots = value.get('namespaces', {})
    if not roots or any(not re.fullmatch(r'[A-Z][A-Za-z0-9_]*', name) for name in roots.values()) or len(set(roots.values())) != len(roots):
        raise ValueError('Invalid programme namespaces')
    return roots


def declared_theorems(source):
    """Conservative namespace-aware inventory; unsupported syntax fails closed."""
    scope, implicit_file_sections, names = [], [], set()
    for line in without_comments(source).splitlines():
        start = re.match(r'^\s*(?:noncomputable\s+)?(namespace|section)(?:\s+([A-Za-z_][A-Za-z0-9_.]*))?\s*$', line)
        if start:
            if start[1] == 'namespace' and not start[2]:
                raise ValueError('Unnamed namespace')
            implicit_file_sections.append(start[1] == 'section' and not start[2] and
                line.lstrip().startswith('noncomputable ') and not any(scope))
            scope.append(start[2] if start[1] == 'namespace' else None)
            continue
        if re.match(r'^\s*end(?:\s+[A-Za-z_][A-Za-z0-9_.]*)?\s*$', line):
            if not scope:
                raise ValueError('Unbalanced namespace/section')
            scope.pop()
            implicit_file_sections.pop()
            continue
        cleaned = re.sub(r'^\s*@\[[^\]]*\]\s*', '', line)
        if re.match(r'^\s*(?:(?:private|protected|noncomputable)\s+)?(?:theorem|lemma)\b', cleaned):
            declaration = re.match(r'^\s*(?:theorem|lemma)\s+([A-Za-z_][A-Za-z0-9_\'.]*)\b', cleaned)
            if not declaration:
                raise ValueError('Unsupported theorem declaration syntax; explicit public audited declaration required')
            name = '.'.join([s for s in scope if s] + [declaration[1]])
            if name in names:
                raise ValueError('Duplicate theorem: ' + name)
            names.add(name)
    if scope and not all(implicit_file_sections):
        raise ValueError('Unclosed namespace/section')
    return names


def modules(lean):
    lean = Path(lean)
    roots = programme_namespaces(lean)
    enabled = [name for name in roots.values() if (lean/(name+'.lean')).is_file()]
    files = [path for name in roots.values() for path in
             ([lean/(name+'.lean')] if (lean/(name+'.lean')).is_file() else []) + sorted((lean/name).rglob('*.lean'))]
    sources = {str(p.relative_to(lean).with_suffix('')).replace('/', '.'): p for p in files}
    result, active, done = [], set(), set()

    def visit(name):
        if name in done:
            return
        if name in active:
            raise ValueError('Cyclic project import: ' + name)
        if name not in sources:
            raise ValueError('Missing project module: ' + name)
        active.add(name)
        for line in without_comments(sources[name].read_text()).splitlines():
            if re.match(r'^\s*import\s+', line):
                for dependency in line.split()[1:]:
                    if dependency.split('.')[0] in roots.values():
                        visit(dependency)
        active.remove(name)
        done.add(name)
        result.append(name.replace('.', '/'))

    for name in enabled:
        visit(name)
    if done != set(sources):
        raise ValueError('Project modules not imported by a programme root: ' + ', '.join(sorted(set(sources) - done)))
    return result


if __name__ == '__main__':
    print('\n'.join(modules(sys.argv[1])))
