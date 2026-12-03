"""Deliberately bounded translator for chapter2:93-148, not a general TeX parser.

Unknown commands fail closed. Generated prose/formulas retain source order.
Edit author-facing semantics separately; do not extend this into a TeX emulator.
"""
import hashlib
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[1] / 'NJU_thesis_doctor__xcz/docs'
ROLES = dict(gray='independent', Maroon='foundation', NavyBlue='physical',
             Plum='mathematical', PineGreen='crystal')
ALIASES = {'OriginDependenceMaterial': 'anelliOriginDependenceMaterial2015'}

class Parser:
    def __init__(self, value):
        self.s, self.i = value, 0

    def group(self, opening='{', closing='}'):
        while self.i < len(self.s) and self.s[self.i].isspace(): self.i += 1
        assert self.s[self.i] == opening, self.s[self.i:]
        self.i += 1
        start, depth = self.i, 1
        while depth:
            c = self.s[self.i]
            if c == opening: depth += 1
            if c == closing: depth -= 1
            self.i += 1
        return self.s[start:self.i-1]

    def parse(self, math=False):
        out = []
        while self.i < len(self.s):
            c = self.s[self.i]
            self.i += 1
            if c == '\\':
                m = re.match(r'[A-Za-z]+|.', self.s[self.i:])
                cmd = m[0]; self.i += len(cmd)
                if cmd in ('textcolor', 'mathcolor'):
                    role = ROLES[self.group()]; body = Parser(self.group()).parse(math)
                    out.append(f'{role}({body})' if math else f'#{role}[{body}]')
                elif cmd in ('bref', 'cite'):
                    args = ', '.join(json.dumps(ALIASES.get(k,k) if cmd == 'cite' else k) for k in self.group().split(','))
                    out.append(f'#{"xref" if cmd == "bref" else "xcite"}({args})')
                elif cmd == 'Footnote': out.append('#myfootnote[' + Parser(self.group()).parse() + ']')
                elif cmd in ('bar', 'hat', 'symup', 'hphantom'):
                    fun = dict(bar='tensor', hat='hat', symup='upright', hphantom='phantom')[cmd]
                    out.append(fun+'('+Parser(self.group()).parse(True)+')')
                elif cmd == 'text':
                    body = self.group()
                    out.append('#['+Parser(body).parse()+']')
                elif cmd == 'r': out.append('Å' if self.group() == 'A' else '')
                elif cmd == 'xrightarrow':
                    lower = self.group('[', ']') if self.s[self.i] == '[' else ''
                    upper = self.group()
                    out.append('#math.attach($arrow.r.long$, t: $'+Parser(upper).parse(True)+'$, b: $'+Parser(lower).parse(True)+'$)')
                elif cmd == 'hspace': self.group()
                elif cmd in ('left', 'right', 'big', ';', '!'): pass
                else:
                    symbols = dict(rho='rho', phi='phi', nabla='nabla', iota='iota',
                        epsilon='epsilon.alt', varepsilon='epsilon', mu='mu', pi='pi',
                        times='times', cdot='dot', cdots='dots.c', colon='colon', ll='<<',
                        to='arrow.r', **{'/':'slash'})
                    if cmd not in symbols: raise ValueError(f'Unsupported command {cmd}')
                    out.append(symbols[cmd])
            elif c == '$':
                end = self.s.index('$', self.i)
                out.append('$'+Parser(self.s[self.i:end]).parse(True)+'$')
                self.i = end+1
            elif c == '{':
                self.i -= 1
                out.append(Parser(self.group()).parse(math))
            elif math and c in '^_':
                if self.s[self.i] == '{': atom = Parser(self.group()).parse(True)
                elif self.s[self.i] == '\\':
                    match = re.match(r'\\[A-Za-z]+', self.s[self.i:]); self.i += len(match[0])
                    atom = Parser(match[0]).parse(True)
                else: atom = self.s[self.i]; self.i += 1
                # Attach scripts to the preceding complete atom (no intervening space).
                out[-1] += c+'('+atom+')'
            elif math and c in '&~': pass
            elif math and c == ',': out.append('comma')
            elif math and c == '/': out.append('slash')
            elif not math and c in '#[]*': out.append('\\'+c)
            else: out.append(c)
        value = (' ' if math else '').join(out)
        if math:
            value = re.sub(r'\s+', ' ', value).strip()
            for rank in range(3,-1,-1):
                base = r'([A-Z]|rho|phi)'
                for _ in range(rank): base = r'tensor\('+base+r'\)'
                pattern = base+r'\^\(independent\(t\)\)_\((?:foundation\(#\[([fbem])\]\) )?independent\(z\)\)'
                value = re.sub(pattern, lambda m: 'field('+m[1]+(f', rank: #{rank}' if rank else '')+(f', source: "{m[2]}"' if m[2] else '')+')', value)
            value = value.replace('independent(tensor(nabla))', 'gradient')
            value = value.replace('independent(tensor(nabla) dot)', 'gradient dot')
            value = value.replace('independent(tensor(nabla) times)', 'gradient times')
            value = value.replace('independent(tensor(nabla) colon)', 'gradient colon')
            value = re.sub(r'independent\(nabla\^\((t|iota|hat\(\d\))\)\)', r'derivative(\1)', value)
            value = value.replace('1 0^', '10^')
        return value

def build():
    raw = (SOURCE/'chapters/chapter2.tex').read_bytes()
    lines = raw.decode('utf-8-sig').splitlines()
    source = '\n'.join(line.rstrip() for line in lines[92:148])+'\n'
    (HERE/'source-section.tex').write_text(source, encoding='utf-8')
    keys = list(dict.fromkeys(ALIASES.get(k,k) for block in re.findall(r'\\cite\{([^}]+)\}', source) for k in block.split(',')))
    entries = {}
    for path in sorted((SOURCE/'referfence').glob('*.bib')):
        text = path.read_text(encoding='utf-8-sig')
        for m in re.finditer(r'@\w+\s*\{\s*([^,]+),', text):
            if m[1] not in keys: continue
            parser = Parser(text); parser.i = text.index('{', m.start()); parser.group()
            value = text[m.start():parser.i]
            assert m[1] not in entries or entries[m[1]] == value
            entries[m[1]] = value
    assert set(keys) == set(entries), f'Missing bibliography keys: {set(keys)-set(entries)}'
    (HERE/'references.bib').write_text('\n\n'.join(entries[k] for k in keys)+'\n', encoding='utf-8')
    title = Parser(lines[92].split('\\subsection',1)[1]); title = title.group()
    output = ['// Generated from the complete source subsection. See prepare.py.',
        '#import "../extensions/semantics.typ": *',
        '#import "../extensions/reading.typ": xref, xcite, myfootnote, margin-note',
        '#import "../extensions/reading-structures.typ": equation-group',
        '=== '+Parser(title).parse()+' <ssec:PMQN>',
        '#margin-note("ssec:PMQN", side: left, category: "heading")']
    body = '\n'.join(lines[94:148])
    # A group owns its counter; individual rows own independently addressable destinations.
    blocks = re.split(r'(\\begin\{subequations\}.*?\\end\{subequations\}|\\begin\{align\}.*?\\end\{align\})', body, flags=re.S)
    formula_rows = 0
    for block in blocks:
        block = re.sub(r'\\(?:above|below)displayskip\s*=\s*-?[\d.]+pt', '', block).strip()
        if not block: continue
        if not block.startswith('\\begin'):
            output.append(Parser(block).parse()); continue
        group = re.match(r'\\begin\{subequations\}\s*\\label\{([^}]+)\}', block)
        align = re.search(r'\\begin\{align\}(.*?)\\end\{align\}', block, re.S)[1]
        rows = []
        for row in align.split('\\\\'):
            labels = re.findall(r'\\label\{([^}]+)\}', row)
            row = re.sub(r'\\label\{[^}]+\}', '', row).strip()
            if not row: continue
            formula_rows += 1
            rows.append('(id: '+(json.dumps(labels[0]) if labels else 'none')+', body: $ '+Parser(row).parse(True)+' $)')
        output.append('#equation-group('+ (json.dumps(group[1]) if group else 'none') +', (\n'+',\n'.join(rows)+',\n), numbered: '+('false' if len(rows)==1 else 'true')+')')
    (HERE/'section.typ').write_text('\n\n'.join(output)+'\n', encoding='utf-8')
    manifest = dict(source='docs/chapters/chapter2.tex', lines=[93,148],
        source_sha256=hashlib.sha256(raw).hexdigest(), bibliography_keys=keys, explicit_citation_repairs=ALIASES,
        labels=re.findall(r'\\label\{([^}]+)\}', source),
        footnotes=source.count('\\Footnote{'), formula_rows=formula_rows,
        reference_occurrences=[k for b in re.findall(r'\\bref\{([^}]+)\}',source) for k in b.split(',')])
    manifest['citation_occurrences'] = [ALIASES.get(k,k) for b in re.findall(r'\\cite\{([^}]+)\}',source) for k in b.split(',')]
    (HERE/'provenance.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n', encoding='utf-8')
    print(f'Complete subsection: {formula_rows} formula rows, {manifest["footnotes"]} footnotes, {len(keys)} bibliography entries')

if __name__ == '__main__': build()
