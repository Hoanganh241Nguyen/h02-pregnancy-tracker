#!/usr/bin/env python3
"""Build one icon font per colour theme from the same glyph geometry as
generate.py, with a different pen: stroke weight, caps and joins.

Needs fonttools, svgpathtools and skia-pathops (no Inkscape). Codepoints are
identical to MamaJourneyIcons, so the app only swaps the font family.
Usage: python theme_fonts.py [theme_id ...]
"""
import re
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import SVGPath

HERE = Path(__file__).resolve().parent
APP = HERE.parent.parent

# stroke scale vs the base 1.85 pen, cap, join, family suffix
STYLES = {
    'forest': (1.14, 'round', 'round'),      # soft, organic
    'terracotta': (1.30, 'round', 'round'),  # chunky, sculptural
    'tide': (0.84, 'round', 'round'),        # light and airy
    'washi': (0.72, 'butt', 'miter'),        # fine stationery pen
}
CAPS = {'round': pathops.LineCap.ROUND_CAP, 'butt': pathops.LineCap.BUTT_CAP}
JOINS = {'round': pathops.LineJoin.ROUND_JOIN, 'miter': pathops.LineJoin.MITER_JOIN}


def load_icons(scale, cap, join):
    src = (HERE / 'generate.py').read_text()
    src = src[:src.index('# Exact glyph map')]
    src = src.replace('stroke-width="{w}"', 'stroke-width="{w*%s}"' % scale)
    src = src.replace('stroke-width="{stroke}"', 'stroke-width="{stroke*%s}"' % scale)
    src = src.replace('stroke-linecap="round"', f'stroke-linecap="{cap}"')
    src = src.replace('stroke-linejoin="round"', f'stroke-linejoin="{join}"')
    tmp = tempfile.mkdtemp()
    ns = {'__file__': str(HERE / 'generate.py')}
    argv = sys.argv
    sys.argv = ['generate.py', tmp]
    try:
        exec(compile(src, 'generate.py', 'exec'), ns)
    finally:
        sys.argv = argv
    return ns['icons']


def outline(inner):
    root = ET.fromstring(f'<g xmlns="http://www.w3.org/2000/svg">{inner}</g>')
    parts = []
    for el in root:
        tag = el.tag.split('}')[-1]
        attrs = dict(el.attrib)
        fill = attrs.get('fill', 'currentColor')
        attrs['fill'] = 'black'
        body = ' '.join(f'{k}="{v}"' for k, v in attrs.items())
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><{tag} {body}/></svg>'
        p = pathops.Path()
        SVGPath.fromstring(svg.encode()).draw(p.getPen())
        if fill == 'none':
            width = float(attrs.get('stroke-width', 1.85))
            p.stroke(width, CAPS[attrs.get('stroke-linecap', 'round')],
                     JOINS[attrs.get('stroke-linejoin', 'round')], 4)
        p.convertConicsToQuads()
        parts.append(p)
    return parts


def build(theme):
    scale, cap, join = STYLES[theme]
    icons = load_icons(scale, cap, join)
    order = ['.notdef']
    glyphs = {'.notdef': TTGlyphPen(None).glyph()}
    cmap = {}
    for i, (name, inner) in enumerate(icons.items()):
        merged = pathops.Path()
        pathops.union(outline(inner), merged.getPen())
        pen = TTGlyphPen(None)
        merged.draw(TransformPen(Cu2QuPen(pen, max_err=.75, reverse_direction=True),
                                 (1024 / 24, 0, 0, -1024 / 24, 0, 1024)))
        g = pen.glyph()
        assert g.numberOfContours > 0, name
        glyphs[name] = g
        order.append(name)
        cmap[0xe600 + i] = name
    family = f'MamaJourneyIcons_{theme}'
    fb = FontBuilder(1024, isTTF=True)
    fb.setupGlyphOrder(order)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics({n: (1024, getattr(glyphs[n], 'xMin', 0) if n != '.notdef' else 0) for n in order})
    fb.setupHorizontalHeader(ascent=1024, descent=0, lineGap=0)
    fb.setupNameTable({'familyName': family, 'styleName': 'Regular',
                       'uniqueFontIdentifier': f'{family} 1.0', 'fullName': family,
                       'psName': f'{family}-Regular', 'version': 'Version 1.0',
                       'copyright': 'Original icon geometry for Mamá Journey'})
    fb.setupOS2(sTypoAscender=1024, sTypoDescender=0, sTypoLineGap=0,
                usWinAscent=1024, usWinDescent=0, fsSelection=0x40)
    fb.setupPost()
    fb.setupMaxp()
    out = APP / f'assets/fonts/{family}.ttf'
    fb.save(str(out))
    print(theme, len(icons), out.stat().st_size)




def write_dart():
    """Rewrite lib/mama_icons.dart so every icon follows the active theme.

    Each theme's IconData stays a compile-time constant (keeps the icon tree
    shaker working); only the lookup that picks one of them is dynamic.
    """
    src = (APP / 'lib/mama_icons.dart').read_text()
    items = re.findall(r'static (?:const IconData|IconData get) (\w+)\s*(?:=|=>)\s*\n?\s*'
                       r'(?:IconData\((0x[0-9a-f]+), fontFamily: fontFamily([^)]*)\)|_t\((0x[0-9a-f]+)(, true)?\))', src)
    if not items:
        raise SystemExit('no icons found in mama_icons.dart')
    icons = []
    for name, cp1, extra, cp2, rtl2 in items:
        icons.append((name, cp1 or cp2, 'matchTextDirection' in extra or bool(rtl2)))
    fams = ['MamaJourneyIcons'] + [f'MamaJourneyIcons_{t}' for t in STYLES]
    ids = ['lavender'] + list(STYLES)
    out = ["// Generated by design/line_icons/theme_fonts.py (codepoints from generate.py).",
           "// Do not modify codepoints.",
           "import 'package:flutter/widgets.dart';",
           "",
           "/// Theme id -> icon set; set by the palette so icons match its pen style.",
           "abstract final class MamaIconStyle {",
           "  static String current = 'lavender';",
           "}",
           "",
           "abstract final class MamaIcons {",
           "  static const String fontFamily = 'MamaJourneyIcons';",
           "  static IconData _t(int cp) =>",
           "      (_sets[MamaIconStyle.current] ?? _sets['lavender']!)[cp]!;",
           ""]
    for name, cp, rtl in icons:
        out.append(f"  static IconData get {name} => _t({cp});")
    out += ["", "  static Map<String, IconData> get all => {"]
    out += [f"        '{n}': {n}," for n, _, _ in icons]
    out += ["      };", "", "  static const Map<String, Map<int, IconData>> _sets = {"]
    for tid, fam in zip(ids, fams):
        out.append(f"    '{tid}': {{")
        for n, cp, rtl in icons:
            r = ', matchTextDirection: true' if rtl else ''
            out.append(f"      {cp}: IconData({cp}, fontFamily: '{fam}'{r}),")
        out.append("    },")
    out += ["  };", "}", ""]
    (APP / 'lib/mama_icons.dart').write_text('\n'.join(out))
    print('mama_icons.dart', len(icons))


if __name__ == "__main__":
    for t in sys.argv[1:] or STYLES:
        build(t)
    write_dart()
