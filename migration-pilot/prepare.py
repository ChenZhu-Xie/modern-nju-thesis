"""Read-only extraction from the LaTeX project; writes only pilot resources."""
import argparse
import hashlib
import json
import re
from pathlib import Path
import pymupdf as fitz

HERE = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument('--source', type=Path, default=HERE.parents[1] / 'NJU_thesis_doctor__xcz')
parser.add_argument('--figure', type=Path, required=True)
args = parser.parse_args()
keys = [
    'lakhtakiaCovariancesInvariancesMaxwell1995',
    'raabMultipoleTheoryElectromagnetism2004',
    'delangeElectromagneticBoundaryConditions2013',
    'boydNonlinearOptics2019',
]
entries = {}
for path in sorted((args.source / 'docs/referfence').glob('*.bib')):
    text = path.read_text(encoding='utf-8-sig')
    for match in re.finditer(r'@\w+\s*\{\s*([^,]+),', text):
        key = match[1].strip()
        if key not in keys:
            continue
        start = text.index('{', match.start())
        depth, end = 0, start
        for end in range(start, len(text)):
            char = text[end]
            if end and text[end-1] == '\\':
                continue
            if char == '{': depth += 1
            elif char == '}': depth -= 1
            if depth == 0: break
        entry = text[match.start():end+1]
        if key in entries and entries[key] != entry:
            raise ValueError(f'Conflicting bibliography entries: {key}')
        entries[key] = entry
assert set(keys) == set(entries), f'Missing keys: {set(keys) - set(entries)}'
(HERE / 'references.bib').write_text('\n\n'.join(entries[k] for k in keys) + '\n', encoding='utf-8')

ranges = {
    'docs/chapters/chapter2.tex': [(19, 46), (105, 146), (159, 178), (359, 369), (1051, 1052)],
    'docs/chapters/chapter3.tex': [(193, 205)],
}
manifest = {'sources': [], 'bibliography_keys': keys, 'figure_sha256': hashlib.sha256(args.figure.read_bytes()).hexdigest()}
snippets = []
for name, spans in ranges.items():
    path = args.source / name
    raw = path.read_bytes()
    lines = raw.decode('utf-8-sig').splitlines()
    manifest['sources'].append({'path': name, 'sha256': hashlib.sha256(raw).hexdigest(), 'lines': spans})
    for a, b in spans:
        snippets += [f'% SOURCE: {name}:{a}-{b}', *lines[a-1:b], '']
(HERE / 'source-excerpts.tex').write_text('\n'.join(line.rstrip() for line in snippets), encoding='utf-8')
(HERE / 'provenance.json').write_text(json.dumps(manifest, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
(HERE / 'assets').mkdir(exist_ok=True)
with fitz.open(args.figure) as doc:
    assert len(doc) == 1, 'Expected one source figure page'
    (HERE / 'assets/eigen-flow.svg').write_text(doc[0].get_svg_image(text_as_path=True), encoding='utf-8')
print('Prepared four original bibliography entries, source excerpts, and vector figure.')
