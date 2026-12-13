# HarmonyOS 原生应用源码

4 个鸿蒙原生应用，按项目分目录存放。仅包含源码与配置，已剔除构建产物、依赖包与签名材料。

| 项目 | 文件数 | 来源目录 |
| --- | ---: | --- |
| `MingBiaoChi` | 36 | `/Users/nickerson/HarmonyProjects/MingBiaoChi` |
| `XunBiaoJing` | 36 | `/Users/nickerson/HarmonyProjects/XunBiaoJing` |
| `YanZhenLu` | 36 | `/Users/nickerson/HarmonyProjects/YanZhenLu` |
| `DianJiYuan` | 33 | `/Users/nickerson/DevEcoStudioProjects/DianJiYuan` |

## 说明

- `build-profile.json5` 中的 `keyPassword` / `storePassword` 已替换为占位符，本地签名材料未上传。
- 图片、字体、HAP/HAR 等二进制资源未上传（纯文本推送通道限制）；需要完整可编译工程请从本地源码目录打包。
- `apiKey` 字段在源码中为空串，未包含任何真实凭据。
