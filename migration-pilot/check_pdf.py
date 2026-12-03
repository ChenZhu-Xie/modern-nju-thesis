"""Check exported destinations, not merely successful Typst compilation."""
import argparse
import json
from pathlib import Path
import pymupdf as pdf

def links(page):
    result = []
    for item in page.get_links():
        if item['kind'] == pdf.LINK_GOTO:
            result.append(item)
        elif item['kind'] == pdf.LINK_NAMED and 'nameddest' in item:
            # resolve_names exposes PDF bottom-up coordinates; direct GoTo
            # destinations above have already been normalized by PyMuPDF.
            dest = page.parent.resolve_names()[item['nameddest']]
            item['page'] = dest['page']
            item['to'] = pdf.Point(dest['to']) * page.parent[dest['page']].transformation_matrix
            result.append(item)
    return result

def basic(doc):
    total = 0
    for i, page in enumerate(doc):
        assert '\x00' not in page.get_text(), f'Missing glyph on page {i+1}'
        for word in page.get_text('words'):
            assert page.rect.contains(pdf.Rect(word[:4])), f'Text outside page {i+1}: {word}'
        for item in links(page):
            total += 1
            assert 0 <= item['page'] < len(doc), item
            assert doc[item['page']].rect.contains(item['to']), item
            assert page.rect.contains(item['from']), item
    return total

def close_to_origin(destination, origin):
    # Typst PDF destinations are above text ink by up to the font's ascent.
    return (origin.x0-4 <= destination.x <= origin.x1+4
            and origin.y0-14 <= destination.y <= origin.y1+4)

def check(path, shift=0):
    doc = pdf.open(path)
    assert len(doc) == 8 + shift, f'Unexpected pages: {len(doc)}'
    total = basic(doc)
    first, equation_page = doc[0], doc[1+shift]
    equation_text = equation_page.get_text()
    assert '1·1' in equation_text and '1·2' in equation_text
    assert f'{2+shift}·3' in equation_text, 'Displayed backlink page did not update'
    all_first = links(first)
    # Every outline destination exists, including entries whose titles link back.
    for p in range(1+shift, len(doc)):
        assert any(l['page'] == p and l['to'].y < 70 for l in all_first), f'No TOC link to {p+1}'
        assert any(l['page'] == 0 and l['from'].y0 < 75 for l in links(doc[p])), f'No heading backlink from {p+1}'
    # Two distinct first-page citations of the same equation, not just same page.
    forward = [l for l in all_first if l['page'] == 1+shift and l['to'].y > 150]
    assert len(forward) >= 2
    targets = {(round(l['to'].x, 1), round(l['to'].y, 1)) for l in forward}
    assert len(targets) == 1, targets
    returning = [l for l in links(equation_page) if l['page'] == 0 and l['from'].x0 > 450]
    assert len(returning) == 2, returning
    assert len({(round(l['to'].x, 1), round(l['to'].y, 1)) for l in returning}) == 2
    for item in returning:
        assert any(close_to_origin(item['to'], f['from']) for f in forward), item
    # A third occurrence has wrapped onto the next line on the equation page.
    local_forward = [l for l in links(equation_page)
                     if l['page'] == 1+shift and (round(l['to'].x, 1), round(l['to'].y, 1)) in targets]
    local_return = [l for l in links(equation_page) if l['page'] == 1+shift and l['from'].x0 > 500 and l['from'].y0 < 230]
    assert local_forward and local_return
    assert any(close_to_origin(r['to'], f['from']) for r in local_return for f in local_forward)
    # Footnote return and marker survive; no glyph substitution with NUL.
    returns = [l for l in links(equation_page) if l['from'].y0 > 700 and l['page'] == 1+shift]
    markers = [l for l in links(equation_page) if l['to'].y > 700]
    assert returns and markers
    assert any(close_to_origin(r['to'], m['from']) for r in returns for m in markers)
    # Native figure numbering matches its reference after bypassing i-figured.
    figure_text = doc[5+shift].get_text().replace('\u00a0', ' ')
    assert figure_text.count('1.1') >= 2, figure_text
    # Both Boyd occurrences are reachable from the independent citation index.
    refs = links(doc[-1])
    for p in (4+shift, 5+shift):
        assert any(l['page'] == p and l['from'].x0 > 400 for l in refs), f'Missing citation backlink to {p+1}'
    return {'pages': len(doc), 'internal_link_annotations': total,
            'same_page_distinct_returns': 2, 'shift': shift, 'status': 'passed'}

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('pdf', type=Path)
    parser.add_argument('--shift', type=int, default=0)
    args = parser.parse_args()
    print(json.dumps(check(args.pdf, args.shift), indent=2))
