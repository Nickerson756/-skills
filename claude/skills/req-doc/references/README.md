# req-doc 技能文档结构

本技能用于生成和细化需求说明书文档。

---

## 📁 文件结构

```
.claude/skills/req-doc/
├── SKILL.md                                    # 主文件（核心说明）
├── references/
│   ├── quick-reference.md                      # 快速参考（⭐ 推荐先看）
│   ├── functional-design-guide.md              # 功能设计规范（⭐ 重点）
│   ├── field-naming-guide.md                   # 字段命名规范
│   ├── diagram-guide.md                        # 图表生成规范
│   ├── document-structure.md                   # 文档结构规范
│   ├── agent-prompts.md                        # Agent 提示词模板
│   ├── template.md                             # 标准模板
│   └── examples/
│       └── standard-requirement-doc.md         # 完整示例（安全监督风险智能分析项目）
└── docs/
    └── 配置Word编号规则.md                     # Word 导出配置
```

---

## 🚀 快速开始

### 1. 新手入门

**推荐阅读顺序：**

1. **快速参考**：`references/quick-reference.md`
   - 功能模块标准结构
   - 功能设计四要素速查
   - 常见错误对照
   - 检查清单

2. **功能设计规范**：`references/functional-design-guide.md`
   - 功能设计的四个核心部分
   - 完整示例
   - 常见错误对照

3. **字段命名规范**：`references/field-naming-guide.md`
   - 为什么使用中文字段名
   - 字段命名规则
   - 常见字段对照表

4. **完整示例**：`references/examples/standard-requirement-doc.md`
   - 查看完整的标准需求说明书
   - 学习实际案例

### 2. 生成需求说明书

使用 `/req-doc` 技能：

```
/req-doc 根据以下需求生成需求说明书：
[粘贴需求描述或设计方案]
```

### 3. 细化已有文档

```
/req-doc 细化"3.3.5 库站管理"模块，补充详细的功能设计
```

---

## 📖 核心规范

### 功能设计四要素

每个功能模块的"（三）功能设计"必须包含：

1. **系统交互时序**：时序图（PlantUML）
2. **核心功能**：列表或分段描述（不用序号标题）
3. **数据字段**：表格（5列，中文字段名）
4. **业务规则**：列表（业务约束）

### 数据字段表格格式

```markdown
| 字段名称 | 字段类型 | 长度限制 | 是否必填 | 说明 |
|---------|---------|---------|---------|------|
| 用户账号 | String | 50 | 是 | 用户登录账号 |
```

**⚠️ 必须使用中文字段名**，不使用英文数据库字段名（如 username、password）

### 常见错误

| ❌ 错误 | ✅ 正确 |
|--------|--------|
| `###### 1. 统计卡片设计` | `**1. 工作台视图**` |
| `username`、`areaName` | `用户账号`、`区域名称` |
| 表格包含"默认值"、"验证规则" | 只包含5列 |

---

## 🔧 工具和命令

### Word 导出

```bash
bash .claude/skills/common/doc-export/scripts/export-word.sh <需求说明书.md>
```

### 检查英文字段名

```bash
grep -n "^| [a-z][a-zA-Z]* |" 需求说明书.md
```

### 批量替换字段名

```bash
python3 scripts/fix-field-names.py
```

---

## 📚 详细文档

- **SKILL.md**：完整的技能说明和使用流程
- **functional-design-guide.md**：功能设计规范（重点）
- **field-naming-guide.md**：字段命名规范
- **quick-reference.md**：快速参考和检查清单
- **template.md**：标准模板
- **examples/standard-requirement-doc.md**：完整示例

---

## ❓ 常见问题

### Q1: 为什么要使用中文字段名？

需求说明书是业务文档，面向产品经理、业务人员、开发人员。中文字段名直观易懂，降低沟通成本。英文字段名（如 username）属于数据库设计，应该出现在技术文档中。

### Q2: 为什么不用序号标题（如 `###### 1.`）？

序号标题会在 Word 中显示为 Heading 6 样式，破坏文档层级。使用加粗文字（`**1. 工作台视图**`）更符合需求说明书的排版风格。

### Q3: 数据字段表格为什么只有5列？

需求说明书只描述业务需求，不包含技术实现细节。"默认值"、"验证规则"等属于技术实现，应该出现在数据库设计文档中。

### Q4: 如何生成图表？

使用 diagram-generator 技能：
- 活动图：D2 + ELK 引擎
- 时序图：PlantUML
- 架构图：D2 或 draw.io

---

## 🎯 最佳实践

1. **先看快速参考**：`quick-reference.md` 提供了最常用的规范和检查清单
2. **参考完整示例**：`examples/standard-requirement-doc.md` 是标准的需求说明书
3. **使用检查清单**：生成文档后，使用检查清单逐项检查
4. **及时导出 Word**：生成 Markdown 后立即导出 Word，检查格式是否正确

---

## 📝 更新日志

### 2026-03-30

- ✅ 拆分文件结构，将 SKILL.md 从 1215 行简化
- ✅ 创建功能设计规范文档（functional-design-guide.md）
- ✅ 创建字段命名规范文档（field-naming-guide.md）
- ✅ 创建快速参考文档（quick-reference.md）
- ✅ 添加完整示例（standard-requirement-doc.md）
- ✅ 明确规范：不使用序号标题，数据字段使用中文
