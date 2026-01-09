# Claude Code 配置切换器

一个智能的 bash 脚本，用于管理多个 Claude Code 配置文件，方便在不同配置间快速切换。

## 功能特性

- 🔄 **快速切换**: 在多个 Claude Code 配置间一键切换
- 📋 **配置列表**: 列出所有可用的配置文件
- 💾 **自动备份**: 切换前自动备份当前配置
- 🎯 **智能识别**: 自动识别当前使用的配置
- 🎨 **彩色输出**: 清晰的视觉反馈和状态提示
- 🔍 **交互模式**: 提供友好的交互式选择界面

## 安装说明

### 1. 安装脚本

将脚本放置到系统 PATH 中：

```bash
# 方法一：直接复制到 /usr/local/bin
sudo cp switch-cluade.sh /usr/local/bin/claude-switch
chmod +x /usr/local/bin/claude-switch

# 方法二：添加到本地 bin 目录
mkdir -p ~/.local/bin
cp switch-cluade.sh ~/.local/bin/claude-switch
chmod +x ~/.local/bin/claude-switch

# 确保 ~/.local/bin 在 PATH 中
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 2. 配置环境

确保 Claude Code 配置目录存在：

```bash
mkdir -p ~/.claude
```

## 使用方法

### 基本命令

```bash
# 交互式选择配置
claude-switch

# 快速切换到指定配置
claude-switch <config_name>

# 列出所有可用配置
claude-switch list
# 或
claude-switch ls

# 显示当前配置
claude-switch current
# 或
claude-switch -c

# 备份当前配置
claude-switch backup
# 或
claude-switch -b

# 显示帮助信息
claude-switch help
# 或
claude-switch -h
```

### 使用示例

#### 示例 1：交互式切换配置

```bash
$ claude-switch

📋 Claude Code 配置切换器

当前配置：glm - api.glm.cn

可用配置：

  1) glm - api.glm.cn (当前)
  2) minimaxi - api.minimax.chat
  3) default - api.anthropic.com

请选择 [1-3] (按 q 退出): 2
✓ 已切换到配置：minimaxi - api.minimax.chat
```

#### 示例 2：快速切换到指定配置

```bash
$ claude-switch minimaxi
✓ 已切换到配置：minimaxi - api.minimax.chat
```

#### 示例 3：列出所有配置

```bash
$ claude-switch list

📋 可用的 Claude Code 配置

  1) glm - api.glm.cn (当前)
  2) minimaxi - api.minimax.chat
  3) default - api.anthropic.com
```

## 配置文件结构

### 配置文件命名

所有配置文件必须位于 `~/.claude/` 目录下，命名规则为：

```
settings.json.<name>
```

例如：
- `settings.json.glm` - GLM 配置
- `settings.json.minimaxi` - MiniMax 配置
- `settings.json.default` - 默认配置

### 配置文件示例

**~/.claude/settings.json.glm**
```json
{
  "ANTHROPIC_API_KEY": "your-api-key-here",
  "ANTHROPIC_BASE_URL": "https://api.glm.cn/v1",
  "ANTHROPIC_MODEL": "glm-4"
}
```

**~/.claude/settings.json.minimaxi**
```json
{
  "ANTHROPIC_API_KEY": "your-api-key-here",
  "ANTHROPIC_BASE_URL": "https://api.minimax.chat/v1",
  "ANTHROPIC_MODEL": "abab6.5s-chat"
}
```

**~/.claude/settings.json.default**
```json
{
  "ANTHROPIC_API_KEY": "your-api-key-here",
  "ANTHROPIC_BASE_URL": "https://api.anthropic.com/v1",
  "ANTHROPIC_MODEL": "claude-3-opus"
}
```

### 当前配置文件

脚本切换后，当前激活的配置文件为：
```
~/.claude/settings.json
```

## 工作原理

1. **识别配置**: 脚本通过对比 `~/.claude/settings.json` 与 `~/.claude/settings.json.<name>` 文件内容来识别当前配置
2. **备份机制**: 每次切换前，会自动备份当前配置到 `~/.claude/settings.json.backup.<timestamp>`
3. **切换流程**: 复制目标配置文件到 `~/.claude/settings.json`

## 常见问题

### Q: 如何添加新配置？

A: 只需在 `~/.claude/` 目录下创建新的配置文件：

```bash
cp ~/.claude/settings.json ~/.claude/settings.json.myconfig
# 编辑新配置文件
nano ~/.claude/settings.json.myconfig
```

### Q: 如何删除不需要的配置？

A: 直接删除对应的配置文件：

```bash
rm ~/.claude/settings.json.unused_config
```

### Q: 备份文件会一直保留吗？

A: 脚本会自动创建时间戳备份文件。建议定期清理：

```bash
rm ~/.claude/settings.json.backup.*
```

### Q: 脚本如何识别当前配置？

A: 脚本通过匹配当前 `settings.json` 文件中的 `ANTHROPIC_BASE_URL` 或 `ANTHROPIC_MODEL` 与各配置文件的对应字段来识别。

## 特殊技巧：使用 Alias

为了让使用更加便捷，可以通过设置别名（alias）来简化命令。

### 设置常用别名

编辑你的 shell 配置文件（`~/.bashrc`、`~/.zshrc` 或 `~/.fishrc`）：

```bash
# 添加这些别名
alias ccc='claude-switch'              # 快速切换
alias ccc-list='claude-switch list'    # 列出配置
alias ccc-current='claude-switch current'  # 查看当前配置
alias ccc-backup='claude-switch backup'    # 备份配置

# 针对特定配置的快捷别名
alias ccc-glm='claude-switch glm'
alias ccc-minimax='claude-switch minimaxi'
alias ccc-default='claude-switch default'
```

### 超简短的别名（推荐）

如果你希望更极致的简洁：

```bash
# 在 ~/.bashrc 或 ~/.zshrc 中添加
alias cs='claude-switch'
alias csl='claude-switch list'
alias csc='claude-switch current'
alias csg='claude-switch glm'
alias csx='claude-switch minimaxi'
alias csd='claude-switch default'
```

### 临时别名设置

如果想先试用一下别名，可以直接在终端中执行：

```bash
# 当前会话有效，
alias ccc='/usr/local/bin/claude-switch' 
alias ccc-glm='/usr/local/bin/claude-switch glm'

# 使用示例
ccc              # 进入交互式选择
ccc-glm          # 直接切换到 GLM 配置
ccc list         # 查看所有配置
```

### 配置持久化

**对于 bash 用户：**

```bash
echo "alias ccc='/usr/local/bin/claude-switch'" >> ~/.bashrc
echo "alias ccc-glm='/usr/local/bin/claude-switch glm'" >> ~/.bashrc
echo "alias ccc-minimax='/usr/local/bin/claude-switch  minimax'" >> ~/.bashrc
source ~/.bashrc
```

**对于 zsh 用户：**

```bash
echo "alias ccc='claude-switch'" >> ~/.zshrc
echo "alias ccc-glm='claude-switch glm'" >> ~/.zshrc
echo "alias ccc-minimax='claude-switch minimax'" >> ~/.zshrc
source ~/.zshrc
```
   

### 别名使用效果

设置别名后，使用体验大大提升：

```bash
# 原来需要输入
claude-switch minimaxi

# 现在只需要
ccc minimaxi
# 或更简短的
csx

# 查看配置列表
ccl          # 而不是 claude-switch list

# 查看当前配置
ccc          # 直接进入交互式选择
```

## 高级用法

### 批量创建配置

可以使用以下脚本快速创建多个配置：

```bash
#!/bin/bash
# create_configs.sh

# 创建 GLM 配置
cat > ~/.claude/settings.json.glm << EOF
{
  "ANTHROPIC_API_KEY": "your-glm-api-key",
  "ANTHROPIC_BASE_URL": "https://api.glm.cn/v1",
  "ANTHROPIC_MODEL": "glm-4"
}
EOF

# 创建 MiniMax 配置
cat > ~/.claude/settings.json.minimaxi << EOF
{
  "ANTHROPIC_API_KEY": "your-minimax-api-key",
  "ANTHROPIC_BASE_URL": "https://api.minimax.chat/v1",
  "ANTHROPIC_MODEL": "abab6.5s-chat"
}
EOF

echo "配置创建完成！运行 'claude-switch list' 查看"
```

## 注意事项

1. ⚠️ **API Key 安全**: 请妥善保管您的 API Key，不要将配置文件提交到版本控制系统
2. 💾 **定期备份**: 建议定期备份整个 `~/.claude/` 目录
3. 🔍 **配置验证**: 切换配置后，建议运行 `claude-switch current` 确认切换成功
4. 🚫 **避免冲突**: 确保不同配置的 API Key 和 BASE_URL 不混用

## 技术细节

- **Shell**: bash
- **依赖**: grep, sed, cp
- **兼容性**: macOS, Linux
- **测试环境**: macOS 14.x

## 许可证

本脚本为开源项目，遵循 MIT 许可证。
 
## 更新日志

### v1.0
- 初始版本发布
- 支持多配置管理
- 实现交互式选择
- 添加自动备份功能
