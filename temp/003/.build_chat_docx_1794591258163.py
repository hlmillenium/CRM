from pathlib import Path
import re, sys
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH

source = Path(sys.argv[1])
out_path = Path(sys.argv[2])
content = source.read_text(encoding='utf-8-sig')
doc = Document()
sec = doc.sections[0]
sec.top_margin = Inches(0.7)
sec.bottom_margin = Inches(0.7)
sec.left_margin = Inches(0.78)
sec.right_margin = Inches(0.78)
normal = doc.styles['Normal']
normal.font.name = 'Arial'
normal.font.size = Pt(10)
normal.font.color.rgb = RGBColor(35, 42, 48)
normal.paragraph_format.space_after = Pt(4)
normal.paragraph_format.line_spacing = 1.08
for style_name, size, color in [('Heading 1', 15, '174A5B'), ('Heading 2', 12, '244F5C'), ('Heading 3', 11, '244F5C')]:
    st = doc.styles[style_name]
    st.font.name = 'Arial'
    st.font.size = Pt(size)
    st.font.bold = True
    st.font.color.rgb = RGBColor.from_string(color)
    st.paragraph_format.space_before = Pt(9)
    st.paragraph_format.space_after = Pt(4)
title_style = doc.styles['Title']
title_style.font.name = 'Arial'
title_style.font.size = Pt(22)
title_style.font.bold = True
title_style.font.color.rgb = RGBColor(0, 0, 0)
title_style.paragraph_format.space_after = Pt(12)

def add_inline(paragraph, text):
    pat = re.compile(r'(\*\*.*?\*\*|[\x60][^\x60]*[\x60])')
    pos = 0
    for m in pat.finditer(text):
        if m.start() > pos:
            paragraph.add_run(text[pos:m.start()])
        token = m.group(0)
        if token.startswith('**'):
            run = paragraph.add_run(token[2:-2])
            run.bold = True
        else:
            run = paragraph.add_run(token[1:-1])
            run.font.name = 'Consolas'
            run.font.size = Pt(9)
            run.font.color.rgb = RGBColor(70, 75, 80)
        pos = m.end()
    if pos < len(text):
        paragraph.add_run(text[pos:])

in_code = False
for line in content.splitlines():
    s = line.rstrip()
    if s.startswith('# '):
        p = doc.add_paragraph(style='Title')
        p.add_run(s[2:])
    elif s.startswith('## '):
        doc.add_heading(s[3:], level=1)
    elif s in ('**Usuario**', '**Codex**'):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(6)
        p.paragraph_format.space_after = Pt(1)
        run = p.add_run(s.strip('*'))
        run.bold = True
        run.font.color.rgb = RGBColor(23, 74, 91)
        run.font.size = Pt(9)
    elif s in ('_commentary_', '_final_answer_', '_analysis_', '_summary_'):
        p = doc.add_paragraph()
        p.paragraph_format.space_after = Pt(1)
        run = p.add_run(s.strip('_'))
        run.italic = True
        run.font.size = Pt(8)
        run.font.color.rgb = RGBColor(110, 118, 125)
    elif s.startswith(chr(96)*3):
        in_code = not in_code
    elif not s:
        continue
    elif in_code:
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Inches(0.18)
        p.paragraph_format.space_after = Pt(0)
        run = p.add_run(s)
        run.font.name = 'Consolas'
        run.font.size = Pt(8)
        run.font.color.rgb = RGBColor(75, 80, 85)
    elif re.match(r'^\s*[-*]\s+', s):
        p = doc.add_paragraph(style='List Bullet')
        add_inline(p, re.sub(r'^\s*[-*]\s+', '', s))
    elif re.match(r'^\s*\d+[.)]\s+', s):
        p = doc.add_paragraph(style='List Number')
        add_inline(p, re.sub(r'^\s*\d+[.)]\s+', '', s))
    elif s.startswith('> '):
        p = doc.add_paragraph(style='Quote')
        add_inline(p, s[2:])
    else:
        p = doc.add_paragraph()
        add_inline(p, s)

footer = sec.footer.paragraphs[0]
footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = footer.add_run('Transcripción de sesión | 13/11/2026')
run.font.name = 'Arial'
run.font.size = Pt(8)
run.font.color.rgb = RGBColor(105, 112, 118)
doc.core_properties.title = 'Transcripción de la sesión del 13 de noviembre de 2026'
doc.core_properties.subject = 'Mensajes de usuario y respuestas de Codex'
doc.save(out_path)
print(f'CREATED {out_path} ({out_path.stat().st_size} bytes)')
