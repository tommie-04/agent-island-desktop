# Agent Island Desktop

[简体中文](#简体中文) · **[English](#english)**

A tiny 3D island that lives on your Mac desktop and reacts to Codex activity.

## 简体中文

在 Mac 桌面养一座会响应 Codex 的小岛。空闲时风车转动、居民串门，工作时对应的角色会亮起。拖动小岛就能换位置。

Mac 实机截图，来自同一次 Codex 工作会话

| 执行命令 | 工具返回 | 发送回复 |
| :---: | :---: | :---: |
| ![执行命令](docs/live/run.png) | ![工具返回](docs/live/verify.png) | ![发送回复](docs/live/reply.png) |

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

### 允许 Hooks 与验证联动

1. 在 Codex 打开 **Settings → Hooks**，或在 Codex CLI 输入 `/hooks`。找到用户配置中的 Agent Island 条目。
2. 逐项核对命令。路径应指向你自己的 `~/Applications/Agent Island.app/Contents/MacOS/Island`，参数为 `--hook`。仅对匹配的条目选择信任并启用。七项分别是 `UserPromptSubmit`、`PreToolUse`、`PermissionRequest`、`PostToolUse`、`SubagentStart`、`SubagentStop`、`Stop`。
3. 在仓库运行 `./install.sh doctor`，确认输出 `7/7 trusted and enabled`。检查命令依赖支持 `hooks/list` 的 Codex CLI。若版本不支持，请在 [Codex Hooks 设置](https://developers.openai.com/codex/hooks/) 中手动核对。
4. 打开小岛，新建一个 Codex 会话，试试「请运行 git status 并概括结果」。在 🏝 菜单查看「已收到 Codex 事件」。运行 `./install.sh live`，`online` 表示应用在线，`seenHook` 表示本次启动以来收到过 Hook，`seenSession` 表示收到过会话增量。

### 跟随会话计划

在 🏝 勾选「跟随会话计划」，再发一条任务。可以试试「请用 update_plan 列出三步计划，分别检查仓库结构、运行测试、总结结果，每步完成后更新计划」。当 Codex 发出明确的计划更新，中央角色显示已完成数量，🏝 → 本轮计划列出步骤。没有计划的任务只显示实际活动。结束或中断时清空步骤。

想接上已经打开的对话，可以让该对话中的 Codex 在本仓库执行 `./install.sh follow`。它通过 `CODEX_THREAD_ID` 定位本地会话，从连接时刻开始跟随。取消勾选即可停止读取会话。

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

默认只按 Hook 事件和工具名称分类。可选的计划跟随通过本机通知传递会话文件标识，读取默认目录 `~/.codex/sessions` 下对应 JSONL 的新增记录。多个会话共用小岛，计划跟随最近连接的会话。自定义目录、临时会话或记录格式变化可能使计划不可用。

计划文字只在本机菜单中显示，最多 32 步，每步 60 字。桌宠不会另存或上传会话、提示词或命令，也不会批准工具调用。屏幕共享时请留意菜单中的计划内容。角色表示活动类型，工具返回后请在 Codex 查看执行结果。若缺少结束事件，活动标签最多保留两分钟。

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

Captured on macOS during a live Codex session

| Running a command | Tool returned | Sending a reply |
| :---: | :---: | :---: |
| ![Running a command](docs/live/run.png) | ![Tool returned](docs/live/verify.png) | ![Sending a reply](docs/live/reply.png) |

### Connect to Codex

1. Open **Settings → Hooks** or enter `/hooks` in the Codex CLI. Find the user hooks for Agent Island.
2. Verify the executable points to your own `~/Applications/Agent Island.app/Contents/MacOS/Island` with the argument `--hook`. Trust and enable only matching entries for `UserPromptSubmit`, `PreToolUse`, `PermissionRequest`, `PostToolUse`, `SubagentStart`, `SubagentStop`, and `Stop`.
3. Run `./install.sh doctor` and look for `7/7 trusted and enabled`. This requires a CLI with `hooks/list` support. You can also review [Hooks in Codex](https://developers.openai.com/codex/hooks/) manually.
4. With the island open, start a fresh Codex session and ask it to run git status and summarize the result. Run `./install.sh live`. Look for `online` (app running), `seenHook` (hook received since launch), and optionally `seenSession` (session activity received).

### Follow a plan

Enable **🏝 → 跟随会话计划** and ask Codex to use update_plan to inspect the project, run tests and summarize results, updating each step as it goes. Explicit plan updates show a count above the coordinator and individual steps under **本轮计划**. Steps clear when the turn ends or is interrupted. Tasks without a plan show activity alone.

To attach an existing chat, ask Codex in that chat to run `./install.sh follow` from this repository. It uses `CODEX_THREAD_ID` to locate the local session and starts at the end of the file. Uncheck the menu item to stop following.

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

By default the app classifies hook events by event and tool name. Optional plan tracking passes a session file identifier through local notifications and reads new JSONL records for the most recently attached session under `~/.codex/sessions`. Custom paths, ephemeral sessions and changes to this file format can affect tracking. All sessions share the island.

Plan titles appear only in the local menu, up to 32 steps of 60 characters each. Be mindful when sharing your screen. The app neither saves nor uploads transcripts, prompts or commands, and never approves tools. Check Codex for actual tool results. Activity labels expire after at most two minutes if an end event is missing.

For development, run `node --test` to check hook merging and activity state. After installing dependencies, run `bash macOS/build.sh` to build the app.
