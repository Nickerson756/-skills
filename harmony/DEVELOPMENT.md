# 开发说明

## 技术栈

- 语言 / UI：ArkTS + ArkUI（HarmonyOS 原生，无 WebView）
- 工程：DevEco Studio + hvigor 构建，`entry` 单模块
- 数据：本机 `PersistentStorage` / `LocalStore`，无账号体系、无网络同步、无埋点分析
- AI：端侧调用封装在 `Hy4Client.ets`，配置中 `apiKey` 留空；上架审核期 `AI_ENABLED = false`

## 四款应用的实际开发模块

### 明标尺（MingBiaoChi）
- `entry/src/main/ets/pages/Index.ets`：文件录入、评分解析、供应商画像、证据回链主界面
- `utils/Store.ets`：本机持久化（评审记录与历史）
- `utils/AiExporter.ets`：导出带 AI 生成标识的文本（文件名前缀 + 文件首部结构化标识块）
- `utils/HuaweiAuth.ets`：华为账号授权状态（仅记录本机，不落盘 token）
- 技术要点：`picker.save` 返回 URI，真机 API 26 下不能用 `truncateSync(path)`，改用 `OpenMode.TRUNC` 写模式清空

### 寻标镜（XunBiaoJing）
- `Index.ets`：标讯发现、匹配理由与资格条件、关注跟进、订阅方案
- 共用 `Store` / `Hy4Client` / `HuaweiAuth` / `AiExporter` 四个基础模块
- 数据全部本机保存，无服务端依赖

### 研真录（YanZhenLu）
- `Index.ets`：年份选卷、180 分钟模考计时、逐题助教、写作练习、单词记事本
- `Store.ets`：学习进度与错题本本机持久化
- `AiExporter.ets`：练习内容导出，同样带 AI 生成标识

### 电纪元（DianJiYuan）
- `Index.ets`：学习进度、测验分数、徽章、笔记、观察记录、周报
- 全部使用 `PersistentStorage.persistProp` 本机保存；源码首部明确声明：无账号、无网络同步、无分析、无上传功能
- 与前三款不同，本项目未接入 AI 客户端模块

## 隐私与安全设计

- 所有用户数据仅存本机，不上传、不联网同步。
- 华为授权仅获取 `serviceauthcode` / `idtoken` 权限用于本机认证状态判断，`authorizationCode` 与 `idToken` 不落盘。
- 公开仓库不含签名材料与真实密钥；签名口令已替换为占位符。

## 复用与编译说明

公开仓库仅含文本源码。恢复完整工程时需：
1. 自行补充 `resources/base/media` 下的图片/字体等二进制资源；
2. 在 `build-profile.json5` 填入自己的签名配置与口令；
3. 如需启用 AI，自行配置 `AiConfig.apiKey` 并将 `AI_ENABLED` 改为 `true`。
