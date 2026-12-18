"""Generate bilingual study cards using only public titles, statements and evidence."""
from pathlib import Path
import json, re

ROOT = Path(__file__).resolve().parents[1]
DIR = ROOT/'docs/programs/enincacrypto'

def require(test, reason):
    if not test:
        raise ValueError(reason)

def pages(en, graph, groups):
    def tr(fr,eng):
        return eng if en else fr
    ext = tr('.md','.en.md')
    code = graph['reviewed']
    cat = (ROOT/'docs'/('CATALOGUE'+ext)).read_text()
    abstracts = (ROOT/'preprints/README.md').read_text()
    nav = '[Français](README.md) · [English](README.en.md) · [Lean](../../CATALOGUE'+ext+') · [Graph'+tr('es','s')+'](../../GRAPHES'+ext+')'
    index = ['# EnincaCrypto · '+tr('Études et preuves','Studies and proofs'),nav,
             tr('Choisir une question pour lire le résultat et retrouver chaque preuve dans le code Lean.',
                'Choose a question to read the result and find each proof in the Lean source.')]
    cards = {}
    sections = {}
    history = []
    for group in groups:
        path = group['file']
        module = Path(path).stem
        names = group['declarations']
        tags = {code.get(n) for n in names}
        require(len(tags)==1,'mixed topics '+module)
        tag = tags.pop()
        if tag is None:
            history.append(f'[{module}](../../../{path}) ({len(names)})')
            continue
        if tag in ('EC-01','EC-02','EC-03','EC-04'):
            continue
        require(tag in graph['axes'],'unexpected area')
        slug = tag if module=='Prefix' and tag=='EC-B05' else tag+'-'+module
        title = module
        summary = ''
        note = re.search(r'^## '+re.escape(module)+r' \(\d+\)\n\n\[([^\]]+)\]\(\.\./preprints/(note-[a-f0-9]+)/note(?:\.en)?\.md\)',cat,re.M)
        if note:
            folder = note[2]
            filename = 'note'+ext
            title = (ROOT/'preprints'/folder/filename).read_text().splitlines()[0].removeprefix('# ')
            part = abstracts.split('('+folder+'/'+filename+')',1)
            require(len(part)==2,'missing abstract '+folder)
            summary = part[1].split('\n\n')[1]+'\n\n['+tr('Lire la note','Read the study')+f'](../../../preprints/{folder}/{filename}) · [PDF](../../../preprints/{folder}/paper'+tr('.fr','')+'.pdf)'
        elif module=='Simultaneous':
            title = tr('Accord entre observations simultanées','Agreement between simultaneous observations')
            summary = cat.split('## Simultaneous ('+str(len(names))+')\n\n')[1].split('\n\n')[0]
        if tag=='EC-B05':
            summary += '\n\n'+tr('Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.',
                                   'These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.')
        rows = [f'# {tag} · {title}',f'[Français]({slug}.md) · [English]({slug}.en.md) · [Index](README{ext})',
                summary.strip(),f'## Lean 4 · {module} ({len(names)})',
                tr('Chaque lien mène à l’énoncé complet avec ses hypothèses.','Each link opens the full statement and its assumptions.')]
        links = []
        source = (ROOT/path).read_text().splitlines()
        for name in names:
            short = name.split('.')[-1]
            line, = [i for i,s in enumerate(source,1) if re.match(r'^theorem '+re.escape(short)+r'\b',s)]
            require(f'[`{name}`](../{path}#L{line})' in cat,'catalogue mismatch '+name)
            links.append(f'- [`{short}`](../../../{path}#L{line})')
        rows.extend(['\n'.join(links),'[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN'+ext+')'])
        cards[slug+ext]='\n\n'.join(rows)+'\n'
        sections.setdefault(tag,[]).append(f'- [{title}]({slug}{ext}) · {module} ({len(names)})')
    for tag,lines in sorted(sections.items()):
        index.extend(['## '+tag+' · '+tr('Consensus et confirmations','Consensus and confirmations') if tag=='EC-B05' else '## '+tag,'\n'.join(lines)])
    studies=[]
    for i in range(1,6):
        key='EC-0'+str(i)
        title=(DIR/(key+ext)).read_text().splitlines()[0].removeprefix('# ')
        count=list(code.values()).count(key)
        status=f'Lean ({count})' if count else tr('Preuve analytique','Analytical proof')
        studies.append(f'- [{title}]({key}{ext}) · {status}')
    index.extend(['## '+tr('Seuils, moyennes et probabilités','Thresholds, means and probability'),'\n'.join(studies),
                  '[Bernoulli](../../../preprints/note-e0352545be7edafd/note'+ext+') · '+tr('Preuve analytique','Analytical proof'),
                  '## '+tr('Corpus initial','Initial corpus'),' · '.join(history)])
    cards['README'+ext]='\n\n'.join(index)+'\n'
    return cards

def check(write=False):
    graph=json.loads((ROOT/'docs/graph.json').read_text())
    groups=json.loads((ROOT/'lean/declarations.json').read_text())['groups']
    cards={k:v for en in (False,True) for k,v in pages(en,graph,groups).items()}
    targets={DIR/k:v for k,v in cards.items()}
    for ext in ('.md','.en.md'):
        targets[DIR.parent/('README'+ext)]='# EnincaCrypto\n\n[Études et preuves](enincacrypto/README.md) · [Studies and proofs](enincacrypto/README.en.md)\n\n[Programme](../PROGRAMME.md) · [Research programme](../PROGRAMME.en.md) · [Graphes](../GRAPHES.md) · [Graphs](../GRAPHES.en.md)\n'
    for path,text in targets.items():
        if write:
            path.write_text(text)
        require(path.read_text()==text,'stale programme file '+path.name)
    require({p.name for p in DIR.glob('EC-B*.md')}=={k for k in cards if k.startswith('EC-B')},'orphan study')
    print('Programme index and cards checked',len(targets))
    return {str(p.relative_to(ROOT)) for p in targets}

if __name__=='__main__':
    check()
