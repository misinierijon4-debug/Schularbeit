"""Setzt Schrift, Seitenformat und Abstaende der von pandoc erzeugten Word-Datei."""
import sys
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH

W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
pfad = sys.argv[1]
d = Document(pfad)

for s in d.sections:
    s.page_width, s.page_height = Cm(21), Cm(29.7)
    s.left_margin = s.right_margin = s.top_margin = Cm(2.5)
    s.bottom_margin = Cm(2)

stile = {s.name.lower(): s for s in d.styles}

def schrift(name, groesse, fett=None):
    st = stile.get(name)
    if st is None:
        return
    st.font.name = 'Arial'
    st.font.size = Pt(groesse)
    st.font.color.rgb = RGBColor(0, 0, 0)
    if fett is not None:
        st.font.bold = fett
    rf = st.element.get_or_add_rPr().find(W + 'rFonts')
    if rf is not None:
        for k in list(rf.attrib):
            if 'Theme' in k:
                del rf.attrib[k]
        for a in ('ascii', 'hAnsi', 'cs', 'eastAsia'):
            rf.set(W + a, 'Arial')

def absatz(name, vor, nach, zeile=None, halten=False):
    st = stile.get(name)
    if st is None:
        return
    pf = st.paragraph_format
    pf.space_before, pf.space_after = Pt(vor), Pt(nach)
    pf.alignment = WD_ALIGN_PARAGRAPH.LEFT
    if zeile:
        pf.line_spacing = zeile
    pf.keep_with_next = halten

for name, groesse, fett in [('normal', 11, None), ('body text', 11, None),
                            ('first paragraph', 11, None), ('compact', 10, None),
                            ('title', 18, True), ('subtitle', 12, False),
                            ('heading 1', 14, True), ('heading 2', 12, True)]:
    schrift(name, groesse, fett)

absatz('body text', 0, 8, 1.3)
absatz('first paragraph', 0, 8, 1.3)
absatz('compact', 0, 4, 1.15)
absatz('title', 0, 4, halten=True)
absatz('subtitle', 0, 16, halten=True)
absatz('heading 1', 18, 6, halten=True)
absatz('heading 2', 12, 4, halten=True)
if 'hyperlink' in stile:
    stile['hyperlink'].font.color.rgb = RGBColor(0x1F, 0x3A, 0x5F)

d.core_properties.author = ''
d.core_properties.title = 'Josef Thorak: „Denkmal der Arbeit“ (Autobahndenkmal)'
d.core_properties.language = 'de-DE'
d.save(pfad)
