#!/usr/bin/env python3

from pathlib import Path
from audit_document_catalog_rows import catalog_rows
import unicodedata

ROOT = Path(__file__).resolve().parent.parent


def nfc(value: str) -> str:
    return unicodedata.normalize("NFC", value)


path_map = {
    nfc(str(path.relative_to(ROOT))): path
    for path in ROOT.rglob("*")
    if ".git" not in path.parts
}

documents = {
    "document_ja/extra/ja/graph/最小全域木.md": (
        "# 最小全域木（Kruskal）",
        "minimum_spanning_tree",
    ),
    "document_ja/extra/ja/graph/最小全域有向木.md": (
        "# 最小全域有向木（Chu–Liu/Edmonds）",
        "directedmst",
    ),
    "document_ja/extra/ja/structure/素集合データ構造.md": (
        "# 素集合データ構造（Union-Find）",
        "unionfind",
    ),
    "document_ja/extra/graph/virtual_tree.md": (
        "# Auxiliary Tree（Virtual Tree／仮想木）",
        "abc340/editorial/",
        "abc359/editorial/",
        "euler_tour.md",
    ),
    "document_en/extra/graph/virtual_tree.md": (
        "# Auxiliary Tree (Virtual Tree)",
        "abc340/editorial/",
        "abc359/editorial/",
        "euler_tour.md",
    ),
}

draft_markers = (
    "自動生成された下書き",
    "automatically generated draft",
    "TODO",
)

errors = []

for relative, tokens in documents.items():
    path = path_map.get(nfc(relative))

    if path is None:
        errors.append(
            f"missing document: {relative}"
        )
        continue

    text = path.read_text(
        encoding="utf-8",
        errors="replace",
    )

    for token in tokens:
        if token not in text:
            errors.append(
                f"missing token: {relative}: {token}"
            )

    for marker in draft_markers:
        if marker.lower() in text.lower():
            errors.append(
                f"draft marker remains: {relative}: {marker}"
            )

    html_path = path_map.get(
        nfc(relative[:-3] + ".html")
    )

    if html_path is None:
        errors.append(
            f"missing generated HTML: {relative}"
        )
        continue

    html = html_path.read_text(
        encoding="utf-8",
        errors="replace",
    )

    if 'target="_blank"' not in html:
        errors.append(
            f"external links lack target=_blank: {html_path}"
        )

for lang in ("ja", "en"):
    relative = f"document_{lang}/index.md"
    text = (ROOT / relative).read_text(encoding="utf-8")
    rows = catalog_rows(text)
    modules = [name.removeprefix("document_ja/").removesuffix(".md")
               for name in documents if name.startswith("document_ja/")]
    for module in modules:
        url = f"./{module}.html"
        if rows.links.count(url) != 1:
            errors.append(f"expected one index link: {relative}: {url}")
        if f"]({module}.md)" in text:
            errors.append(f"automatic duplicate remains: {relative}: {module}")

if errors:
    print("CURATED_DOCS_AUDIT=NG")

    for error in errors:
        print(error)

    raise SystemExit(1)

print("CURATED_DOCS_AUDIT=OK")
print("PRIMARY_NAME_POLICY=authoritative_or_common_first")
print("ALTERNATIVE_NAMES=parenthesized")
print("CURATED_DOCUMENTS=5")
