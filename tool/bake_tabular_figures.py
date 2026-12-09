"""Bake Inter's tabular figures (tnum) into the default cmap.

Usage: python tool/bake_tabular_figures.py assets/fonts/Inter-*.ttf
Edits the files in place and needs fontTools. Every code point whose glyph
has a 'tnum' substitution is remapped to the tabular glyph, so digits keep a
fixed width without a runtime font feature, which made each live price costly
to lay out. Re-run after replacing the font files; a second run changes
nothing.
"""
import sys

from fontTools.ttLib import TTFont


def tnum_map(font):
    gsub = font["GSUB"].table
    mapping = {}
    for record in gsub.FeatureList.FeatureRecord:
        if record.FeatureTag != "tnum":
            continue
        for index in record.Feature.LookupListIndex:
            lookup = gsub.LookupList.Lookup[index]
            for sub in lookup.SubTable:
                if lookup.LookupType == 7:  # extension
                    sub = sub.ExtSubTable
                if hasattr(sub, "mapping"):
                    mapping.update(sub.mapping)
    return mapping


def bake(path):
    font = TTFont(path)
    mapping = tnum_map(font)
    changed = 0
    for table in font["cmap"].tables:
        for code, glyph in list(table.cmap.items()):
            if glyph in mapping:
                table.cmap[code] = mapping[glyph]
                changed += 1
    font.save(path)
    print(f"{path}: {changed} code points now use tabular glyphs")


if __name__ == "__main__":
    for path in sys.argv[1:]:
        bake(path)
