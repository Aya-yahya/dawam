"""Builds assets/fiqh/*.json from the OpenITI texts of four classical books.

Only the purification, prayer and fasting chapters are kept. The wording is
never changed: the script removes page markers and modern footnote numbers,
and rejoins lines that the printed page had split. Typos stay as they are in
the source, and are listed in docs/fiqh-review.md for the reviewer.

Run: python3 tool/build_fiqh.py <folder for the downloaded texts>
"""
import json
import os
import re
import sys
import urllib.request

RAW = 'https://raw.githubusercontent.com/OpenITI/'
TAHARA, SALAH, SIYAM = 'الطهارة', 'الصلاة', 'الصيام'

BOOKS = {
    'hanafi': dict(
        title='مختصر القدوري', author='أبو الحسين القدوري', died=428,
        path='0450AH/{}/data/0428AbuHusaynQuduri/0428AbuHusaynQuduri.Mukhtasar/0428AbuHusaynQuduri.Mukhtasar.Sham19Y0124336-ara1',
        parts={'كتاب الطهارة': TAHARA, 'كتاب الصلاة': SALAH, 'كتاب الصوم': SIYAM}, haydh='باب الحيض'),
    'maliki': dict(
        title='الرسالة', author='ابن أبي زيد القيرواني', died=386,
        path='0400AH/{}/data/0386IbnAbiZaydQayrawani/0386IbnAbiZaydQayrawani.Risala/0386IbnAbiZaydQayrawani.Risala.JK000171-ara1',
        # This book has no "kitab" headings, so parts start at these chapters.
        parts={'باب ما يجب منه الوضوء والغسل': TAHARA, 'باب في أوقات الصلاة وأسمائها': SALAH,
               'باب في الصيام': SIYAM, 'باب في زكاة العين': None},
        haydh='باب ما يجب منه الوضوء والغسل'),
    'shafii': dict(
        title='سفينة النجاة', author='سالم بن سمير الحضرمي', died=1271,
        path='1275AH/{}/data/1271SalimHadrami/1271SalimHadrami.MatnSafinatNaja/1271SalimHadrami.MatnSafinatNaja.ShamAY0037367-ara1',
        haydh='الحيض والنفاس'),
    'hanbali': dict(
        title='عمدة الفقه', author='ابن قدامة المقدسي', died=620,
        path='0625AH/{}/data/0620IbnQudamaMaqdisi/0620IbnQudamaMaqdisi.CumdatFiqh/0620IbnQudamaMaqdisi.CumdatFiqh.Shamela0011315-ara1',
        parts={'كتاب الطهارة': TAHARA, 'كتاب الصلاة': SALAH, 'كتاب الجنائز': SALAH, 'كتاب الصيام': SIYAM},
        haydh='باب الحيض'),
}

# سفينة النجاة has no chapter titles, only short sections that each start with
# "(فصل)". These titles are ours. Each chapter starts at the section whose text
# begins with the given words; None = left out.
SAFINA = [
    ('أركان الإسلام', None, None),
    ('علامات البلوغ', TAHARA, 'البلوغ والاستنجاء'),
    ('فروض الوضوء', TAHARA, 'الوضوء والمياه'),
    ('موجبات الغسل', TAHARA, 'الغسل'),
    ('شروط الوضوء', TAHARA, 'شروط الوضوء ونواقضه'),
    ('من انتقض وضو', TAHARA, 'ما يحرم بالحدث والحيض'),
    ('أسباب التيمم', TAHARA, 'التيمم'),
    ('الذي يظهر من النجاسة', TAHARA, 'النجاسات'),
    ('أقل الحيض', TAHARA, 'الحيض والنفاس'),
    ('أعذار الصلاة', SALAH, 'شروط الصلاة'),
    ('أركان الصلاة', SALAH, 'أركان الصلاة والنية'),
    ('شروط الفاتحة', SALAH, 'الفاتحة'),
    ('شروط السجود', SALAH, 'السجود والتشهد والسلام'),
    ('أوقات الصلاة', SALAH, 'أوقات الصلاة'),
    ('سكتات الصلاة', SALAH, 'السكتات والطمأنينة'),
    ('أسباب سجود السهو', SALAH, 'سجود السهو'),
    ('تبطل الصلاة', SALAH, 'مبطلات الصلاة'),
    ('الذي يلزم في', SALAH, 'صلاة الجماعة'),
    ('شروط جمع التقديم', SALAH, 'الجمع والقصر'),
    ('شروط الجمعة', SALAH, 'صلاة الجمعة'),
    ('الذي يلزم للميت', SALAH, 'الجنازة'),
    ('الإستعانات', TAHARA, 'الاستعانات'),
    ('الأموال التي', None, None),
    ('يجب صوم رمضان', SIYAM, 'الصيام'),
]


def fetch(book, folder):
    name = os.path.join(folder, book['path'].split('/')[-1])
    if not os.path.exists(name):
        urllib.request.urlretrieve(RAW + book['path'].format('master'), name)
    with open(name, encoding='utf8') as f:
        return f.read()


def lines_of(raw):
    """Yields ('head', text) and ('para', text) with the markup removed."""
    body = raw.split('#META#Header#End#')[-1]
    body = re.sub(r'\n~~', ' ', body)
    body = re.sub(r'\s*\bms\d+\b', '', body)
    body = re.sub(r'\s*PageV\d+P\d+', '', body)
    body = body.replace('@QB@ ', '{').replace(' @QE@', '}')  # Quran quotations
    for line in body.split('\n'):
        line = re.sub(r'\s+', ' ', line).strip()
        if line.startswith('### '):
            title = re.sub(r'^###\s*\|+\s*(AUTO\s*)?(\d+\s*-\s*)?', '', line)
            yield 'head', title.strip()
        elif line.startswith('#'):
            text = line.lstrip('# ').strip()
            if text.startswith('| '):  # how the Risala file marks chapters
                yield 'head', text[2:].strip()
                continue
            if text and text != '...':
                yield 'para', text


def drop_footnote_numbers(text):
    """"… النكاح" 1 وأقل" → "… النكاح" وأقل". Numbers in [السورة: ٤٣] stay."""
    parts = re.split(r'(\[[^\]]*\])', text)
    return ''.join(p if p.startswith('[') else re.sub(r'\s?[0-9]+', '', p) for p in parts)


def join_split(paras):
    """A paragraph that stops mid-sentence continues in the next one."""
    out = []
    for p in paras:
        if out and not re.search(r'[.:؟!"}\])]$', out[-1]):
            out[-1] += ' ' + p
        else:
            out.append(p)
    return out


def split_long(paras):
    """Breaks page-long paragraphs at full stops so they are easier to read."""
    out = []
    for p in paras:
        piece = ''
        for sentence in re.split(r'(?<=\.) ', p) if len(p) > 450 else [p]:
            piece = f'{piece} {sentence}'.strip()
            if len(piece) > 160:
                out.append(piece)
                piece = ''
        if piece:
            out.append(piece)
    return out


def chapters_by_heading(book, raw, footnotes=False, rejoin=True):
    part, current, out = None, None, []
    for kind, text in lines_of(raw):
        if kind == 'head':
            starts = [v for k, v in book['parts'].items() if text.startswith(k)]
            if starts:
                part = starts[0]
            elif text.startswith('كتاب'):
                part = None
            current = dict(part=part, title=text, text=[]) if part else None
            if current:
                out.append(current)
        elif current is not None and text != current['title'] and not text.startswith('كتاب ' + part):
            current['text'].append(drop_footnote_numbers(text) if footnotes else text)
    out = [c for c in out if c['text']]
    # The Hanbali source repeats the start of one chapter just before the full one.
    out = [c for c, after in zip(out, out[1:] + [None])
           if not (after and c['title'] == after['title'] and after['text'][:len(c['text'])] == c['text'])]
    for c in out:
        if rejoin:
            c['text'] = join_split(c['text'])
    return out


def safina_chapters(raw):
    paras = [t for k, t in lines_of(raw) if k == 'para']
    whole = '\n'.join(paras).split('والله اعلم بالصواب')[0]
    sections = re.split(r'\(\s*فصل\s*\)\s*', whole)[1:]
    out, todo, current = [], list(SAFINA), None
    for s in sections:
        s = s.strip()
        hit = next((i for i, x in enumerate(todo) if s.startswith(x[0])), None)
        if hit is not None:
            if hit > 0:
                raise SystemExit(f'Missing section: {todo[0][0]}')
            _, part, title = todo.pop(0)
            current = dict(part=part, title=title, text=[]) if part else None
            if current:
                out.append(current)
        if current is not None:
            current['text'] += join_split([x for x in s.split('\n') if x.strip()])
    if todo:
        raise SystemExit(f'Missing sections: {[x[0] for x in todo]}')
    return out


def main():
    folder = sys.argv[1]
    os.makedirs('assets/fiqh', exist_ok=True)
    for key, book in BOOKS.items():
        raw = fetch(book, folder)
        if key == 'shafii':
            chapters = safina_chapters(raw)
        else:
            # القدوري and الرسالة have one ruling per line without full stops: don't rejoin.
            chapters = chapters_by_heading(book, raw, footnotes=key == 'hanbali', rejoin=key == 'hanbali')
        for i, c in enumerate(chapters, 1):
            c['id'] = i
            c['text'] = split_long(c['text'])
        haydh = [c['id'] for c in chapters if c['title'].startswith(book['haydh'])]
        assert len(haydh) == 1, (key, haydh)
        data = dict(id=key, title=book['title'], author=book['author'], died=book['died'],
                    source='https://github.com/OpenITI/' + book['path'].format('blob/master'),
                    haydh=haydh[0], chapters=chapters)
        with open(f'assets/fiqh/{key}.json', 'w', encoding='utf8') as f:
            json.dump(data, f, ensure_ascii=False, indent=1)
        print(key, len(chapters), 'chapters', os.path.getsize(f'assets/fiqh/{key}.json') // 1024, 'KB')


if __name__ == '__main__':
    main()
