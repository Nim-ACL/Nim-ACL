#!/usr/bin/env python3
"""Audit catalogue provenance, public-entry coverage and retained navigation."""
from pathlib import Path
import hashlib, json, re, sys
from html.parser import HTMLParser
from urllib.parse import unquote, urlsplit
ROOT=Path(__file__).resolve().parents[1]
class Page(HTMLParser):
    def __init__(self):super().__init__();self.links=[];self.ids=[]
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if attrs.get('id'):self.ids.append(attrs['id'])
        for key in ['href','src']:
            if attrs.get(key):self.links.append(attrs[key])

def closure(module,seen=None):
    seen=set() if seen is None else seen
    if module in seen:return ''
    seen.add(module);p=ROOT/'src'/(module+'.nim')
    if not p.exists():return ''
    text=p.read_text();parts=[text]
    for path in re.findall(r'(?:import|include|export)\s+(atcoder/[\w/]+)',text):parts.append(closure(path,seen))
    for prefix,names in re.findall(r'(atcoder/[\w/]+)/\[([^\]]+)\]',text):
        for name in names.split(','):parts.append(closure(prefix+'/'+name.strip(),seen))
    return '\n'.join(parts)

def normalize(text):return text.replace('_','').lower()

def export_markers(text):
    # This is a static screen for misspelled or private names. Conditional
    # declarations and imports still require separate compile checks.
    return {
        normalize(name.strip('`'))
        for name in re.findall(r'(`[^`\n]+`|\w+)\s*\*(?=\s*[:=,(\[{])', text)
    }

def main():
    data=json.loads((ROOT/'tools/document_catalog.json').read_text());rows=data['libraries'];legacy=json.loads((ROOT/'tools/document_catalog_legacy.json').read_text());errors=[]
    require=lambda condition,message:errors.append(message) if not condition else None
    require(len({r['module'] for r in rows})==len(rows),'duplicate module')
    for row in rows:
        module=row['module'];source=ROOT/'src/atcoder'/(module+'.nim')
        require(not re.search('[\u3040-\u30ff\u3400-\u9fff]',row['name_en']),module+': English display name still contains Japanese')
        if row.get('release_unavailable'):
            require(not source.exists() and not row['import_code'] and not row['apis'],module+': unavailable entry has executable API')
            for lang in ['ja','en']:
                require((ROOT/('document_'+lang)/(module+'.md')).exists(),module+': missing '+lang+' availability page')
            continue
        require(hashlib.sha256(source.read_bytes()).hexdigest()==row['source_sha256'],module+': source changed since review')
        marked=export_markers(closure('atcoder/'+module))
        for api in row['apis']:require(normalize(api) in marked,module+': API has no export marker in source/imports: '+api)
        # Known retained prototype: textual occurrence of [] is not an export.
        if module == 'extra/other/tuple_index':
            require(row.get('interface_status') == 'private_prototype', module+': prototype classification lost')
            require(not row['apis'], module+': private macros presented as public APIs')
            require(row['import_code'] == 'import atcoder/extra/other/tuple_indexing', module+': public alternative import lost')
            require(not re.search(r'^\s*(?:proc|func|macro|iterator|template)\s+(?:`[^`]+`|[A-Za-z_]\w*)\s*\*', source.read_text(), re.M), module+': source visibility changed; review classification')

        if module == 'extra/structure/tree_backends':
            require(row.get('interface_status') == 'documentation_guide', module+': guide classification lost')
            require(not row['apis'], module+': documentation-only module presented as operation API')
            require(row['import_code'] == 'import atcoder/extra/structure/sorted_set_map', module+': recommended container import lost')
            require('Documentation-only module.' in source.read_text(), module+': source role changed; review required')

        for lang in ['ja','en']:
            require((ROOT/('document_'+lang)/(module+'.md')).exists(),module+': missing '+lang+' reference')
            require(not any(x in row['purpose_'+lang] for x in ['自動生成された下書き','…','\n']),module+': invalid purpose')
    for lang in ['ja','en']:
        p=ROOT/('document_'+lang)/'index.html';page=Page();page.feed(p.read_text());require(len(page.ids)==len(set(page.ids)),lang+': duplicate HTML id')
        raw=p.read_text()
        require(raw.count('data-category="')==len(rows),lang+': wrong row count')
        for anchor in legacy[lang]['anchors']:require(anchor['id'] in page.ids,lang+': missing old anchor '+anchor['id'])
        for link in page.links:
            parsed=urlsplit(link)
            if parsed.scheme or parsed.netloc or not parsed.path:continue
            target=(p.parent/unquote(parsed.path)).resolve()
            require(target.exists(),lang+': missing local index target '+link)
        require('@{' not in raw,lang+': unresolved template placeholder')
    result=dict(status='FAIL' if errors else 'PASS',libraries=len(rows),languages=['ja','en'],errors=errors,api_proof='Export markers in module/import closure. Re-exports, compiler profiles and overloads require separate checks.')
    print(json.dumps(result,ensure_ascii=False,indent=2));return 1 if errors else 0
if __name__=='__main__':sys.exit(main())
