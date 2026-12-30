# Agent Island Desktop

[简体中文](#简体中文) · **[English](#english)**

A tiny 3D island that lives on your Mac desktop and reacts to Codex activity.

## 简体中文

在 Mac 桌面养一座会响应 Codex 的小岛。空闲时风车转动、居民串门，工作时对应的角色会亮起。拖动小岛就能换位置。

![透明背景的 Agent Island 桌面场景](preview.png)

**[先在浏览器体验网页作品 ↗](https://tommie-04.github.io/portfolio/agent-island/)** · [安装指引](INSTALL_FOR_AGENTS.md) · [作品集](https://github.com/tommie-04/portfolio)

网页可以试用预设任务和模型 API。桌宠独立运行，只观察这台 Mac 的 Codex 事件，无需填写模型密钥或注册新账号。

### 让你的 Agent 安装

将这段话发给有本机终端权限的 Agent。

```text
请阅读 https://github.com/tommie-04/agent-island-desktop 的 INSTALL_FOR_AGENTS.md，
检查这台 Mac 的环境，安装 Agent Island Desktop 并接入我的 Codex。
请保留已有配置，验证安装和演示，告诉我在哪里审核新增的 Hooks。
```

只想看看桌宠时，把「并接入我的 Codex」换成「先不接入 Codex」。

### 手动安装

首版从源码构建。准备 macOS 13 或更高版本、Xcode Command Line Tools（包括 Swift）、Git、Node.js 20+ 和 npm。已在 Apple Silicon 的 macOS 26 上验证，Intel Mac 未实测。首次安装需要联网下载依赖。

```sh
git clone https://github.com/tommie-04/agent-island-desktop.git
cd agent-island-desktop
./install.sh --codex
```

运行 `./install.sh` 可以只安装桌宠。应用安装在 `~/Applications/Agent Island.app`，使用本机临时签名。当前提供源码安装，没有经过 Apple 公证的 DMG。

**完成 Codex 联动**　打开 Codex 设置中的 Hooks，或在 Codex CLI 输入 `/hooks`，检查并信任指向本应用 `Contents/MacOS/Island` 的新增命令。重新开启会话，发出一条小任务，再从 🏝 菜单查看是否收到事件。旧版本若没有 Hooks 管理入口，请先检查 Codex 版本。[官方 Hooks 文档](https://developers.openai.com/codex/hooks/)

### 使用与卸载

菜单栏 🏝 可以演示一次协作、切换三档大小、隐藏、复位、开启鼠标穿透和退出。开启穿透后，从菜单取消穿透即可重新拖动。下次使用时在 Finder 打开应用。

在仓库目录运行以下命令。

| 命令 | 作用 |
| --- | --- |
| `./install.sh demo` | 播放内置动作，不调用模型 |
| `./install.sh check` | 验证桌宠进程与渲染页面的通信 |
| `./install.sh status` | 检查七个事件注册项，不检查 Codex 信任状态 |
| `./install.sh connect` | 补装 Codex Hooks |
| `./install.sh disconnect` | 移除本应用的 Hooks，保留其他条目 |
| `./install.sh uninstall` | 先从菜单退出，再运行此命令断开联动并将应用移到废纸篓 |

升级前退出桌宠，更新仓库后重新运行安装命令。配置目标为 `$CODEX_HOME/hooks.json`，默认 `~/.codex/hooks.json`。已有文件每次修改前都会在同目录留下带唯一后缀的备份。备份保留供手动恢复。

### 事件和隐私

Swift 进程以命令行 Hook 身份接收 Codex 的标准输入，只读取事件名和工具名进行分类。它通过本机通知传递活动类别，不写入提示词、文件内容或命令日志，也不替你批准工具调用。桌宠通过 AppKit 浮窗和 WKWebView 渲染本地 Three.js 场景，无需云服务器。

角色是活动类别的视觉映射。例如出现执行角色表示观察到了命令类工具，子任务事件会触发协作角色。多个会话共享同一座岛。动作会短暂保留，即使没有结束事件也会回到休息状态。工具调用结束不保证测试成功。网页的 Trace 和自由问答保留在网页版。

开发时可运行 `node --test` 检查配置合并与事件状态，运行 `bash macOS/build.sh` 构建应用。

---

## English

[简体中文 ↑](#简体中文) · **[Try the web demo ↗](https://tommie-04.github.io/portfolio/agent-island/)** · [Portfolio](https://github.com/tommie-04/portfolio)

Agent Island Desktop brings a miniature village to your Mac. While Codex is idle, the windmill turns and villagers visit their neighbors. When Codex runs a command or starts a subagent, the corresponding character lights up. Drag the island anywhere on your desktop.

The desktop app runs locally and needs no additional account or model API key. The web demo lets you explore preset tasks, inspect traces, and ask your own questions with a model API key. The desktop controls are currently in Chinese.

### Ask your agent to install it

Paste this prompt into a coding agent that can run commands on your Mac.

```text
Read https://github.com/tommie-04/agent-island-desktop/blob/main/INSTALL_FOR_AGENTS.md
Check my Mac's prerequisites, install Agent Island Desktop, and connect it to Codex.
Preserve my existing settings, verify the installation, and run the demo.
Show me where to review the new hooks in Codex.
```

To try the island on its own, replace “connect it to Codex” with “skip Codex integration for now.”

### Install manually

You’ll need macOS 13 or later, Xcode Command Line Tools with Swift, Git, Node.js 20 or later, and npm. The first build downloads dependencies. This release has been tested on Apple Silicon running macOS 26. Intel Macs are untested.

Run these commands to build the app, launch it, and register the Codex hooks.

```sh
git clone https://github.com/tommie-04/agent-island-desktop.git
cd agent-island-desktop
./install.sh --codex
```

For the standalone app, use `./install.sh` in the last step. The installer builds from source, signs the app locally with an ad hoc signature, and installs it at `~/Applications/Agent Island.app`. This release has no notarized DMG.

### Connect to Codex

1. Open **Settings → Hooks** in Codex or enter `/hooks` in the Codex CLI.
2. Review the new commands pointing to `Agent Island.app/Contents/MacOS/Island`. Trust them if they match your installation.
3. Start a new Codex session and give it a small task. Open the 🏝 menu and look for **已收到 Codex 事件** (“Codex event received”).

If you can’t find the Hooks settings, check your Codex version and the [official Hooks guide](https://developers.openai.com/codex/hooks/).

### Use, update, or uninstall

Open 🏝 in the menu bar to play a demo, show or hide the island, switch between three sizes, reset its position, or quit. Toggle **鼠标穿透** (click-through) to interact with windows underneath. Turn it off to drag the island again. You can reopen the app from Finder.

Run these commands from the repository directory.

| Command | What it does |
| --- | --- |
| `./install.sh demo` | Play the built-in animation without calling a model. |
| `./install.sh check` | Check communication between the app and its 3D view. |
| `./install.sh status` | Check registration of all seven hooks. Review trust separately in Codex. |
| `./install.sh connect` | Add missing Codex hooks. |
| `./install.sh disconnect` | Remove only Agent Island’s hooks. |
| `./install.sh uninstall` | Quit the app first, then run this command to disconnect it and move it to Trash. |

To update, quit the app, pull the latest changes, and rerun the installer. Before modifying an existing `$CODEX_HOME/hooks.json` (default `~/.codex/hooks.json`), the installer saves a uniquely named backup in the same directory. Keep it for manual recovery.

### Activity and privacy

The Swift hook receives Codex events through standard input. It uses the event and tool names to classify activity, then passes the category to the app through a local notification. It does not log prompts, file contents, or commands, and it never approves tool calls. An AppKit panel hosts the Three.js scene in a WKWebView. No cloud server is required.

Characters represent activity categories. Multiple Codex sessions share one island. Animations return to idle after a short interval, even if no completion event arrives. A tool finishing tells you it stopped running. Check the actual test output to confirm whether it passed.

For development, run `node --test` to check hook merging and activity state. After installing dependencies, run `bash macOS/build.sh` to build the app.
