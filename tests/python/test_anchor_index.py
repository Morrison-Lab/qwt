# check-one-function-per-file: allow-multiple
"""Tests for the alias rule of anchor-index.py.

Run them from the repository root:

    python3 -m unittest discover -s tests/python

qwx's cross-page-refs.lua marks an old id as
`<span id="def-old" data-alias-of="def-new"></span>` inside the div that now
answers to it. The index should let a reference to the old id reach that div.
"""
import importlib.util
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[2] / "anchor-index.py"
ALIAS = '<span id="def-old" data-alias-of="def-new"></span>'


def load_script():
    """Import anchor-index.py, whose name holds a hyphen."""
    spec = importlib.util.spec_from_file_location("anchor_index", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def definition(number, marker=""):
    """A rendered Quarto definition with the id `def-new`."""
    return (
        f'<div id="def-new" class="theorem">{marker}<p>'
        f'<span class="theorem-title"><strong>Definition {number} (New name)</strong></span>'
        " text</p></div>"
    )


def index_of(pages):
    """The index of a site that holds these pages, given as name: body."""
    with tempfile.TemporaryDirectory() as folder:
        for name, body in pages.items():
            text = f"<html><head><title>{name}</title></head><body><main>{body}</main></body></html>"
            Path(folder, name).write_text(text, encoding="utf-8")
        return load_script().build(Path(folder))


class AliasTest(unittest.TestCase):
    def test_alias_takes_the_entry_of_a_target_on_its_page(self):
        index = index_of({"a.html": "", "b.html": definition(3, ALIAS)})
        entry = {"page": "b.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-new"], entry)
        self.assertEqual(index["xrefs"]["def-old"], entry)

    def test_alias_keeps_its_own_page_when_the_target_is_listed_elsewhere(self):
        # Two pages hold def-new, and the index lists the first. The number there
        # may differ, so the alias on the second page gets no number or title.
        index = index_of({"a.html": definition(1), "b.html": definition(3, ALIAS)})
        self.assertEqual(index["xrefs"]["def-new"]["page"], "a.html")
        self.assertEqual(index["xrefs"]["def-old"], {"page": "b.html"})
        self.assertEqual(index["ids"]["def-old"], "b.html")


if __name__ == "__main__":
    unittest.main()
