# 系统与环境（细则）

> 从 `SKILL.md` §5 拆出。只在需要改本机环境、装服务、配开机自启、做卸载时读。

## 5. 系统与环境

- 依赖装在项目内（`node_modules/`、`.venv/`、`vendor/`），不装全局包、不改全局 PATH、不写注册表、不动系统级配置。
- 缓存指向项目内（如 `PIP_CACHE_DIR`、npm `cache`），不污染用户目录。
- 环境变量只在当前进程或项目内生效，不写用户级/系统级。
- 改动系统前留痕：改了什么、怎么撤销，写进交付说明。

## 5.1 改机器环境时集中，不散布

- 一个东西对应**一个安装根**：Linux 用 `/opt/<name>` 或 `~/.local/share/<name>`，Windows 用 `%LOCALAPPDATA%\<name>`；代码、配置、日志、数据、venv 全在其下。
- 不许把同一个东西拆到 `/etc`、`/usr/local/bin`、`/var/log`、`~/` 各放一点，也不许在 `/usr/local/bin` 里散落多个脚本——只放一个入口的软链。
- 必须进系统位置的（如 systemd unit），保持**一个文件**，内容里用绝对路径或软链指回安装根。
- 卸载 = 删一个根目录 + 撤一个注册文件；做不到就在交付时写明为什么、还残留什么。

## 5.2 Linux 开机自启：只走同一入口

- 一个程序只注册**一次**：systemd 一个 unit（需要定时再加一个 timer），不拆成多个 service 各管一段。
- 禁止同一件事同时挂在 systemd、cron、`/etc/rc.local`、`/etc/profile.d`、`~/.bashrc`、`~/.config/autostart` 多处；注册前先扫一遍已有渠道，有就复用或替换，不叠加。
- unit 里只写一行执行入口，如 `ExecStart=/opt/<name>/bin/<name> start`；不把业务逻辑、环境准备、多点启动堆进 unit。
- 入口脚本统一提供 `start|stop|status|restart`；开机自启、手动启动、卸载都复用它。
- cron 只留一条，且调同一个入口；`@reboot` 与 systemd 二选一，不同时用。
- 交付时写明：注册了哪个文件、`systemctl disable` 哪一项、删哪条 cron、删哪个目录即干净。

## 5.3 Windows 开机自启：同一个道理

- 一个程序只注册一个启动点：服务或计划任务二选一。
- 禁止「启动文件夹 + `HKCU\...\Run` + 计划任务」重复注册；优先计划任务（可查、可禁用、带日志）。
- 服务/任务指向同一个入口 `.ps1` 或 `.exe`，路径不重复写、参数不分散。
- 交付时给出 `schtasks /delete` 或 `sc delete` 的确切命令。
