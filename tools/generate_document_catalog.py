#!/usr/bin/env python3
"""Generate the bilingual, reviewed library index; no inferred purpose text."""
from __future__ import annotations
import html
import json
from pathlib import Path
import re
import shutil
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
DATA = Path(__file__).with_name('document_catalog.json')
LEGACY_CATEGORIES = {
    'standard': ('ACL・基本API', 'ACL and core APIs'),
    'structure': ('データ構造', 'Data structures'), 'graph': ('グラフ', 'Graphs'),
    'tree': ('木', 'Trees'), 'math': ('数論・多項式', 'Number theory and polynomials'),
    'dp': ('動的計画法', 'Dynamic programming'), 'string': ('文字列', 'Strings'),
    'geometry': ('幾何', 'Geometry'), 'algorithm': ('列挙・アルゴリズム', 'Enumeration and algorithms'),
    'bit': ('ビット演算', 'Bit operations'), 'monoid': ('代数構造', 'Algebraic structures'),
    'numeric': ('数値計算', 'Numerical computation'), 'header': ('入出力・解答UI', 'I/O and solution UI'),
    'other': ('ユーティリティ', 'Utilities'), 'ja': ('日本語API', 'Japanese API'),
}
LEVELS = {
    '1': ('入門', 'Introductory'), '2': ('基礎', 'Foundational'),
    '3': ('標準', 'Intermediate'), '4': ('応用', 'Advanced'),
    '5': ('発展', 'Specialized'), 'unrated': ('習熟度なし', 'Unrated'),
}


def classify(rows, taxonomy):
    """Join classifications by module ID instead of relying on source paths or order."""
    by_module = {row['module']: row for row in rows}
    assigned = set()
    ids = set()
    ordered = []
    tags = taxonomy['tags']
    assert set(tags) <= by_module.keys()
    for category in taxonomy['categories']:
        assert category['id'] not in ids, category['id']
        ids.add(category['id'])
        for group in category['groups']:
            assert group['id'] not in ids, group['id']
            ids.add(group['id'])
            for level in LEVELS:
                bucket = group['levels'].get(level)
                if not bucket:
                    continue
                assert all(bucket[lang].strip() for lang in ('ja', 'en'))
                for module in bucket['modules']:
                    assert module not in assigned, module
                    ordered.append(dict(by_module[module], subject=category, group=group, level=level,
                                        subject_tags=tags.get(module, [])))
                    assigned.add(module)
            assert group['levels'].keys() <= LEVELS.keys(), group['id']
    assert assigned == by_module.keys(), sorted(by_module.keys() - assigned)
    return ordered


GUIDES = [
    ('installation', 'Nimでの導入とローカル検証', 'Installation and local checks'),
    ('range_queries', '区間クエリの選び方', 'Choosing range query structures'),
    ('shortest_paths', '最短路の選び方', 'Choosing shortest path algorithms'),
    ('trees', '木のアルゴリズム', 'Tree algorithms'),
    ('strings', '文字列アルゴリズム', 'String algorithms'),
    ('polynomials', '畳み込み・FPS・漸化式', 'Convolution, FPS and recurrences'),
    ('fps_routes', '形式的冪級数の使い分け', 'Choosing formal power series APIs'),
    ('number_theory', '素数・約数・数論', 'Primes, divisors and number theory'),
    ('geometry', '幾何の使い分け', 'Geometry algorithms'),
    ('heuristics', 'AHC探索と独立候補', 'Heuristic search and independent candidates'),
    ('api_examples', '既存APIで短く書く実例', 'Shorter code with existing APIs'),
    ('version_compatibility', 'Nimバージョンと検証範囲', 'Nim versions and verification scope'),
    ('development_status', '開発成果と候補の状態', 'Development and candidate status'),
]

def esc(value):
    return html.escape(str(value), quote=True)

def links(text):
    # Both Markdown and HTML links in the older index are preserved below.
    return set(re.findall(r'\]\(([^)]+)\)', text)) | set(re.findall(r'href="([^"]+)"', text))

def reference_url(url):
    """Match the destination rendered by the Markdown link converter."""
    if not url or url.startswith(("#", "/", "../")) or urlsplit(url).scheme:
        return url
    path, separator, fragment = url.partition("#")
    if path.endswith(".md"):
        path = path.removesuffix(".md") + ".html"
    return "./" + path.removeprefix("./") + separator + fragment


def display_name(row, lang):
    name = esc(row['name_' + lang])
    algorithm = esc(row.get('algorithm', ''))
    style = row.get('name_style', 'primary')
    if style == 'inline':
        return f'{name}（{algorithm}）' if lang == 'ja' else f'{name} ({algorithm})'
    if style == 'secondary':
        return f'{name}<span class="catalog-name-note">{algorithm}</span>'
    return name

def catalog_options(taxonomy, lang):
    ja = lang == 'ja'
    fields = ['<option value="">' + ('すべての分野' if ja else 'All subjects') + '</option>']
    for category in taxonomy['categories']:
        fields.append(f'<optgroup label="{esc(category[lang])}">')
        fields.append(f'<option value="{esc(category["id"])}">{esc(category[lang])}</option>')
        for group in category['groups']:
            fields.append(f'<option value="{esc(group["id"])}">　{esc(group[lang])}</option>')
        fields.append('</optgroup>')
    levels = ['<option value="">' + ('すべての習熟度' if ja else 'All levels') + '</option>']
    for key, names in LEVELS.items():
        label = names[not ja] if key == 'unrated' else f'Lv.{key} {names[not ja]}'
        levels.append(f'<option value="{key}">{label}</option>')
    return ''.join(fields), ''.join(levels)


LEVEL_CRITERIA = (
    ('基本的なNimの構文や入出力で使える。', 'Use with basic Nim syntax or I/O.'),
    ('数列、グラフ、整数などの代表的な操作と前提を知っている。', 'Know common operations and constraints on sequences, graphs or integers.'),
    ('半開区間、単調性、モノイドなど、API固有の契約を判断する。', 'Choose the API using contracts such as half-open ranges, monotonicity or monoids.'),
    ('複数の手法を組み合わせるか、代数・更新順序などの強い前提を確認する。', 'Combine techniques or check stronger assumptions about algebra or update order.'),
    ('形式級数、動的木、数値最適化などの専門知識を前提にする。', 'Apply specialized knowledge such as formal series, dynamic trees or numerical optimization.'),
    ('内部部品や非公開試作。必要に応じて上位APIを参照する。', 'Internal helpers or private prototypes. Refer to the higher-level API when applicable.'),
)


def level_legend(lang):
    ja = lang == 'ja'
    ln = 0 if ja else 1
    summary = '習熟度の目安（判定基準）' if ja else 'What the learning levels mean'
    explanation = ('APIを使うために必要な知識の目安です。AtCoder公式Difficultyとは別の指標です。'
                   if ja else 'Levels describe the knowledge needed to use an API. AtCoder problem Difficulty is a separate measure.')
    rows = []
    for (key, names), criteria in zip(LEVELS.items(), LEVEL_CRITERIA, strict=True):
        title = names[ln] if key == 'unrated' else f'Lv.{key} {names[ln]}'
        rows.append(f'<dt>{esc(title)}</dt><dd>{esc(criteria[ln])}</dd>')
    return (f'<details id="catalog-level-legend" class="catalog-help"><summary>{esc(summary)}</summary>'
            f'<p>{esc(explanation)}</p><dl>{"".join(rows)}</dl></details>')


def render(rows, taxonomy, lang, old):
    ja = lang == 'ja'; ln = 0 if ja else 1
    legacy = json.loads(DATA.with_name('document_catalog_legacy.json').read_text())[lang]
    labels = ['ライブラリ名', '用途', 'import方法', '主なAPI'] if ja else ['Library', 'Purpose', 'Import', 'Main APIs']
    search = '名前・用途・import・APIを検索' if ja else 'Search names, purpose, imports and APIs'
    categories, levels = catalog_options(taxonomy, lang)
    orders = [('subject', '分野別', 'Subject'), ('level', '難易度順', 'Difficulty'), ('name', '名前順', 'Name')]
    sort_options = ''.join(f'<option value="{key}">{names[ln]}</option>' for key, *names in orders)
    out = ['# Nim-ACL', '', '<!-- NIM_ACL_HOME_NAV_START -->',
           '<h2 id="' + ('_1' if ja else 'library-map') + '">' +
           ('アルゴリズム辞典' if ja else 'Algorithm encyclopedia') + '</h2>', '',
           '[English documentation](../document_en/index.html)' if ja else '[日本語ドキュメント](../document_ja/index.html)', '',
           '対象は公開済みv0.5.3です。非収録の項目には同版の使い方を案内します。' if ja else 'Reference for the released v0.5.3. Unavailable entries link to alternatives in that release.', '',
           '解きたい問題や必要な操作から探せます。名前を選ぶと使い方と制約を確認できます。' if ja else 'Find an algorithm by the problem it solves or the operations it supports. Open its name for examples and requirements.', '',
           '<details id="catalog-quicklinks" class="catalog-quicklinks" open>',
           '<summary>' + ('標準API・最近の改善へのリンク' if ja else 'Standard APIs and recent improvements') + '</summary>',
           '<h3 id="' + ('api' if ja else 'start-with-the-standard-apis') + '">' + ('まず使う標準API' if ja else 'Start with the standard APIs') + '</h3>',
           '<p><a href="./segtree.html">Segment Tree</a> · <a href="./lazysegtree.html">Lazy Segment Tree</a> · <a href="./fenwicktree.html">Fenwick Tree</a> · <a href="./dsu.html">DSU</a></p>',
           '<h3 id="' + ('api_1' if ja else 'recently-added-or-substantially-improved') + '">' + ('最近追加・整備されたAPI' if ja else 'Recently added or substantially improved') + '</h3>',
           '<p><a href="./extra/math/matrix.html">Matrix</a> · <a href="./extra/math/fps.html">FPS</a> · <a href="./extra/graph/graph.html">Graph</a> · <a href="./extra/other/itertools.html">Itertools</a></p>',
           '</details>', '',
           '<h3 id="' + ('_2' if ja else 'additional-libraries-by-category') + '">' +
           ('ライブラリ一覧' if ja else 'Libraries by category') + '</h3>', '',
           '<section class="catalog" aria-label="' + ('ライブラリ索引' if ja else 'Library index') + '">',
           '<div class="catalog-controls">',
           f'<label for="catalog-search">{search}<input id="catalog-search" type="search" placeholder="segtree / 木 / BIT" autocomplete="off" aria-describedby="catalog-help"></label>',
           f'<label for="catalog-category">' + ('分野' if ja else 'Category') + f'<select id="catalog-category">{categories}</select></label>',
           '<label for="catalog-level">' + ('習熟度' if ja else 'Learning level') + f'<select id="catalog-level">{levels}</select></label>',
           '<label for="catalog-order">' + ('並び順' if ja else 'Sort by') + f'<select id="catalog-order">{sort_options}</select></label>',
           '<button type="button" id="catalog-clear">' + ('絞り込み解除' if ja else 'Clear filters') + '</button></div>',
           ('<p class="catalog-help" id="catalog-availability" hidden><label>'
            '<input id="catalog-show-unavailable" type="checkbox"> '
            + ('v0.5.3に非収録の項目も表示' if ja else 'Show items unavailable in v0.5.3')
            + '</label></p>') if any(row.get('release_unavailable') for row in rows) else '',
           '<p id="catalog-help" class="catalog-help">' + ('日英名・略称に対応。複数語はスペース区切り。検索: /' if ja else 'Names and aliases in both languages. Separate terms with spaces; / to search.') + '</p>',
           level_legend(lang),
           f'<p id="catalog-count" role="status" aria-live="polite">{len(rows)} ' + ('件' if ja else 'libraries') + '</p>',
           '<table class="catalog-table" role="table" data-order="subject"><caption class="sr-only">' + ('Nim-ACLライブラリ一覧' if ja else 'Nim-ACL libraries') + '</caption>',
           '<thead role="rowgroup"><tr role="row">' + ''.join(f'<th scope="col" role="columnheader">{x}</th>' for x in labels) + '</tr></thead><tbody role="rowgroup">']
    anchors = []
    placed = {}
    for anchor in legacy['anchors']:
        target = ' data-category-target="' + esc(anchor['category']) + '"' if anchor['category'] else ''
        if anchor['category'] in LEGACY_CATEGORIES:
            legacy_name = LEGACY_CATEGORIES[anchor['category']][ln]
            target += ' data-category-name="' + esc(('旧分類・' if ja else 'Previous category: ') + legacy_name) + '"'
        node = '<span class="legacy-anchor" id="' + esc(anchor['id']) + '"' + target + ' aria-hidden="true"></span>'
        section = anchor.get('section', 'catalog')
        if section == 'catalog': anchors.append(node)
        else: placed.setdefault(section, []).append(node)
    out[2:2] = placed.get('top', [])
    anchor_position = next(i for i, line in enumerate(out) if line.startswith('<section class="catalog"'))
    out[anchor_position:anchor_position] = anchors
    previous_subject = previous_group = None
    for row in rows:
        name, purpose = row['name_' + lang], row['purpose_' + lang]
        subject, group, level = row['subject'], row['group'], row['level']
        for key, entry, previous, depth in (
            ('subject', subject, previous_subject, 4), ('group', group, previous_group, 5),
        ):
            if previous != entry['id']:
                out.append(f'<tr role="row" class="catalog-heading catalog-heading-{key}" data-{key}-heading="{esc(entry["id"])}">'
                           f'<th colspan="4"><span role="heading" aria-level="{depth}">{esc(entry[lang])}</span></th></tr>')
        previous_subject, previous_group = subject['id'], group['id']
        context = f'<span class="catalog-row-context">{esc(subject[lang])} › {esc(group[lang])}</span>'
        level_name = '' if level == 'unrated' else f'Lv.{level} {LEVELS[level][ln]}'
        metadata = context + (f'<span class="catalog-row-meta">{esc(level_name)}</span>' if level_name else '')
        terms = '\n'.join([row['name_ja'], row['name_en'], row['purpose_ja'], row['purpose_en'],
                           row['module'], row['import_code'], row.get('algorithm', ''),
                           subject['ja'], subject['en'], group['ja'], group['en']] +
                          row.get('abbreviations', []) + row['apis'] + row['aliases'] + row['subject_tags'])
        url = './' + row['module'] + '.html'
        warning = row.get('availability', '')
        api = ' · '.join('<code>' + esc(x) + '</code>' for x in row['apis']) if row['apis'] else ('<span>公開APIなし</span>' if ja else '<span>No public API</span>')
        if row.get('kind') == 'guide': api = 'ガイド' if ja else 'Guide'
        title = ' title="' + esc(warning) + '"' if warning else ''
        search_terms = esc(terms).replace('\n', '&#10;')
        import_cell = (
            f'<div class="catalog-import"><code>{esc(row["import_code"])}</code>'
            f'<button class="copy-import" type="button" data-copy="{esc(row["import_code"])}" aria-label="{esc(name)}: '
            + ('import文をコピー' if ja else 'copy import') + '">'
            + ('コピー' if ja else 'Copy') + '</button></div>'
        )
        availability_marker = ''
        if row.get('release_unavailable'):
            availability_marker = ' data-release-unavailable="true"'
            label = 'v0.5.3 非収録' if ja else 'Unavailable in v0.5.3'
            import_cell = '<span class="catalog-unavailable">' + label + '</span>'
            api = '—'

        out.append(f'<tr role="row" data-category="{esc(subject["id"])}" data-group="{esc(group["id"])}" '
                   f'data-legacy-category="{esc(row["category"])}" data-level="{level}" data-name="{esc(name)}" data-search="{search_terms}"{availability_marker}>'
                   f'<td role="cell" data-label="{labels[0]}"><a href="{esc(url)}"{title}>{display_name(row, lang)}</a>{metadata}</td>'
                   f'<td role="cell" data-label="{labels[1]}">{esc(purpose)}</td>'
                   f'<td role="cell" data-label="{labels[2]}">{import_cell}</td>'
                   f'<td role="cell" data-label="{labels[3]}">{api}</td></tr>')
    out += ['</tbody></table>', '<p id="catalog-empty" hidden>' + ('一致するライブラリがありません。' if ja else 'No matching libraries.') + '</p>',
            '<p id="catalog-copy-status" role="status" aria-live="polite"></p>', '</section>', '',
            *placed.get('guides', []), '<h3 id="_3">ガイド</h3>' if ja else '### Guides', '']
    for slug, j, e in GUIDES:
        out.append(f'- [{j if ja else e}](./guide/{slug}.html)')
    out += ['', '<h3 id="_4">ドキュメントの構成</h3>' if ja else '### Documentation structure', '',
            '索引は機能の入口、個別ページは仕様、ガイドは選び方と学習のための説明です。' if ja else 'The index helps you find a tool; individual references specify its contract; guides explain when to use it.', '',
            '<!-- NIM_ACL_HOME_NAV_END -->', '']
    out += [*placed.get('installation', []),
            '<h2 id="catalog-installation">' + ('導入と対応環境' if ja else 'Installation and version policy') + '</h2>', '',
            'リポジトリのルートで `nim cpp --path:./src main.nim` とコンパイルします。[Nimでの導入](./guide/installation.html)と[版ごとの確認範囲](./guide/version_compatibility.html)を参照してください。' if ja else 'From the repository root, compile with `nim cpp --path:./src main.nim`. See [installation](./guide/installation.html) and [version scope](./guide/version_compatibility.html).', '',
            *placed.get('conventions', []), '<h2 id="catalog-conventions">' + ('前提と表記' if ja else 'Conventions') + '</h2>', '',
            '各ライブラリの有効入力・代数条件・エラー契約を優先します。累乗では $0^0=1$ とします。多重辺・自己ループは個別の説明で制限されない限り扱えます。上流ACLの `ll` / `ull` 等はC++の型表記です。' if ja else 'Follow each reference for valid inputs, algebraic requirements and error contracts. Powers use $0^0=1$. Parallel edges and self-loops are allowed unless a reference restricts them. Upstream ACL abbreviations such as `ll` and `ull` refer to C++ types.', '',
            *placed.get('appendix', []), '<h2 id="catalog-appendix">' + ('補足資料' if ja else 'Further reference') + '</h2>', '',
            '[Appendix / FAQ](./appendix.html)', '',
            *placed.get('verification', []), '<h2 id="catalog-verification">' + ('検証と練習問題' if ja else 'Verification and practice') + '</h2>', '',
            '[AtCoder practice2](https://atcoder.jp/contests/practice2?lang=' + lang + ') · [Library Checker](./guide/library_checker_coverage.html)', '',
            *placed.get('license', []), '<h2 id="catalog-license">' + ('ライセンスについて' if ja else 'License information') + '</h2>', '',
            'Nim-ACLのライセンスはリポジトリの `LICENSE`（CC0）を参照してください。既存のライセンス本文は変更していません。' if ja else 'See the repository-root `LICENSE` (CC0) for Nim-ACL. The existing license text is unchanged.', '']
    # Preserve old guide URLs and all links that are not represented in the new table.
    rendered = '\n'.join(out)
    known = {reference_url(url) for url in links(rendered)}
    additional = sorted({reference_url(url) for url in links(old) | set(legacy['links'])} - known)
    if additional:
        out += ['<h2 id="_5">既存のガイドと参照先</h2>' if ja else '## Existing guides and references', '']
        for url in additional:
            if url.startswith('#'): continue
            label = url.split('#')[0].rsplit('/', 1)[-1].replace('.html', '').replace('.md', '').replace('_', ' ')
            out.append(f'- [{label or "Reference"}]({url})')
    return '\n'.join(out) + '\n'

def main():
    data = json.loads(DATA.read_text()); rows = data['libraries']
    assert len({r['module'] for r in rows}) == len(rows)
    for row in rows:
        exists = (ROOT / 'src/atcoder' / (row['module'] + '.nim')).is_file()
        assert exists != bool(row.get('release_unavailable')), row['module']
        assert row['category'] in LEGACY_CATEGORIES
        assert (row['import_code'].startswith(('import atcoder/', 'include atcoder/')) if exists
                else not row['import_code'] and not row['apis'])
        assert row.get('name_style', 'primary') in ('primary', 'inline', 'secondary')
        assert row.get('name_style', 'primary') == 'primary' or row.get('algorithm')
        for lang in ('ja', 'en'):
            text = row['purpose_' + lang]
            assert text and not any(x in text for x in ['自動生成された下書き', '…', '\n']), row['module']
            assert (ROOT / ('document_' + lang) / (row['module'] + '.md')).exists(), (lang, row['module'])
    taxonomy = json.loads(DATA.with_name('document_catalog_taxonomy.json').read_text())
    ordered = classify(rows, taxonomy)
    for lang in ('ja', 'en'):
        directory = ROOT / ('document_' + lang)
        path = directory / 'index.md'
        old = path.read_text()
        new = render(ordered, taxonomy, lang, old)
        assert {reference_url(url) for url in links(old)} <= {reference_url(url) for url in links(new)}, 'Existing index links must remain accessible'
        path.write_text(new)
        for name in ('catalog.css', 'catalog.js'):
            asset = Path(__file__).with_name('doc_assets') / name
            shutil.copyfile(asset, directory / 'lib' / name)
    print(f'CATALOG_GENERATED={len(rows)} languages=ja,en')

if __name__ == '__main__': main()
