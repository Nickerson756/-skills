# 技能版权声明模板

在每个技能的 SKILL.md 文件中，可以在 frontmatter 后面添加以下版权声明：

```markdown
---
name: skill-name
description: "技能描述"
---

> **版权声明 / Copyright Notice**
>
> Copyright (c) 2025 AgentPM | https://www.axuremart.com/
>
> 本技能仅供个人学习使用，商业使用需获得授权。详见 [LICENSE](../LICENSE)
>
> This skill is for personal learning only. Commercial use requires authorization. See [LICENSE](../LICENSE)

# 技能标题

...
```

## 使用建议

**推荐做法：**
1. ✅ 使用统一的 `.claude/skills/LICENSE` 文件（已创建）
2. ⚠️ 可选：在关键技能的 SKILL.md 顶部添加简短声明
3. ❌ 不推荐：在每个技能都添加完整许可证（冗余）

**原因：**
- 统一的 LICENSE 文件易于维护
- 避免重复内容
- 符合开源项目的标准做法
- 用户可以在 `.claude/skills/` 目录下直接看到许可证

## 额外建议

在项目的 README.md 中添加许可证说明：

```markdown
## 📄 许可证 / License

本项目采用自定义商业许可证：
- **个人使用**：免费用于学习、研究和个人项目
- **商业使用**：需要购买商业许可

详见 [LICENSE](./LICENSE) 文件。

技能文件（`.claude/skills/`）同样遵循此许可证，详见 [.claude/skills/LICENSE](./.claude/skills/LICENSE)。
```
