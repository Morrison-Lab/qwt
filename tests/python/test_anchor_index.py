# check-one-function-per-file: allow-multiple
"""Tests for the alias rule and the page titles of anchor-index.py.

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
ABSENT = '<span id="def-new" data-alias-of="def-gone"></span>'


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

    def test_alias_cites_its_own_page_when_the_target_is_listed_elsewhere(self):
        # Two pages hold def-new, and the index lists the first. The alias is on
        # the second, so it takes the number that def-new has there.
        index = index_of({"a.html": definition(1), "b.html": definition(3, ALIAS)})
        self.assertEqual(index["xrefs"]["def-new"]["page"], "a.html")
        entry = {"page": "b.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-old"], entry)
        self.assertEqual(index["ids"]["def-old"], "b.html")

    def test_alias_beats_an_empty_span_with_the_old_id_on_an_earlier_page(self):
        stub = '<span id="def-old"></span>'
        index = index_of({"a.html": stub, "b.html": definition(3, ALIAS)})
        entry = {"page": "b.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-old"], entry)

    def test_alias_of_any_name_takes_the_entry_of_its_target(self):
        marker = '<span id="old-name" data-alias-of="def-new"></span>'
        entry = {"page": "b.html", "number": "3", "title": "New name"}
        for earlier in ("", definition(1)):
            with self.subTest(earlier=earlier):
                pages = {"a.html": earlier, "b.html": definition(3, marker)}
                index = index_of(pages)
                self.assertEqual(index["xrefs"]["old-name"], entry)

    def test_alias_of_an_absent_div_does_not_hide_a_real_div(self):
        index = index_of({"a.html": definition(3), "b.html": ABSENT})
        entry = {"page": "a.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-new"], entry)


def moved(*names):
    """What an old page keeps of the ids that moved off it."""
    spans = " ".join(f'<span id="{name}"></span>' for name in names)
    inner = f"<div><p>{spans}</p></div>"
    return f'<div class="moved-anchors" hidden="">{inner}</div>'


class MovedAnchorsTest(unittest.TestCase):
    def test_the_page_with_the_content_holds_a_moved_id(self):
        # a.html comes first, and keeps the id only to send old links on.
        old_page = moved("def-new", "other")
        index = index_of({"a.html": old_page, "b.html": definition(3)})
        entry = {"page": "b.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-new"], entry)
        self.assertEqual(index["ids"]["def-new"], "b.html")

    def test_the_old_page_answers_when_no_page_holds_the_content(self):
        # The content moved to another site.
        # The old page's script links there.
        index = index_of({"a.html": moved("def-gone"), "b.html": definition(3)})
        self.assertEqual(index["xrefs"]["def-gone"], {"page": "a.html"})
        self.assertEqual(index["ids"]["def-gone"], "a.html")

    def test_ids_after_the_moved_anchors_count_as_content(self):
        index = index_of({"a.html": moved("def-gone") + definition(3)})
        entry = {"page": "a.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-new"], entry)


    def test_an_unclosed_element_does_not_hide_the_page(self):
        opened = '<section class="moved-anchors"><span id="def-gone"></span>'
        index = index_of({"a.html": opened + definition(3)})
        entry = {"page": "a.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-new"], entry)
        self.assertEqual(index["ids"]["def-gone"], "a.html")

    def test_content_wins_over_a_moved_id_on_the_same_page(self):
        index = index_of({"a.html": moved("def-new") + definition(3)})
        entry = {"page": "a.html", "number": "3", "title": "New name"}
        self.assertEqual(index["xrefs"]["def-new"], entry)


class TitleTest(unittest.TestCase):
    def test_a_title_inside_an_svg_is_not_the_page_title(self):
        svg = "<svg><title>a node</title></svg>"
        index = index_of({"a.html": svg})
        self.assertEqual(index["pages"], {"a.html": "a.html"})


if __name__ == "__main__":
    unittest.main()
