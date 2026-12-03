"""Build real PDFs, inspect their links, and fail closed on invalid targets."""
import argparse
import json
import subprocess
import time
from pathlib import Path
import pymupdf as pdf
from check_pdf import check, basic, links

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
parser = argparse.ArgumentParser()
parser.add_argument('--compiler', type=Path, default=ROOT.parent/'typst-zed-sumatra/.tools/tinymist.exe')
args = parser.parse_args()
compiler = str(args.compiler.resolve())
BUILD = HERE / 'build'
BUILD.mkdir(exist_ok=True)
results = {}

def compile_file(source, name, extra=(), success=True):
    start = time.perf_counter()
    proc = subprocess.run([compiler, 'compile', '--root', str(ROOT), '--font-path', str(ROOT/'fonts'),
                           *extra, str(source), str(BUILD/(name+'.pdf'))], capture_output=True)
    elapsed = time.perf_counter()-start
    log = (proc.stdout+proc.stderr).decode('utf-8', errors='replace')
    (BUILD/(name+'.log')).write_text(log, encoding='utf-8')
    assert (proc.returncode == 0) == success, log
    if success: assert 'warning:' not in log.lower(), log
    results[name] = {'seconds': round(elapsed, 3), 'exit_code': proc.returncode}
    return log

compile_file(HERE/'main.typ', 'pilot')
results['pilot'].update(check(BUILD/'pilot.pdf'))
compile_file(HERE/'main.typ', 'shifted', ('--input', 'shift=true'))
results['shifted'].update(check(BUILD/'shifted.pdf', shift=1))
compile_file(HERE/'stress.typ', 'stress')
stress = pdf.open(BUILD/'stress.pdf')
results['stress'].update(pages=len(stress), internal_link_annotations=basic(stress))
target_links = []
for p in stress:
    for l in links(p):
        if p.number == 2 and l['page'] == 1 and l['from'].x0 > 290:
            target_links.append(l)
# Every input occurrence yields a separate backlink in the rail.
assert len(target_links) == 40, len(target_links)
assert len({(l['page'], round(l['to'].x, 1), round(l['to'].y, 1)) for l in target_links}) == 40
text = '\n'.join(p.get_text() for p in stress)
assert '(2.1a)' in text and '(A.1a)' in text, 'Chapter reset or explicit appendix prefix failed'
assert len(stress) >= 5, 'Stress group did not span pages'

for name, source in {
    'missing': '#import "../../extensions/lib.typ": *\n#xref("absent")',
    'duplicate': '#import "../../extensions/lib.typ": *\n#anchor("dup", [A])\n#anchor("dup", [B])\n#xref("dup")',
}.items():
    path = BUILD/(name+'.typ')
    path.write_text(source, encoding='utf-8')
    log = compile_file(path, name, success=False)
    assert 'Missing or duplicate target' in log

(BUILD/'validation.json').write_text(json.dumps(results, indent=2)+'\n', encoding='utf-8')
print(json.dumps(results, indent=2))
