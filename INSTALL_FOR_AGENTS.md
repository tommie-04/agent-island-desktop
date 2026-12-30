# 在 macOS 上安装 Agent Island Desktop

1. 确认用户要求的是桌宠预览还是 Codex 联动。仅预览时不写入 Codex 配置。保留用户已有的项目目录和未提交改动。
2. 检查 `uname -m`、`sw_vers -productVersion`、`xcrun --find swiftc`、`git --version`、`node -v` 和 `npm -v`。需要 macOS 13+、Swift 命令行工具、Git、Node.js 20+ 和 npm。缺失时说明具体依赖和系统安装步骤。系统弹出的安装确认由用户完成。
3. 从 https://github.com/tommie-04/agent-island-desktop 克隆到用户可写目录。确认远端与安装脚本，阅读 install.sh、macOS/hooks.mjs 和 macOS/main.swift。已有同名应用时核实来源和退出状态。已有本项目的安装可以先运行 `./install.sh check` 判断是否在运行。不要使用 sudo。
4. 在仓库根目录运行 `node --test`。用户要求联动时核实当前 CODEX_HOME 对应其使用的 Codex 客户端，再运行 `./install.sh --codex`。预览时只运行 `./install.sh`。不要覆盖、清空或打印已有配置，不要代替用户信任 Hooks。
5. 等候应用启动后运行 `./install.sh check` 和 `./install.sh demo`。若启动较慢，等待几秒再重试一次。需要联动时运行 `./install.sh status` 核实 7/7 注册。遇到错误，报告失败步骤，不把合成演示视为真实会话验证。
6. 告诉用户在菜单栏找 🏝。引导其在 Codex Settings → Hooks 或 CLI 的 `/hooks` 中审核新增条目，开启新会话后通过 🏝 确认实际事件。说明安装路径、备份位置、断开与卸载命令。只有实际收到 Codex 事件时才报告联动成功。

7. 用户在 Settings → Hooks 或 `/hooks` 中逐条核对本应用路径及 `--hook` 参数，信任并启用后运行 `./install.sh doctor`。确认 7/7。新会话执行 git status 后，运行 `./install.sh live` 核实 seenHook。检查命令不可用时手动确认，不编辑信任记录。
8. 计划跟随为可选功能。说明它读取本地会话新增记录，请用户在 🏝 勾选「跟随会话计划」。已有对话可在该对话中执行 `./install.sh follow`。用 `./install.sh live` 查看 seenSession。只有 Codex 发出明确的 update_plan 时才展示步骤。
