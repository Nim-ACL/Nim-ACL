"""Read library links and import cells from the generated catalog table."""
from html.parser import HTMLParser
from unicodedata import normalize

class CatalogRows(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
        self.imports = []
        self.in_row = False
        self.in_import = False
        self.import_parts = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "tr":
            self.in_row = "data-category" in attrs
        if not self.in_row:
            return
        if tag == "a" and "href" in attrs:
            self.links.append(normalize("NFC", attrs["href"]))
        if tag == "code":
            self.in_import = True
            self.import_parts = []

    def handle_data(self, data):
        if self.in_import:
            self.import_parts.append(data)

    def handle_endtag(self, tag):
        if tag == "code" and self.in_import:
            code = normalize("NFC", "".join(self.import_parts))
            if code.startswith(("import ", "include ")):
                self.imports.append(code)
            self.in_import = False
        elif tag == "tr":
            self.in_row = False

def catalog_rows(text):
    rows = CatalogRows()
    rows.feed(text)
    rows.close()
    return rows
