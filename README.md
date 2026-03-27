# 🛠️ 开发脚本集合

你现在有以下全局命令，在任何项目目录下都可以使用。

---

## 📋 命令列表

### 1. `merge master` - 合并 master 到当前分支

**功能：**
- 自动检测当前分支
- 检查是否已包含 master 最新提交
- 如果未合并，自动创建 MR（master → 当前分支）
- 自动打开浏览器显示 MR 链接

**用法：**
```bash
merge master
```

**输出示例：**
```
========================================
done
========================================
https://codehub.digitalvolvo.com/nsc/volvo-ds/dasouche/volvo-ds-f2e/volvo-direct-selling-mp/-/merge_requests/2484
```

---

### 2. `ci` - 获取 CI/CD 填表内容

**功能：**
- 自动检测当前项目（mp、mini、mweb 等）
- 自动检测当前分支
- 输出 4 个字段供 ops 表单填写

**用法：**
```bash
ci
```

**输出示例：**
```
[CVMAS-148152] 富文本
CVMAS-148152
mp
dev-feature-20260323
```

---

### 3. `cm "提交信息"` - 一键提交并推送

**功能：**
- `git add -A`（添加所有文件）
- `git commit -m "提交信息"`
- `git push`（推送到远程）

**用法：**
```bash
cm "修复bug"
```

---

### 4. `reset local` - 撤销本地最后一次提交

**功能：**
- 撤销最后一次 commit
- 保留修改在暂存区（`git reset --soft HEAD~1`）

**用法：**
```bash
reset local
```

---

### 5. `clean-cache` - 清理系统缓存

**功能：**
- 清理 npm、yarn、Homebrew 缓存
- 清理超过 90 天未使用的系统缓存和日志
- 清理 Xcode 派生数据
- 清理 Docker 未使用资源
- 清空废纸篓

**用法：**
```bash
clean-cache
```

**自动执行：** 每周日凌晨 3 点

---

## 🚀 完整发版流程

### 第一步：合并 master
```bash
merge master
```
- 自动创建 MR 并打开浏览器
- 在网站上点 Merge 按钮合并

### 第二步：获取 CI/CD 信息
```bash
ci
```
- 输出 4 个字段
- 按 `Cmd + 3` 切到 Ops
- 复制粘贴填表

### 第三步：执行构建
- 在 Ops 页面点"执行构建"

---

## 📍 脚本位置

所有脚本都在：`/Users/c./.qclaw/scripts/`

---

## 📝 快捷键

- `Cmd + 1` - Git（CodeHub）
- `Cmd + 2` - Jira
- `Cmd + 3` - Ops（CI/CD）

---

## ⚙️ Git 别名

| 别名 | 命令 | 说明 |
|------|------|------|
| `git a` | `add -A` | 添加所有文件 |
| `git cm "msg"` | `commit -m` | 提交 |
| `git s` | `status` | 查看状态 |
| `git c <branch>` | `checkout` | 切换分支 |
| `git cb <branch>` | `checkout -b` | 创建并切换分支 |
| `git lg` | 美化的 log | 查看提交历史 |
| `git cane` | `commit --amend --no-edit` | 修改上次提交 |
| `git pr` | `pull --rebase` | 变基拉取 |

**最后更新：** 2026-03-27 17:00
