"""Reproduce the two public views from typed, reviewed graph data."""
from pathlib import Path
import hashlib, json, re

ROOT = Path(__file__).resolve().parents[1]
def require(test, message):
    if not test:
        raise ValueError(message)

def load(path):
    return json.loads((ROOT/path).read_bytes())

def inventory(data):
    report = load('verification/latest.json')
    require(report['status']=='passed' and report['exit_code']==0, 'Lean report')
    for path, digest in report['source_hashes'].items():
        require(path.startswith(('lean/','scripts/')) and '..' not in path and
                hashlib.sha256((ROOT/path).read_bytes()).hexdigest()==digest, path)
    names = {}
    counts = {}
    for group in load('lean/declarations.json')['groups']:
        path = group['file']
        module = Path(path).stem
        require(module not in counts and path in report['source_hashes'] and
                re.fullmatch('[A-Za-z][A-Za-z0-9_]*',module), path)
        counts[module] = len(group['declarations'])
        for name in group['declarations']:
            require(name not in names and re.fullmatch(r'[A-Za-z0-9_.]+',name),name)
            names[name] = path
    require(len(names)==report['theorem_count'] and names.keys()==report['axioms'].keys(), 'theorem set')
    require(all(set(v)<={'Classical.choice','Quot.sound','propext'} for v in report['axioms'].values()),'axioms')
    require(set(data)=={'historical','reviewed','uses','axes'},'schema')
    historical = sorted(n for n,p in names.items() if p.startswith('lean/ECDLP/') or p=='lean/EnincaCrypto/Uniformity.lean')
    require(historical==data['historical'] and len(historical)==48,'historical corpus')
    require(set(data['reviewed'])==names.keys()-set(historical),'reviewed corpus')
    axes = ['EC-B%02d'%i for i in range(1,8)]
    require(data['axes']==axes and set(data['reviewed'].values())<=set(axes+['EC-01','EC-02','EC-03','EC-04']),'axis')
    require(data['uses']==sorted(set_as_lists(data['uses'])),'duplicate uses')
    for a,b in data['uses']:
        require(a!=b and a in data['reviewed'] and b in data['reviewed'],'invalid dependency')
        require(re.search(r'\b'+re.escape(b.split('.')[-1])+r'\b',(ROOT/names[a]).read_text()),'missing reference')
    return names, counts

def set_as_lists(rows):
    return [list(row) for row in set(map(tuple,rows))]

def render(data, names, counts, en):
    def tr(fr,eng):
        return eng if en else fr
    suffix = '.en' if en else ''
    titles = dict(re.findall(r'^\| (EC-B\d\d) \| ([^|]+?) \|', (ROOT/f'docs/BITCOIN{suffix}.md').read_text(),re.M))
    require(sorted(titles)==data['axes'],'Bitcoin axes')
    lab = data['reviewed']
    rows = ['# '+tr('EnincaCrypto · Graphes de recherche','EnincaCrypto · Research graphs'),
            '[Français](GRAPHES.md) · [English](GRAPHES.en.md) · [Lean](CATALOGUE'+suffix+'.md) · [JSON](graph.json)',
            tr('Les nombres comptent des théorèmes. Ils ne mesurent ni la sécurité de Bitcoin ni le degré de résolution d’une question.',
               'Counts refer to theorems. They measure neither Bitcoin security nor how close a question is to resolution.')]
    def diagram(title, text, lines):
        require(lines and all(re.fullmatch(r'[A-Za-z0-9]+(?:\["[^"\[\]<>\n]*"\]| --> [A-Za-z0-9]+)',l) for l in lines),'unsafe label')
        rows.extend(['## '+title,text,'```mermaid\nflowchart TB\n  '+'\n  '.join(lines)+'\n```'])
    lines = ['P["Bitcoin"]']
    for i,axis in enumerate(data['axes']):
        n = list(lab.values()).count(axis)
        label = f'{axis} · {titles[axis]} · {n}'
        lines.extend([f'A{i}["{label}"]',f'P --> A{i}'])
    diagram(tr('1. Les sept axes','1. Seven research areas'),
            tr('Chaque branche indique le nombre de preuves rattachées explicitement à cet axe. Zéro signifie qu’aucune preuve du registre ne lui est rattachée.',
               'Each branch counts proofs explicitly linked to that area. Zero means no registered proof is linked to it.'),lines)
    lines = [f'T["Lean · {len(names)}"]',tr('H["Corpus historique · 48"]','H["Historical corpus · 48"]'),
             'R["'+tr('Résultats intégrés','Integrated results')+f' · {len(lab)}"]','T --> H','T --> R']
    for i,key in enumerate(sorted(set(lab.values()))):
        lines.extend([f'G{i}["{key} · {list(lab.values()).count(key)}"]',f'R --> G{i}'])
    diagram(tr('2. Du corpus initial aux résultats intégrés','2. From the initial corpus to integrated results'),
            tr('Le corpus initial réunit 44 résultats historiques et 4 sur l’uniformité. Les ajouts du laboratoire passent par deux relectures et une validation Lean. [Historique](REVUE.md)',
               'The initial corpus includes 44 historical results and 4 on uniformity. Laboratory additions undergo two reviews and Lean validation. [History](REVUE.en.md)'),lines)
    nodes = sorted({n for pair in data['uses'] for n in pair})
    lines = [f'D{i}["{n.split(".")[-1]}"]' for i,n in enumerate(nodes)]
    lines += [f'D{nodes.index(a)} --> D{nodes.index(b)}' for a,b in data['uses']]
    diagram(tr('3. Dépendances documentées','3. Documented dependencies'),
            tr('La flèche va du théorème vers le résultat utilisé. Seuls les liens « utilise » du registre sont représentés. Les imports de fichiers ne suffisent pas à établir ce lien.',
               'Arrows point from a theorem to a result it uses. Only explicit registry links are shown. File imports alone do not establish this relation.'),lines)
    rows.append('\n'.join(f'- [{n}](../{names[n]})' for n in nodes))
    modules = sorted({Path(names[n]).stem for n,k in lab.items() if k=='EC-B05'})
    lines = ['C["EC-B05 · Consensus"]']
    for i,m in enumerate(modules):
        n = sum(k=='EC-B05' and Path(names[t]).stem==m for t,k in lab.items())
        lines.extend([f'M{i}["{m} · {n}"]',f'C --> M{i}'])
    diagram(tr('4. Consensus et confirmations','4. Consensus and confirmations'),
            tr('Les branches regroupent les résultats par module. Les preuves portent sur des modèles finis. Elles ne donnent pas la probabilité de réorganisation du réseau. [Notes et hypothèses](../preprints/README.md#bitcoin--consensus)',
               'Branches group results by module. Proofs concern finite models. They do not give a network reorganisation probability. [Studies and assumptions](../preprints/README.md#bitcoin--consensus)'),lines)
    rows.append(' · '.join(f'[{m}](../{next(p for p in names.values() if Path(p).stem==m)})' for m in modules))
    rows.append('[Bitcoin](BITCOIN'+suffix+'.md) · [Lean 4](../verification/latest.json) · [Audit](../verification/axioms.txt)')
    return '\n\n'.join(rows)+'\n'

def check(write=False):
    data = load('docs/graph.json')
    names, counts = inventory(data)
    for en,path in enumerate(('docs/GRAPHES.md','docs/GRAPHES.en.md')):
        text = render(data,names,counts,en)
        if write:
            (ROOT/path).write_text(text)
        require((ROOT/path).read_text()==text, 'stale graph '+path)
    print('Graphs checked',len(names),len(data['reviewed']),len(data['uses']))

if __name__=='__main__':
    check()
