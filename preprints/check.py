"""Cross-check study translations, Lean declarations and local documentation links."""
from pathlib import Path
import json
import re

root = Path(__file__).resolve().parents[1]
docs = root / 'docs'
preprints = root / 'preprints'
studies = docs / 'programs/enincacrypto'


def require(condition, label):
    if not condition:
        raise ValueError(label)


def formulas(text):
    return re.findall(r'\$\$(.*?)\$\$|\$([^\n$]+)\$', text, re.S)


def lean_links(text):
    return re.findall(r'\]\(([^)]+\.lean)#L(\d+)\)', text)


def declarations(path):
    names = []
    for link, number in lean_links(path.read_text()):
        line = (path.parent / link).read_text().splitlines()[int(number) - 1]
        match = re.match(r'theorem (\w+)', line)
        require(match, f'{path}: stale link {link}#L{number}')
        names.append((Path(link).name, match[1]))
    return sorted(names)


for n in range(1, 6):
    fr = (studies / f'EC-{n:02}.md').read_text()
    en = (studies / f'EC-{n:02}.en.md').read_text()
    require(formulas(fr) == formulas(en), f'EC-{n:02}: translated formulas differ')
    require(lean_links(fr) == lean_links(en), f'EC-{n:02}: translated proof links differ')

groups = json.loads((root / 'lean/declarations.json').read_text())['groups']
all_names = [(Path(g['file']).name, d.split('.')[-1]) for g in groups for d in g['declarations']]
for name in ['CATALOGUE.md', 'CATALOGUE.en.md']:
    require(declarations(docs / name) == sorted(all_names), name)
guide = preprints / 'uniform-thresholds-and-mean-cost/proof-guide.md'
selected = [(Path(g['file']).name, d.split('.')[-1]) for g in groups
            if g.get('study') in {'EC-01', 'EC-02', 'EC-03', 'EC-04'} for d in g['declarations']]
require(len(selected) == 9 and declarations(guide) == sorted(selected), 'Study proof guide')

for page in [*root.glob('README*.md'), *docs.rglob('*.md'), *preprints.rglob('*.md')]:
    for link in re.findall(r'\]\(([^)]+)\)', page.read_text()):
        if not link.startswith(('https://', '#')):
            require((page.parent / link.split('#')[0]).exists(), f'{page}: broken link {link}')
print(f'Bilingual study formulas, 9 proof links and both catalogues ({len(all_names)} results) checked.')

require(formulas((docs/'BITCOIN.md').read_text()) == formulas((docs/'BITCOIN.en.md').read_text()), 'Bitcoin formulas')
for lang, ext in [('', '.fr'), ('.en', '')]:
    note=(studies/f'EC-05{lang}.md').read_text()
    tex=(preprints/'total-variation'/f'paper{ext}.tex').read_text()
    def math_content(text):
        return [(a.strip(),b.strip()) for a,b in formulas(text)]
    require(len(formulas(note))>15 and math_content(note)==math_content(tex.replace(r'\[','$$').replace(r'\]','$$')), 'EC-05 TeX parity')

# Compare both public diagrams with the verified corpus on every CI run.
import runpy
runpy.run_path(str(root/'scripts/graphs.py'))['check']()
runpy.run_path(str(root/'preprints/program_index.py'))['check']()
