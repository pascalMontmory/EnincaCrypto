#!/usr/bin/env python3
"""Recompile every published module and audit every theorem's axioms.

Run after `cd lean && lake exe cache get`. Python standard library only.
Explicit dependency paths support an already prepared, pinned offline cache.
"""
import argparse
import collections
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from lean_modules import declared_theorems, modules, without_comments

ROOT = Path(__file__).resolve().parents[1]
LEAN = ROOT / 'lean'
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def inventory():
    paths = sorted(LEAN.glob('*.lean'))
    roots = json.loads((LEAN / 'programs.json').read_text())['namespaces']
    for namespace in roots.values():
        paths.extend(sorted((LEAN / namespace).rglob('*.lean')))
    names = set()
    for path in paths:
        text = path.read_text()
        clean = without_comments(text)
        if re.search(r'\b(sorry|admit|axiom|native_decide|unsafe)\b|debug\.skipKernelTC', clean):
            raise ValueError(f'Forbidden proof escape in {path.relative_to(ROOT)}')
        found = declared_theorems(text)
        if names & found:
            raise ValueError('Duplicate theorem names')
        names.update(found)
    audit = re.findall(r'^#print axioms (\S+)$', (LEAN / 'Audit.lean').read_text(), re.M)
    mapping = json.loads((LEAN / 'declarations.json').read_text())
    mapped = [n for g in mapping['groups'] for n in g['declarations']]
    if set(audit) != names or len(audit) != len(names):
        raise ValueError('Incomplete axiom audit')
    if set(mapped) != names or len(mapped) != len(names):
        raise ValueError('Incomplete public theorem catalogue')
    paths += [LEAN / name for name in ['lean-toolchain', 'lake-manifest.json', 'programs.json', 'declarations.json']]
    paths += sorted((ROOT / 'scripts').glob('*.py'))
    return names, {str(p.relative_to(ROOT)): sha(p) for p in paths}


def parse_axioms(output, expected):
    items = [(n, [a.strip() for a in raw.split(',') if a.strip()])
             for n, raw in re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", output)]
    items += [(n, []) for n in re.findall(r"'([^']+)' does not depend on any axioms", output)]
    if len(items) != len(expected) or {n for n, _ in items} != expected:
        raise ValueError('Missing, duplicate or unexpected axiom reports')
    for name, axioms in items:
        if set(axioms) - ALLOWED:
            raise ValueError(f'Unapproved axioms for {name}: {axioms}')
    return dict(items)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lean', help='Lean executable; default: lake env lean')
    parser.add_argument('--dependency-path', help='Colon-separated pinned dependency object directories; never project objects')
    parser.add_argument('--packages-dir', type=Path, default=LEAN / '.lake/packages')
    parser.add_argument('--preflight-only', action='store_true')
    args = parser.parse_args()
    expected, hashes = inventory()
    ordered = modules(LEAN)
    print(f'Inventory: {len(expected)} theorems, {len(ordered)} modules', flush=True)
    if args.preflight_only:
        return
    command = [args.lean] if args.lean else ['lake', 'env', 'lean']
    version = subprocess.check_output(command + ['--version'], cwd=LEAN, text=True).strip()
    if 'version 4.8.0,' not in version or 'commit df668f00e6c0' not in version:
        raise ValueError('Unexpected Lean compiler version')
    manifest = json.loads((LEAN / 'lake-manifest.json').read_text())
    dependencies = []
    for package in manifest['packages']:
        path = args.packages_dir / package['name']
        revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=path, text=True).strip()
        if revision != package['rev']:
            raise ValueError(f'Dependency revision mismatch: {package["name"]}')
        subprocess.run(['git', 'diff', '--quiet', 'HEAD', '--'], cwd=path, check=True)
        dependencies.append({'name': package['name'], 'revision': revision})
    if args.dependency_path:
        dep_paths = args.dependency_path.split(os.pathsep)
    else:
        dep_paths = [str(path.resolve()) for p in manifest['packages']
                     if (path := args.packages_dir / p['name'] / '.lake/build/lib').is_dir()]
    # Project imports must resolve only to the new outputs created below.
    namespaces = json.loads((LEAN / 'programs.json').read_text())['namespaces'].values()
    for directory in dep_paths:
        path = Path(directory)
        if not path.is_dir():
            raise ValueError('Missing dependency object directory')
        for namespace in namespaces:
            if (path / namespace).exists() or (path / (namespace + '.olean')).exists():
                raise ValueError('Dependency path contains cached project objects')
    build_parent = ROOT / '.verification-build'
    build_parent.mkdir(exist_ok=True)
    build = Path(tempfile.mkdtemp(prefix='run-', dir=build_parent))
    environment = dict(os.environ, LEAN_PATH=os.pathsep.join([str(build), *dep_paths]))
    # Resolve Lean once, so Lake cannot overwrite the isolated LEAN_PATH.
    prefix = subprocess.check_output(command + ['--print-prefix'], cwd=LEAN, text=True).strip()
    compiler = str(Path(prefix) / 'bin/lean')
    result = {'schema_version': 1, 'started_at': now(), 'status': 'failed',
              'lean_version': version, 'compiler_sha256': sha(Path(compiler)),
              'dependencies': dependencies, 'source_hashes': hashes,
              'theorem_count': len(expected), 'module_count': len(ordered),
              'compiled_modules': [], 'command': 'python3 scripts/verify.py',
              'dependency_mode': 'explicit pinned offline cache' if args.dependency_path else 'pinned Lake packages'}
    out = ROOT / 'verification'
    out.mkdir(exist_ok=True)
    try:
        with (out / 'build.log').open('w') as log:
            log.write(version + '\n')
            for index, name in enumerate(ordered, 1):
                target = build / (name + '.olean')
                target.parent.mkdir(parents=True, exist_ok=True)
                label = f'[{index}/{len(ordered)}] {name}.lean'
                print(label, flush=True)
                log.write(label + '\n'); log.flush()
                subprocess.run([compiler, '-j2', '-DwarningAsError=true', '-o', str(target), name + '.lean'],
                               cwd=LEAN, env=environment, stdout=log, stderr=subprocess.STDOUT, check=True)
                result['compiled_modules'].append(name)
            print('Auditing all theorem axioms...', flush=True)
            audit = subprocess.run([compiler, '-j2', '-DwarningAsError=true', 'Audit.lean'],
                                   cwd=LEAN, env=environment, capture_output=True, text=True, check=True)
            log.write(audit.stdout + audit.stderr)
        axioms = parse_axioms(audit.stdout, expected)
        if inventory()[1] != hashes:
            raise ValueError('Sources changed during verification')
        (out / 'axioms.txt').write_text(audit.stdout)
        result.update(status='passed', exit_code=0, axioms=axioms,
                      object_sha256={n: sha(build / (n + '.olean')) for n in ordered})
        print(f'PASS: {len(expected)} theorem axiom reports; all modules freshly compiled.', flush=True)
    except Exception as error:
        result.update(exit_code=1, error=str(error))
        raise
    finally:
        result['finished_at'] = now()
        (out / 'latest.json').write_text(json.dumps(result, indent=2, ensure_ascii=False) + '\n')


if __name__ == '__main__':
    main()
