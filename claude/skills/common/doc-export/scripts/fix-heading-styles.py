#!/usr/bin/env python3
"""
修复 Word 样式模板中的标题字体大小
确保标题层级递减：Heading 3 > Heading 4 > Heading 5 > Heading 6
"""

from docx import Document
from docx.shared import Pt
import sys

def fix_heading_styles(docx_path):
    """修复标题样式的字体大小"""
    doc = Document(docx_path)

    # 定义标题字体大小（单位：磅）
    heading_sizes = {
        'Heading 1': 22,  # 一级标题
        'Heading 2': 18,  # 二级标题
        'Heading 3': 16,  # 三级标题
        'Heading 4': 14,  # 四级标题（比三级小）
        'Heading 5': 13,  # 五级标题（比四级小）
        'Heading 6': 12,  # 六级标题（比五级小）
    }

    # 修改样式
    for style_name, font_size in heading_sizes.items():
        if style_name in doc.styles:
            style = doc.styles[style_name]
            style.font.size = Pt(font_size)
            style.font.bold = True
            try:
    try:
    print(f"✅ {style_name}: {font_size}pt")
except UnicodeEncodeError:
    print(f" {style_name}: {font_size}pt")
except UnicodeEncodeError:
    print(print(f" {style_name}: {font_size}pt"))
        else:
            try:
    try:
    print(f"⚠️  {style_name} 样式不存在")
except UnicodeEncodeError:
    print(f"  {style_name} 样式不存在")
except UnicodeEncodeError:
    print(print(f"  {style_name} 样式不存在"))

    # 保存文档
    doc.save(docx_path)
    try:
    print(f"\n✅ 样式模板已更新: {docx_path}")
except UnicodeEncodeError:
    print(f"\n 样式模板已更新: {docx_path}")

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("用法: python3 fix-heading-styles.py <reference.docx>")
        sys.exit(1)

    docx_path = sys.argv[1]
    fix_heading_styles(docx_path)
