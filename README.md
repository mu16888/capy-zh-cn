# Capy 桌面端简体中文汉化补丁

给 [Capy](https://capy.ai) Windows 桌面端做的简体中文汉化。Capy 目前没有界面语言设置，这个补丁在客户端本地渲染页面里注入一个小型 DOM 翻译脚本，把界面英文文案替换成中文，不改动 Capy 的 JavaScript 逻辑，也不影响会话数据、账号和计费。

- 适用版本：Capy 桌面端 Windows x64 **0.13.3**（`%LOCALAPPDATA%\Programs\Capy\resources\renderer`）
- 已内置约 1600 条界面词条 + 常见动态格式规则
- 网页版 capy.ai 不受影响；托盘和应用原生菜单仍为英文

## 安装

双击 `安装汉化.bat`，然后**完全退出 Capy 桌面端**（包括右下角托盘图标）再重新打开。

脚本会：

1. 把 `capy-zh-cn.js` 复制到 `%LOCALAPPDATA%\Programs\Capy\resources\renderer\assets\`
2. 把 `_shell.html` 备份为 `_shell.html.capy-zh-original`
3. 在 `_shell.html` 的 `</body>` 前插入 `<script src="/assets/capy-zh-cn.js"></script>`

也可以在 PowerShell 里指定目录：

```powershell
.\install.ps1 -AppDir "D:\path\to\Capy\resources\renderer"
```

## 卸载

双击 `卸载汉化.bat`，恢复原始 `_shell.html` 并删除注入脚本，然后重启 Capy。

## 升级后失效

Capy 自动升级会覆盖 `resources\renderer` 下的文件，汉化会失效。重新运行一次 `安装汉化.bat` 即可。

## 工作原理

`capy-zh-cn.js` 是一个自包含的运行时翻译脚本：

- 用 `MutationObserver` 监听页面新增/变化的节点，按词典精确匹配替换文本，并处理 `placeholder`、`title`、`aria-label`、`aria-description`、`alt`、`data-tooltip` 等属性
- 内置正则规则处理 `3 of 12`、`2 hours ago`、`1,234 tokens`、`3 files`、`Message delivered with 2 files.` 等动态文案
- 跳过不应翻译的区域：`pre` / `code` 代码块、`textarea`、`contenteditable`（消息输入框）、终端（`.xterm`）、Markdown 正文（`.markdown-body` / `.prose`）
- 词典里没有的文案保持英文，不会导致白屏或报错

## 覆盖范围

侧边栏、会话列表、新建会话、模型选择、设置（通用/外观/快捷键/通知/集成）、自动化、评审、拉取请求、议题、账单、团队成员、设备与机器、技能与插件、技能与 MCP、Drive 等主要界面。

## 目录结构

| 路径 | 说明 |
| - | - |
| `capy-zh-cn.js` | 构建好的注入脚本（含词典） |
| `install.ps1` / `uninstall.ps1` | 安装、卸载脚本 |
| `安装汉化.bat` / `卸载汉化.bat` | 双击入口 |
| `src/translator-template.js` | 翻译运行时模板 |
| `src/dict.json` | 英文 → 中文词典 |
| `src/build.py` | 把词典注入模板生成 `capy-zh-cn.js` |

重新构建：

```bash
python src/build.py
```

## 已知限制

- 未收录的新文案会保留英文
- 仅覆盖运行在本地 renderer 的 Web UI，不含 Electron 原生菜单
- Capy 升级后可能需要按新词条补充词典

## 免责声明

非官方补丁，与 Capy / Scrapybara 无关。仅修改本机客户端静态资源，请自行评估后再使用。
