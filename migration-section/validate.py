"""Exercise the complete subsection and inspect exported PDF link destinations."""
import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import subprocess
import sys
import pymupdf as pdf

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(ROOT/'migration-pilot'))
from check_pdf import links, basic

def pt(value): return float(value.removesuffix('pt'))
# Typst 0.15.1 exports scroll destinations 10pt above their layout location.
def near(position, link, tolerance=2):
    return (position['page']-1 == link['page'] and
            abs(pt(position['x'])-link['to'].x) < tolerance and
            abs(pt(position['y'])-10-link['to'].y) < tolerance)

def run(compiler, source, output, inputs=(), failure=None):
    cmd = [compiler, 'compile', '--root', str(ROOT), '--font-path', str(ROOT/'fonts'), str(source), str(output)]
    for item in inputs: cmd += ['--input', item]
    proc = subprocess.run(cmd, capture_output=True, encoding='utf-8')
    if failure:
        assert proc.returncode and failure in proc.stderr, (source.name,proc.stderr)
        return []
    assert proc.returncode == 0 and 'warning:' not in proc.stderr, proc.stderr
    expression = 'query(metadata).map(it => (value: it.value, position: it.location().position(), label: if it.has("label") {str(it.label)} else {none}))'
    cmd = [compiler, 'eval', expression, '--in', str(source), '--root', str(ROOT), '--font-path', str(ROOT/'fonts')]
    for item in inputs: cmd += ['--input', item]
    proc = subprocess.run(cmd, capture_output=True, encoding='utf-8')
    assert proc.returncode == 0 and 'warning:' not in proc.stderr, proc.stderr
    data = json.loads(proc.stdout)
    output.with_suffix('.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf-8')
    return data

def check(path, data, complete=True):
    doc = pdf.open(path)
    total = basic(doc)
    grouped = defaultdict(list)
    for item in data:
        if isinstance(item['value'],dict): grouped[item['value'].get('schema')].append(item)
    all_links = [links(p) for p in doc]
    # Validate edges against exported link annotations, not just metadata promises.
    counts = Counter()
    for event in grouped['reading-edge']:
        edge = event['value']; origin = edge['source']; dest = edge['destination']
        candidates = [l for l in all_links[origin['page']-1] if near(dest,l)]
        assert candidates, ('No PDF destination',edge)
        # TOC indent and running-head alignment can shift ink horizontally.
        candidates = [l for l in candidates if abs(l['from'].y0-pt(origin['y'])) < 16]
        assert candidates, ('No PDF origin near audited edge',edge)
        if edge['kind'] in ('forward','backward','footnote-return'):
            assert any(l['from'].x0-4 <= pt(origin['x']) <= l['from'].x1+4 for l in candidates), edge
        counts[edge['kind']] += 1
    # Allocated margin rectangles must stay within the physical page and not collide.
    lanes = defaultdict(list)
    for item in grouped['reading-margin-box']:
        box = item['value']; x,y,w,h = (pt(box[k]) for k in ('x','y','width','height'))
        assert doc[box['page']-1].rect.contains(pdf.Rect(x,y,x+w,y+h)), box
        lanes[box['page'],x].append((y,y+h,box['key']))
    for boxes in lanes.values():
        boxes.sort()
        for a,b in zip(boxes,boxes[1:]): assert a[1]+4.9 <= b[0], (a,b)
    if not complete: return dict(pages=len(doc), links=total, edges=dict(counts), margin_notes=sum(map(len,lanes.values())))
    manifest = json.loads((HERE/'provenance.json').read_text(encoding='utf-8'))
    labels = Counter(item['label'] for item in data)
    # Native heading is outside metadata; all original formula labels must survive once.
    for key in manifest['labels']:
        if key != 'ssec:PMQN': assert labels[key] == 1, (key,labels[key])
    assert len(grouped['reading-footnote-origin']) == manifest['footnotes']+1
    uses = grouped['reading-use']
    bounds = {v['value']['phase']:v['position'] for v in grouped['reading-source-boundary']}
    def order(pos): return (pos['page'],pt(pos['y']))
    def inside(v): return order(bounds['start']) <= order(v['position']) <= order(bounds['end'])
    source_uses = [v for v in uses if inside(v)]
    assert Counter(v['value']['key'] for v in source_uses if v['value']['category']=='reference') == Counter(manifest['reference_occurrences'])
    assert Counter(v['value']['key'] for v in source_uses if v['value']['category']=='citation') == Counter(manifest['citation_occurrences'])
    assert sum(inside(v) for v in grouped['reading-equation-row']) == manifest['formula_rows']
    bibrows = {v['value']['key']: v for v in grouped['reading-bib-row']}
    assert set(bibrows) == set(manifest['bibliography_keys'])
    citation_count = 0
    for occurrence in uses:
        value = occurrence['value']; origin = occurrence['position']
        if value['category'] != 'citation': continue
        row = bibrows[value['key']]; dest = row['position']
        # Native bibliography anchors are at the row's start, before its label gutter.
        native = [l for l in all_links[origin['page']-1]
                  if l['page'] == dest['page']-1 and abs(l['to'].y-(pt(dest['y'])-10)) < 3
                  and abs(l['from'].y0-pt(origin['y'])) < 16
                  and l['from'].x0-4 <= pt(origin['x']) <= l['from'].x1+4]
        assert native, ('Citation points to wrong native bibliography row',value,origin,dest)
        assert any(e['value']['key'] == value['key'] and e['value']['kind']=='backward'
                   and e['value']['destination']==origin for e in grouped['reading-edge']), ('Missing citation return',value)
        citation_count += 1
    # Preserve each same-page occurrence, including text, math-arrow, footnote, caption sources.
    for key,minimum in [('eq:J-e',4),('anchor:operator',6),('raabMultipoleTheoryElectromagnetism2004',8)]:
        origins = [v['position'] for v in uses if v['value']['key']==key]
        assert len(origins) >= minimum, (key,origins)
        assert len({(o['page'],o['x'],o['y']) for o in origins}) == len(origins), (key,origins)
        for origin in origins:
            assert any(e['value']['kind']=='backward' and e['value']['key']==key and e['value']['destination']==origin for e in grouped['reading-edge']), (key,origin)
    # Every old-family capability must actually occur in this document.
    assert counts['toc-heading'] >= 10 and counts['heading-toc'] >= 10
    assert counts['running-toc'] >= 4 and counts['footnote-return'] == 5
    text = '\n'.join(p.get_text() for p in doc)
    for phrase in ('未被引用','附录目录','可选推导标题','Grouping of electric','三元泰勒展开','荷心'):
        assert phrase in text, phrase
    for index,key in enumerate(manifest['bibliography_keys']):
        assert bibrows[key]['value']['index'] == index
        boxes = [v['value'] for v in grouped['reading-margin-box'] if v['value']['key']==key]
        assert len(boxes)==1 and (pt(boxes[0]['x']) < 50) == (index%2==0)
    return dict(pages=len(doc), internal_pdf_links=total, verified_edges=dict(counts),
                citations_verified_both_directions=citation_count,
                margin_notes=len(grouped['reading-margin-box']), status='passed')

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--compiler', default=str(ROOT.parent/'typst-zed-sumatra/.runtime/reference-repos/compiler/typst.exe'))
    args = parser.parse_args()
    build = HERE/'build'; build.mkdir(exist_ok=True)
    reports = {}
    for name,inputs in [('section',()),('shifted',('shift=true',)),('reset-pages',('reset=true',))]:
        data = run(args.compiler,HERE/'main.typ',build/f'{name}.pdf',inputs)
        reports[name] = check(build/f'{name}.pdf',data)
    assert reports['shifted']['pages'] == reports['section']['pages']+1
    assert reports['shifted']['verified_edges']['backward'] == reports['section']['verified_edges']['backward']
    preamble = '''#import "../../extensions/reading.typ": *
#set page(paper: "a4", margin: (x: 36mm, y: 24mm), background: margin-layer())
#set text(font: ("SimSun", "Libertinus Serif"), size: 10pt)
#show: collect
'''
    fixtures = {
        'missing': (preamble+'#byperref("missing")[broken]', 'Missing or duplicate'),
        'duplicate': (preamble+'#target("dup",[A]) #target("dup",[B]) #byperref("dup")[broken]', 'Missing or duplicate'),
        'overflow': (preamble+'#v(246mm) #target("low",[Low]) #margin-note("low") #byperref("low")[origin]', 'Margin overflow'),
    }
    for name,(body,error) in fixtures.items():
        source = build/f'{name}.typ'; source.write_text(body,encoding='utf-8')
        run(args.compiler,source,build/f'{name}.pdf',failure=error)
        reports[name]='expected failure passed'
    stress = preamble+'#v(210mm)\n'
    for n in range(12): stress += f'#target("dense{n}",[Dense {n}]) #margin-note("dense{n}")\n'
    stress += '#pagebreak()\n'
    for n in range(12): stress += f'#byperref("dense{n}")[Return {n}]\n\n'
    source = build/'stress.typ'; source.write_text(stress,encoding='utf-8')
    data = run(args.compiler,source,build/'stress.pdf')
    reports['stress'] = check(build/'stress.pdf',data,False)
    assert any(v['value'].get('schema')=='reading-margin-box' and v['value']['page']>v['value']['origin-page'] for v in data if isinstance(v['value'],dict))
    reports['stress']['spillover_verified']=True
    # Full bibliographies exercise empty backlinks and alternate entry placement.
    for style in ('gb-7714-2015-numeric','ieee'):
        body = preamble + '''#import "../../extensions/reading-bibliography.typ": bibliography-backlinks
#show: bibliography-backlinks.with(read: path => read(path))
'''+f'#bibliography("../references.bib", style: "{style}", full: true)'
        source = build/f'uncited-{style}.typ'; source.write_text(body,encoding='utf-8')
        output = source.with_suffix('.pdf')
        data = run(args.compiler,source,output)
        reports[f'uncited-{style}'] = check(output,data,False)
        doc = pdf.open(output)
        assert sum(p.get_text().count('未被引用') for p in doc)==7
        assert reports[f'uncited-{style}']['margin_notes']==7
    (build/'validation.json').write_text(json.dumps(reports,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(reports,ensure_ascii=False,indent=2))

if __name__ == '__main__': main()
