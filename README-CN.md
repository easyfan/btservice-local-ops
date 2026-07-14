# btservice-local-ops

一个 Claude Code agent，在本机 Docker 上**从零建立并运维容器化的 [backtrader](https://github.com/easyfan/backtrader) 回测服务（`btservice`）**——从空白机器一路到日常运维。

一个 agent，两种模式：

- **§0 Bootstrap**（全新机器、还没有代码）：检查容器运行时 → `git clone` backtrader 仓库 → 造样例数据 → 构建镜像 → 起栈 → 冒烟验收。
- **运维**（已部署）：五维健康检查、生命周期（启停/重启/重建/扩缩容）、job 级调试、常见问题处置手册。

服务本身是单镜像多角色，docker-compose 编排四类容器：**gateway**（FastAPI REST）、**redis**（RQ 队列）、**worker×N**（spawn 子进程跑 backtrader 回测）、**cleanup**（结果 TTL 清理）。

---

## 为什么做成 agent 而不是一份手册

本地容器运维重复且坑多（colima 特性、virtiofs 挂载规则、静默空回测、RQ worker 存活判断）。本 agent 把整套运维手册固化下来——实测过的命令、诊断报告表、Gotcha、破坏性操作确认门——让你用自然语言驱动（"搭建 btservice"、"检查 btservice"、"worker 挂了"），而不必记一堆参数。

所有生命周期操作统一走 backtrader 仓库自带的 `run.sh`，agent 从不自行拼裸 `docker` 命令。

---

## 安装

```bash
git clone https://github.com/easyfan/btservice-local-ops.git
cd btservice-local-ops
./install.sh          # 安装 agents/btservice-local-ops.md 到 ~/.claude/
```

卸载：`./install.sh --uninstall`。预览：`./install.sh --dry-run`。

---

## 快速上手

装好后，直接对 Claude Code 说：

| 你说 | agent 做 |
|------|---------|
| "搭建 btservice" | §0：runtime 检查 → clone → build → up → 冒烟 |
| "检查 btservice" / "btservice 状态" | 五维健康检查 + 诊断表 |
| "启动 / 停 / 重启 / 扩容 worker" | 走 `run.sh` 生命周期（破坏性操作先确认） |
| "job 卡住 / failed / 没成交" | job 级调试（状态、log.txt、队列） |
| "worker 挂了 / 队列积压 / OOM" | 常见问题处置 |

---

## 前置要求

- **Docker** —— macOS 强烈推荐 [colima](https://github.com/abiosoft/colima)（别用 Docker Desktop，其 `credsStore` 在 colima 下会挂死构建）。缺失时 agent 会引导安装/启动。
- 能访问 `github.com/easyfan/backtrader`（公开仓库，无需认证）。
- Bootstrap 会 clone backtrader 仓库（默认 `~/backtrader`）；其余（`run.sh`、Dockerfile、compose、样例数据）随 clone 一并带来。

---

## ⚠️ 仅限本地使用

`btservice` 策略模式接收用户提交的 Python 并在 worker 内 `exec_module` **执行、无沙箱**——提交策略即远程代码执行。本 agent 仅面向**本地可信**使用，规则明令禁止公网暴露。切勿把 btservice 放到公网端点。

---

## 安装的文件

| 文件 | 目标位置 | 用途 |
|------|---------|------|
| `agents/btservice-local-ops.md` | `~/.claude/agents/` | 双模建站 + 运维 agent |

agent 自包含；真正的服务代码（`run.sh`、Dockerfile、docker-compose.yml、样例数据）在 backtrader 仓库里，由 §0 Bootstrap 拉取。

---

## Changelog

### v1.0.0 (2026-07-15)

首个版本。

| 项 | 说明 |
|----|------|
| 双模 agent | §0 Bootstrap（clone→build→up→冒烟）+ 日常运维 |
| 健康检查 | 五维：运行时、四类容器（含 RestartCount 重启循环检测）、redis 队列 + worker 心跳 + FailedJobRegistry、数据挂载、近期 job 扫描 |
| 生命周期 | 全走 `run.sh`；破坏性操作（`down`/`restart`/`rebuild`/删卷）需先确认 |
| job 调试 | 容器健康 ≠ job 正确：状态 / log.txt / 队列排查 |
| 安全 | 仅本地规则（策略模式 = 无沙箱 RCE）；机读 `[BTSVC_OPS]` 状态行含异常终止保障 |
| 已评审 | 通过两轮 skill-review 委员会（opus Challenger）；findings 应用前均据源码核对 |

See [README.md](README.md) for full English release notes.
