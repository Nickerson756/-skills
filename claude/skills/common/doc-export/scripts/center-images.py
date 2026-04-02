#!/usr/bin/env python3
"""
设置 Word 文档中的图片居中对齐
"""
import sys
import io
from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH

# 设置编码以支持 Windows
if sys.stdout.encoding != 'utf-8':
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

def center_images(doc_path):
    """将文档中的所有图片设置为居中对齐"""
    doc = Document(doc_path)
    image_count = 0

    for paragraph in doc.paragraphs:
        # 检查段落是否包含图片 (pic:pic 或 w:drawing)
        if paragraph._element.xpath('.//pic:pic') or paragraph._element.xpath('.//w:drawing'):
            # 清除段落中的所有文本内容（保留图片）
            for run in paragraph.runs:
                if not (run._element.xpath('.//pic:pic') or run._element.xpath('.//w:drawing')):
                    run.text = ''

            # 设置段落居中对齐
            paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER

            # 清除首行缩进
            paragraph.paragraph_format.first_line_indent = None
            image_count += 1

    # 保存文档
    doc.save(doc_path)
    print(f'✅ 图片已居中对齐（共 {image_count} 张图片）')

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('用法: python center-images.py <Word文件>')
        sys.exit(1)
    center_images(sys.argv[1])
