# Capy 桌面端简体中文汉化补丁

给 [Capy](https://capy.ai) Windows 桌面端做的简体中文汉化。Capy 目前没有界面语言设置，这个补丁在客户端本地渲染页面里注入一个小型 DOM 翻译脚本，把界面英文文案替换成中文，不改动 Capy 的 JavaScript 逻辑，也不影响会话数据、账号和计费。

- 适用版本：Capy 桌面端 Windows x64（已在 **0.13.3**、**0.14.0** 上安装验证；`%LOCALAPPDATA%\Programs\Capy\resources\renderer`）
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

## 升级后失效 / 更新后恢复

Capy 自动升级会整套覆盖 `%LOCALAPPDATA%\Programs\Capy\resources\renderer`，所以更新后界面会回到英文，而且不只是注入的 `<script>` 没了：

- `_shell.html` 被替换成新版原文件
- `assets\capy-zh-cn.js` 被删除
- 同目录的备份 `_shell.html.capy-zh-original` 也会一起被清掉

这属于正常现象，不是补丁坏了。恢复步骤：

1. 完全退出 Capy 桌面端（包括右下角托盘图标）。
2. 双击本目录里的 `安装汉化.bat`（或在 PowerShell 里运行 `.\install.ps1`）。
3. 重新打开 Capy。已经开着 Capy 的话，也可以装完后在窗口里按 `Ctrl+R` 重新加载。

脚本会按新版本的 `_shell.html` 重新备份并注入，旧版本留下的备份不需要保留。如果升级幅度较大（例如界面大改），可能会有新增的英文文案没被翻译，属于词典未覆盖，不是恢复失败。

### 自动恢复（Windows 计划任务）

如果不想每次升级后手动重装，可以注册一个每 5 分钟检查一次的计划任务，检测到补丁被覆盖就自动重新注入（执行 `auto-reapply.ps1`，无窗口）：

```powershell
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "<本目录>\auto-reapply.ps1"'
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 5)
Register-ScheduledTask -TaskName 'CapyZhAutoRepair' -Action $action -Trigger $trigger -Description 'Re-apply Capy zh-CN patch after auto-update' -Force
```

取消自动恢复：

```powershell
Unregister-ScheduledTask -TaskName 'CapyZhAutoRepair' -Confirm:$false
```

自动恢复只改 `_shell.html` 和 `assets\capy-zh-cn.js`；已经打开的 Capy 窗口仍需按一次 `Ctrl+R` 或重开才能看到中文。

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
| `auto-reapply.ps1` | 升级后自动恢复脚本（配合 Windows 计划任务使用） |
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
