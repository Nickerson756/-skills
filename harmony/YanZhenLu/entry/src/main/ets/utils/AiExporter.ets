// AI 生成合成内容导出工具
// 隐式标识：文件名含「AI生成」前缀 + 文件首部结构化标识块（含算法备案号）
// 显式标识：AI 正文本身已带【AI生成】声明，随导出内容一并携带

import { fileIo, picker } from '@kit.CoreFileKit';

export class AiExporter {

  // 导出为带隐式标识的文本文件；返回是否成功保存
  async exportText(title: string, body: string, appName: string): Promise<boolean> {
    const stamp: string = AiExporter.timestamp();
    // 隐式标识之一：文件名前缀「AI生成」
    const fileName: string = 'AI生成_' + appName + '_' + title + '_' + stamp + '.txt';

    const options = new picker.DocumentSaveOptions();
    options.newFileNames = [fileName];
    const docPicker = new picker.DocumentViewPicker();
    const uris: string[] = await docPicker.save(options);
    if (uris.length === 0) {
      return false;
    }

    // 隐式标识之二：文件首部结构化标识块（文件级元信息）
    const header: string = [
      '本文件包含人工智能生成合成内容',
      '[生成合成内容标识 · 隐式标识]',
      '内容类型: 人工智能生成合成内容',
      '服务模型: 腾讯混元大模型',
      '算法名称: 腾讯混元大模型算法',
      '算法备案号: 网信算备440305295988701230071号',
      '生成时间: ' + new Date().toISOString(),
      '标识说明: 本文件内容由人工智能生成，请以原始信息及人工复核为准',
      '----------------------------------------',
      ''
    ].join('\n');
    const content: string = header + body;

    //  picker.save 返回的是 URI，truncateSync(path) 在真机（API 26）会把 URI 当路径导致抛错。
    //  OpenMode.TRUNC 在写模式下打开时自动清空文件到 0，无需单独 truncate。
    const file = fileIo.openSync(uris[0], fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC);
    try {
      fileIo.writeSync(file.fd, content);
    } finally {
      fileIo.closeSync(file);
    }
    return true;
  }

  private static timestamp(): string {
    const d: Date = new Date();
    const p = (n: number): string => n < 10 ? '0' + n : '' + n;
    return '' + d.getFullYear() + p(d.getMonth() + 1) + p(d.getDate()) + '_' + p(d.getHours()) + p(d.getMinutes()) + p(d.getSeconds());
  }
}
