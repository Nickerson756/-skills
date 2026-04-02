#!/usr/bin/env python3
"""
应用完整的表格样式（表头、内容、行高、宽度）
"""
import sys
import io
import os
from docx import Document
from docx.shared import RGBColor, Pt, Cm
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

# 设置编码以支持 Windows
if sys.stdout.encoding != 'utf-8':
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

# 导入样式配置
config_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'config')
sys.path.insert(0, config_dir)
from style_config import TABLE_STYLE

def cell_has_bold(cell):
    """检查单元格是否包含粗体文本"""
    for paragraph in cell.paragraphs:
        for run in paragraph.runs:
            if run.bold:
                return True
    return False

def apply_cell_style(cell, config, bg_color=None):
    """为单元格应用字体样式和背景色"""
    tcPr = cell._element.get_or_add_tcPr()

    # 垂直居中
    vAlign = tcPr.find(qn('w:vAlign'))
    if vAlign is None:
        vAlign = OxmlElement('w:vAlign')
        tcPr.append(vAlign)
    vAlign.set(qn('w:val'), 'center')

    # 先移除现有的 w:shd
    for existing_shd in list(tcPr.findall(qn('w:shd'))):
        tcPr.remove(existing_shd)

    if bg_color:
        shading_elm = OxmlElement('w:shd')
        shading_elm.set(qn('w:val'), 'clear')
        shading_elm.set(qn('w:color'), 'auto')
        shading_elm.set(qn('w:fill'), bg_color)
        tcPr.append(shading_elm)
    else:
        shading_elm = OxmlElement('w:shd')
        shading_elm.set(qn('w:val'), 'clear')
        shading_elm.set(qn('w:color'), 'auto')
        shading_elm.set(qn('w:fill'), 'FFFFFF')
        tcPr.append(shading_elm)

    for paragraph in cell.paragraphs:
        for run in paragraph.runs:
            run.font.name = config['font_name']
            run.font.size = Pt(config['font_size'])
            if bg_color:
                run.font.bold = config['bold']
            r = run._element
            rPr = r.get_or_add_rPr()
            rFonts = rPr.find(qn('w:rFonts'))
            if rFonts is None:
                rFonts = OxmlElement('w:rFonts')
                rPr.insert(0, rFonts)
            rFonts.set(qn('w:eastAsia'), config['font_name'])

        if config['alignment'] == 'center':
            paragraph.alignment = 1
        elif config['alignment'] == 'right':
            paragraph.alignment = 2
        else:
            paragraph.alignment = 0

def remove_horizontal_rules(doc):
    """删除由 Markdown --- 生成的水平分隔线"""
    removed = 0
    to_remove = []
    v_ns = 'urn:schemas-microsoft-com:vml'
    o_ns = 'urn:schemas-microsoft-com:office:office'
    for para in doc.paragraphs:
        for rect in para._element.iter(f'{{{v_ns}}}rect'):
            if rect.get(f'{{{o_ns}}}hr') == 't':
                to_remove.append(para._element)
                break

    for el in to_remove:
        parent = el.getparent()
        if parent is not None:
            parent.remove(el)
            removed += 1
    return removed

def apply_table_styles(doc_path):
    """应用完整表格样式到所有表格"""
    doc = Document(doc_path)

    hr_count = remove_horizontal_rules(doc)
    if hr_count:
        print(f'✅ 已删除 {hr_count} 条水平分隔线')

    header_config = TABLE_STYLE['header']
    content_config = TABLE_STYLE['content']
    row_height_config = TABLE_STYLE['row_height']
    bg_color = header_config['background_color'].lstrip('#')

    for table in doc.tables:
        for row in table.rows:
            trPr = row._tr.find(qn('w:trPr'))
            if trPr is not None:
                for tblHeader in list(trPr.findall(qn('w:tblHeader'))):
                    trPr.remove(tblHeader)

    table_count = 0
    for table in doc.tables:
        if len(table.rows) == 0:
            continue

        for row_idx, row in enumerate(table.rows):
            is_header_row = (row_idx == 0)
            visible_cells = list(dict.fromkeys(row.cells))
            all_bold_row = len(visible_cells) > 0 and all(
                cell_has_bold(c) for c in visible_cells if c.text.strip()
            )
            row.height = row_height_config['header'] if (is_header_row or all_bold_row) else row_height_config['content']

            for cell in visible_cells:
                needs_header = is_header_row or all_bold_row or (cell.text.strip() and cell_has_bold(cell))
                if needs_header:
                    apply_cell_style(cell, header_config, bg_color)
                else:
                    apply_cell_style(cell, content_config)
        table_count += 1

    doc.save(doc_path)
    print(f'✅ 完整表格样式已应用（共 {table_count} 个表格）')

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('用法: python apply-table-header-style.py <文档路径>')
        sys.exit(1)
    apply_table_styles(sys.argv[1])
