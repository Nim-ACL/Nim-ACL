#!/usr/bin/env python3
"""Render the reviewed AAL assessment and pinned official LC runner inventory."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[1]
def main():
    data=json.loads((ROOT/'tools/algorithm_coverage.json').read_text())
    lc=json.loads((ROOT/'tools/library_checker_coverage.json').read_text())
    definitions=[('A','十分に実装済み','Implemented'),('B','実装済み、説明・例を補強','Implemented; improve examples'),('C','部分的に実装済み','Partially implemented'),('D','既存部品の組合せで対応','Compose existing parts'),('E','未実装、追加価値あり','Missing and valuable'),('F','APIより解説を優先','Prefer explanation')]
    for lang in ['ja','en']:
        ja=lang=='ja';root=ROOT/('document_'+lang)/'guide'
        lines=['# '+('AtCoder Algorithm Lectures・Library Checker 対応表' if ja else 'AtCoder Algorithm Lectures and Library Checker coverage'),'','Reviewed / 確認日: '+data['reviewed'],'',
            '[AAL](https://info.atcoder.jp/entry/algorithm_lectures/index) · [2026 history](https://info.atcoder.jp/entry/algorithm_lectures/history_2026) · [Library Checker](https://judge.yosupo.jp/) · [Problem inventory](library_checker_coverage.html)','',
            'LC source: [`'+lc['official_commit']+'`](https://github.com/yosupo06/library-checker-problems/commit/'+lc['official_commit']+').','',
            '公式の本文・図・コードを転載せず、既存実装との対応を独自に評価しています。未分類を未実装やFAILとみなしません。ローカル試験とオンラインACは区別します。' if ja else 'This independent source review links to official explanations without reproducing their text, figures or code. Unclassified does not mean missing or failed. Local tests are distinct from online AC.','',
            '| 区分 | 意味 |' if ja else '| Class | Meaning |','|---|---|']
        lines+=['| '+key+' | '+(j if ja else e)+' |' for key,j,e in definitions]
        lines+=['','| 講座・課題 | 区分 | 既存module・API | 対応範囲 |' if ja else '| Lecture / task | Class | Existing module / API | Scope |','|---|---|---|---|']
        for row in data['topics']:
            assert row['classification'] in 'ABCDEF'
            if row['module']:assert (ROOT/'src/atcoder'/(row['module']+'.nim')).exists()
            title=row['topic'] if ja else row['topic_en'];url=row['aal_url'];name=f'[{title}]({url})' if url else title+' (LC / related)'
            module='`atcoder/'+row['module']+'`' if row['module'] else '—'
            notes=row['notes']+' '+row['priority'] if ja else row['notes_en']
            apis = row['apis'] if ja else row.get('apis_en', row['apis'])
            lines+=['| '+name+' | '+row['classification']+' | '+module+'<br>'+apis+' | '+notes+' |']
        lines+=['','## '+('優先順位と誤検出の訂正' if ja else 'Priorities and corrected detection'),'','HLD、体上のBM、有理型母関数のBostan–Mori型処理、集合変換、凸min-plusを再利用します。先に既存APIの説明とバージョン互換性を改善し、Prüfer境界、Dirichlet、Pfaffian、少数terminal Steinerを独立候補として検討します。' if ja else 'Reuse HLD, field-based BM, rational-series Bostan–Mori, subset transforms and convex min-plus convolution. Improve discoverability and version compatibility first. Consider Prüfer boundaries, Dirichlet operations, Pfaffians and few-terminal Steiner DP as independent candidates.','',
            '## '+('既存の講座リンク' if ja else 'Retained lecture links'),'']
        lines+=['- ['+url.rsplit('/',1)[-1].replace('_',' ')+']('+url+')' for url in data['retained_lecture_links']]
        (root/'atcoder_algorithm_lectures_coverage.md').write_text('\n'.join(lines)+'\n')
        lines=['# Library Checker coverage','','[Library Checker](https://judge.yosupo.jp/) · [Pinned official source](https://github.com/yosupo06/library-checker-problems/tree/'+lc['official_commit']+')','','Reviewed / 確認日: '+lc['reviewed']+'; '+str(len(lc['problems']))+' official problems.','',
            '検証プログラムの存在をソースから照合した一覧です。存在はACの証明ではなく、未検出は未実装という意味ではありません。重点課題は[AAL対応表](atcoder_algorithm_lectures_coverage.html)を参照してください。' if ja else 'This table records verification programs found in the source tree. Presence is not an online AC certificate; absence does not prove that a library is missing. See the [AAL assessment](atcoder_algorithm_lectures_coverage.html) for reviewed priority topics.','',
            '| Problem | Verification source | Status |','|---|---|---|']
        for row in lc['problems']:
            for program in row['verification_programs']:assert (ROOT/program['file']).exists()
            source='<br>'.join('`'+p['file']+'`' for p in row['verification_programs']) or '—'
            status=('検証プログラムあり（認証別）' if ja else 'Runner present; certificate separate') if row['verification_programs'] else ('未分類' if ja else 'Unclassified')
            note = row.get('notes_' + lang, '')
            if note:
                modules = row.get('reviewed_modules', [])
                for module in modules:
                    assert (ROOT/'src/atcoder'/(module+'.nim')).exists()
                    assert (ROOT/('document_'+lang)/(module+'.md')).exists()
                links = ' · '.join('['+module.rsplit('/',1)[-1]+'](../'+module+'.html)' for module in modules)
                status += '<br>' + links + ': ' + note.replace('|', '&#124;')
            lines+=['| ['+row['problem']+']('+row['url']+') | '+source+' | '+status+' |']
        (root/'library_checker_coverage.md').write_text('\n'.join(lines)+'\n')
    print('COVERAGE_GENERATED',len(data['topics']),len(lc['problems']))
if __name__=='__main__':main()
