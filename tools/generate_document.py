#!/usr/bin/env python3
from __future__ import annotations

from pathlib import Path
import html
import json
import os
import re
import sys
import tomllib
from typing import Any


TOOL_DIR = Path(__file__).resolve().parent
ROOT = TOOL_DIR.parent
EXAMPLE_DIR = ROOT / "test" / "example"
PROBLEMS_TOML = EXAMPLE_DIR / "problems.toml"


def rel_link(from_path: Path, to_path: Path) -> str:
    return os.path.relpath(to_path, from_path.parent).replace(os.sep, "/")


def flatten_toml(data: dict, prefix: str = "") -> dict[str, str]:
    result: dict[str, str] = {}

    for key, value in data.items():
        full_key = f"{prefix}.{key}" if prefix else key
        if isinstance(value, dict):
            result.update(flatten_toml(value, full_key))
        else:
            result[full_key] = str(value)

    return result


def load_keywords(doc_dir: Path) -> dict[str, str]:
    path = doc_dir / "keywords.toml"
    if not path.exists():
        return {}

    with path.open("rb") as f:
        data = tomllib.load(f)

    keywords = flatten_toml(data)

    for key, value in list(keywords.items()):
        keywords.setdefault(key.split(".")[-1], value)

    return keywords


def default_keyword_replacements(lang: str) -> dict[str, str]:
    if lang == "ja":
        return {
            "keyword.constraints": '<h4 class="doc-keyword">制約</h4>',
            "keyword.complexity": '<h4 class="doc-keyword">計算量</h4>',
        }

    return {
        "keyword.constraints": '<h4 class="doc-keyword">Constraints</h4>',
        "keyword.complexity": '<h4 class="doc-keyword">Complexity</h4>',
    }


def load_problem_metadata() -> dict[str, dict[str, str]]:
    """Load example metadata from test/example/problems.toml.

    This is intentionally flexible because old ACL-derived problems.toml
    files have changed shape over time.
    """
    if not PROBLEMS_TOML.exists():
        return {}

    with PROBLEMS_TOML.open("rb") as f:
        data = tomllib.load(f)

    result: dict[str, dict[str, str]] = {}

    def normalize_key(k: str) -> str:
        return k.strip().replace(".", "_")

    def walk(obj: Any, path: list[str]) -> None:
        if isinstance(obj, dict):
            url = obj.get("url") or obj.get("problem") or obj.get("link")
            if isinstance(url, str) and path:
                key = normalize_key(path[-1])
                result.setdefault(key, {})["url"] = url
                result.setdefault(normalize_key(".".join(path)), {})["url"] = url
                result.setdefault(normalize_key(f"example_{path[-1]}"), {})["url"] = url

            for k, v in obj.items():
                walk(v, path + [str(k)])

    walk(data, [])

    flat = flatten_toml(data)
    for k, v in flat.items():
        if v.startswith("http://") or v.startswith("https://"):
            parts = k.split(".")
            for candidate in [parts[-1], ".".join(parts), f"example_{parts[-1]}"]:
                result.setdefault(normalize_key(candidate), {})["url"] = v

    return result


PROBLEM_METADATA = load_problem_metadata()


def find_example_file(name: str) -> Path | None:
    key = name.strip()
    key_under = key.replace(".", "_")

    candidates = [
        EXAMPLE_DIR / f"example_{key}.nim",
        EXAMPLE_DIR / f"{key}.nim",
        EXAMPLE_DIR / f"{key_under}.nim",
        EXAMPLE_DIR / f"example_{key_under}.nim",
    ]

    for path in candidates:
        if path.exists():
            return path

    if EXAMPLE_DIR.exists():
        for path in sorted(EXAMPLE_DIR.rglob("*.nim")):
            stem = path.stem
            if stem in {key, f"example_{key}", key_under, f"example_{key_under}"}:
                return path

    return None


def strip_example_metadata(text: str) -> str:
    text = re.sub(r'^\s*#\s*verification-helper:.*?\n', '', text, flags=re.M)
    text = re.sub(r'^\s*discard\s+""".*?"""\s*\n', '', text, flags=re.S)
    return text.strip("\n")


def example_url_for(name: str, path: Path | None) -> str | None:
    keys = [name, name.replace(".", "_")]

    if path is not None:
        keys += [
            path.stem,
            path.stem.replace("example_", "", 1),
        ]

    for key in keys:
        meta = PROBLEM_METADATA.get(key.replace(".", "_"))
        if meta and "url" in meta:
            return meta["url"]

    return None


def render_example(name: str, lang: str) -> str:
    """Render @{example.foo} as an Ace-powered Nim code block with source URL."""
    file_key = name.split(":", 1)[0].strip()

    path = find_example_file(file_key)
    if path is None:
        raise FileNotFoundError(
            f"{lang}: example {name!r} is missing under {EXAMPLE_DIR}; "
            "include the tracked test/example directory in the documentation build"
        )

    code = strip_example_metadata(path.read_text(encoding="utf-8"))
    if not code.strip():
        raise ValueError(f"{lang}: example {name!r} is empty in {path}")
    escaped_code = html.escape(code)

    url = example_url_for(file_key, path)
    if url:
        escaped_url = html.escape(url)
        caption = (
            f'<p class="example-caption">'
            f'{("練習問題" if lang == "ja" else "Practice problem")}: <a href="{escaped_url}">{escaped_url}</a>'
            f'</p>\n'
        )
    else:
        caption = ""

    return f'{caption}<div class="sample-code">{escaped_code}</div>'


def replace_placeholders(text: str, keywords: dict[str, str], lang: str) -> str:
    fixed = default_keyword_replacements(lang)

    def repl(m: re.Match[str]) -> str:
        key = m.group(1).strip()

        if key.startswith("example."):
            return render_example(key[len("example."):], lang)

        if key in fixed:
            return fixed[key]

        if key in keywords:
            return keywords[key]

        short_key = key.split(".")[-1]
        if short_key in keywords:
            return keywords[short_key]

        return m.group(0)

    return re.sub(r"@\{([^}]+)\}", repl, text)


def title_from_markdown(text: str) -> str:
    for line in text.splitlines():
        if line.startswith("# "):
            return line[2:].strip()
    return "Nim-ACL"


def rewrite_markdown_links(body: str) -> str:
    return re.sub(
        r'href="([^"]+)\.md(#.*?)?"',
        lambda m: f'href="{m.group(1)}.html{m.group(2) or ""}"',
        body,
    )


def render_markdown(text: str) -> str:
    try:
        import markdown
    except ModuleNotFoundError:
        print(
            "error: Python package 'markdown' is required.\n"
            "Install it in a virtual environment:\n"
            "  python3 -m venv .venv\n"
            "  source .venv/bin/activate\n"
            "  python -m pip install -r tools/requirements.txt\n"
            "  python tools/generate_document.py",
            file=sys.stderr,
        )
        raise

    # Older releases can consume the rest of a document after code like `p<n`.
    if markdown.__version_info__[:2] < (3, 9):
        raise RuntimeError(
            f"Python-Markdown {markdown.__version__} is too old; install "
            "Markdown >= 3.9 from tools/requirements.txt to preserve inline code "
            "and heading anchors"
        )

    # The standard Markdown table tree already knows each column heading.
    # Add labels before HTML serialization so mobile layout needs no JS or
    # fragile parsing of rendered HTML. Raw HTML (including the index) is kept.
    from markdown.extensions import Extension
    from markdown.treeprocessors import Treeprocessor

    class ReferenceTables(Treeprocessor):
        def run(self, root):
            for table in root.iter("table"):
                headers = table.findall("./thead/tr/th")
                rows = table.findall("./tbody/tr")
                if not headers or not rows or table.get("class"):
                    continue
                if any(len(row) != len(headers) for row in rows):
                    continue
                if any(cell.get("colspan") or cell.get("rowspan")
                       for cell in table.iter()):
                    continue
                labels = ["".join(cell.itertext()) for cell in headers]
                table.set("class", "reference-table")
                table.set("role", "table")
                for group in list(table):
                    group.set("role", "rowgroup")
                    for row in group:
                        row.set("role", "row")
                        for cell in row:
                            cell.set("role", "columnheader" if cell.tag == "th" else "cell")
                for header in headers:
                    header.set("scope", "col")
                for row in rows:
                    for cell, label in zip(row, labels):
                        cell.set("data-label", label)

    class ReferenceTableExtension(Extension):
        def extendMarkdown(self, md):
            md.treeprocessors.register(ReferenceTables(md), "reference_tables", 1)

    body = markdown.markdown(
        text,
        extensions=[
            "fenced_code",
            "tables",
            "toc",
            "sane_lists",
            ReferenceTableExtension(),
        ],
        output_format="html5",
    )

    body = rewrite_markdown_links(body)
    return body


def render_page(
    template: str,
    *,
    lang: str,
    title: str,
    css_path: str,
    index_path: str,
    logo_path: str,
    catalog_css_path: str,
    catalog_js_path: str,
    language_path: str,
    body: str,
) -> str:
    return (
        template
        .replace("@{lang}", lang)
        .replace("@{title}", html.escape(title))
        .replace("@{css_path}", css_path)
        .replace("@{index_path}", index_path)
        .replace("@{logo_path}", logo_path)
        .replace("@{catalog_css_path}", catalog_css_path)
        .replace("@{catalog_js_path}", catalog_js_path)
        .replace("@{language_path}", language_path)
        .replace("@{other_lang}", "en" if lang == "ja" else "ja")
        .replace("@{language_label}", "English" if lang == "ja" else "日本語")
        .replace("@{skip_label}", "本文へ移動" if lang == "ja" else "Skip to content")
        .replace("@{body}", body)
    )


def convert_one(
    md_path: Path,
    doc_dir: Path,
    lang: str,
    template: str,
    keywords: dict[str, str],
) -> Path:
    raw = md_path.read_text(encoding="utf-8")
    raw = replace_placeholders(raw, keywords, lang)

    title = title_from_markdown(raw)
    body = render_markdown(raw)
    # Preserve previously published heading URLs when a reference is rewritten.
    legacy_file = TOOL_DIR / "document_reference_legacy.json"
    legacy = json.loads(legacy_file.read_text(encoding="utf-8"))
    dirname_key = str(md_path.relative_to(ROOT))
    aliases = legacy.get(dirname_key, {})
    for old_id, target_id in aliases.items():
        marker = 'id="' + html.escape(old_id, quote=True) + '"'
        if marker in body:
            continue
        target = re.search(r'<h[1-6] id="' + re.escape(target_id) + r'"[^>]*>', body)
        if target is None:
            raise ValueError(f"Missing legacy anchor target: {dirname_key}#{target_id}")
        anchor = '<span class="legacy-reference-anchor" ' + marker + ' aria-hidden="true"></span>\n'
        body = body[:target.start()] + anchor + body[target.start():]

    html_path = md_path.with_suffix(".html")

    css_path = rel_link(html_path, doc_dir / "lib" / "main.css")
    index_path = rel_link(html_path, doc_dir / "index.html")
    logo_path = rel_link(html_path, doc_dir / "lib" / "logo-crown.png")

    page = render_page(
        template,
        lang=lang,
        title=title,
        css_path=css_path,
        index_path=index_path,
        logo_path=logo_path,
        catalog_css_path=rel_link(html_path, doc_dir / "lib/catalog.css"),
        catalog_js_path=rel_link(html_path, doc_dir / "lib/catalog.js"),
        language_path=rel_link(html_path, ROOT / ("document_en" if lang == "ja" else "document_ja") / "index.html"),
        body=body,
    )

    html_path.write_text(page, encoding="utf-8")
    return html_path


def convert_doc_dir(dirname: str, lang: str, template: str) -> int:
    doc_dir = ROOT / dirname
    if not doc_dir.exists():
        print(f"skip: {dirname} does not exist")
        return 0

    keywords = load_keywords(doc_dir)

    count = 0
    for md_path in sorted(doc_dir.rglob("*.md")):
        rel_parts = md_path.relative_to(doc_dir).parts
        if "lib" in rel_parts:
            continue

        if md_path.read_text(encoding="utf-8").startswith("<!-- NIM_ACL_COMPATIBILITY_SHIM -->\n"):
            redirect = md_path.with_suffix(".html")
            if not redirect.is_file() or 'http-equiv="refresh"' not in redirect.read_text(encoding="utf-8"):
                raise ValueError(f"Missing compatibility redirect: {redirect.relative_to(ROOT)}")
            continue

        html_path = convert_one(md_path, doc_dir, lang, template, keywords)
        print(f"write: {html_path.relative_to(ROOT)}")
        count += 1

    print(f"{dirname}: {count} files")
    return count


def main() -> None:
    from generate_document_catalog import main as generate_catalog
    generate_catalog()
    from generate_coverage_docs import main as generate_coverage
    generate_coverage()
    template_path = TOOL_DIR / "template.html"
    if not template_path.exists():
        raise FileNotFoundError(f"template not found: {template_path}")

    template = template_path.read_text(encoding="utf-8")

    total = 0
    total += convert_doc_dir("document_ja", "ja", template)
    total += convert_doc_dir("document_en", "en", template)

    print(f"total: {total} files")


if __name__ == "__main__":
    main()

# NIM_ACL_DOCUMENT_POSTPROCESS_HOOK_V1
if __name__ == "__main__":
    import subprocess as _nim_acl_subprocess
    import sys as _nim_acl_sys
    from pathlib import Path as _NimAclPath

    _nim_acl_postprocessor = (
        _NimAclPath(__file__).resolve().with_name(
            "postprocess_document_html.py"
        )
    )

    _nim_acl_subprocess.run(
        [
            _nim_acl_sys.executable,
            str(_nim_acl_postprocessor),
        ],
        cwd=_nim_acl_postprocessor.parent.parent,
        check=True,
    )

# NIM_ACL_EXTERNAL_LINK_POSTPROCESS_HOOK_V1
if __name__ == "__main__":
    import subprocess as _nim_acl_link_subprocess
    import sys as _nim_acl_link_sys
    from pathlib import Path as _NimAclLinkPath

    _nim_acl_link_processor = (
        _NimAclLinkPath(__file__).resolve().with_name(
            "postprocess_document_links.py"
        )
    )

    _nim_acl_link_subprocess.run(
        [
            _nim_acl_link_sys.executable,
            str(_nim_acl_link_processor),
        ],
        cwd=_nim_acl_link_processor.parent.parent,
        check=True,
    )

