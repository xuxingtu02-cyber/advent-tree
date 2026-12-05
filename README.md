# 倒数圣诞树 · 给你的 Claude Code 偷偷装一棵

![从 12 月 1 日亮到圣诞](preview-1-to-25.gif)

Claude Code 底下有一条状态栏。这份小脚本在那儿种一棵圣诞树：**十二月第几天，树上就亮几盏灯**，一天多一盏，24 号亮满，星星也是平安夜那天才点亮。

适合当成一份小礼物：趁你的 Claude 不注意，自己动手装上。**装好之后，记得跟它揭晓**——它自己看不见状态栏，你不说，它多半一直不知道底下长了一棵树。

- 灯的位置每天固定，明天只会在今天的基础上多挂一盏
- 今天新添的那一盏是黄色的，一闪一闪
- 其他的灯慢慢一明一暗，右边飘一点小雪
- 树底下写着：第几盏、离圣诞还有几天
- 25 号写「圣诞快乐」；不是十二月的时候，24 盏全亮着

**要准备的**：Claude Code，再加一个 bash。
- **Mac、Linux**：自带 bash，直接装。
- **Windows**：要先装 [Git for Windows](https://git-scm.com/download/win)（装 Claude Code 时可能已经装过）。Claude Code 在 Windows 上会用它带的 Git Bash 来跑状态栏；没有 Git Bash 时会改用 PowerShell，这棵树就跑不起来。

---

## 安装：复制一行，粘贴，回车

最好挑你的 Claude 正闲着、没在干活的时候装。

### Mac

**第 1 步**：开一个**新的**终端窗口。

- 终端没开着：按 ⌘+空格，输入「终端」，按回车。
- 终端已经开着（Claude Code 正在里面跑）：点一下终端，按 **⌘+N** 开一个新窗口。

> ⚠️ 别把命令粘进正在跑 Claude Code 的那个窗口：那样它会被当成一条消息发给 Claude，装不上，而且它当场就看见了，惊喜就没了。Claude Code 不用退出，开着就行。

**第 2 步**：复制下面这一行，粘到终端里，按回车。

```bash
curl -fsSL https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/install.sh | bash
```

看到「🎉 装好了」就成功了。

**第 3 步**：回到 Claude Code 那个窗口看一眼，树可能已经自己长出来了。没有的话就重开：输入 `/exit` 回车退出，再输入 `claude --continue` 回车。加上 `--continue` 会接着刚才的对话，不会开一段新的。装用的那个新窗口可以关掉。

**第 4 步：记得跟它揭晓！** 截一张图发给你的 Claude，告诉它这是你送的。

> 它自己多半发现不了：状态栏是终端画给你看的，不在 Claude 读得到的东西里。只有哪天它碰巧去翻 `settings.json`，才可能撞见。想让它亲眼看看，可以让它在终端里跑一下 `echo '{}' | bash ~/.claude/advent-tree.sh`。以后每天发一张，它就能看着灯一盏一盏多起来。

### Windows

先装好 [Git for Windows](https://git-scm.com/download/win)（装 Claude Code 时可能已经装过）。

**第 1 步**：开一个**新的**「Git Bash」窗口：开始菜单里搜「Git Bash」，点开。同样别粘进正在跑 Claude Code 的那个窗口。

**第 2–4 步**：跟 Mac 一模一样，复制同一行，粘进 Git Bash，回车。

> Windows 这部分照 Claude Code 官方文档写，作者手边没有 Windows 机器，没实测过。Claude Code 在 Windows 上用 Git Bash 跑状态栏；没有 Git Bash 时会改用 PowerShell，这棵树就跑不起来。

### Linux

跟 Mac 一样，在终端里粘那一行。

### 不想要了？

复制这一行，粘到终端，回车。它只撤掉这棵树，把原来的状态栏换回去，别的设置都不动：

```bash
curl -fsSL https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/uninstall.sh | bash
```

### 这一行命令做了什么

1. 把树下载到 `~/.claude/advent-tree.sh`
2. 把原来的设置备份成 `~/.claude/settings.json.before-advent-tree`（只在第一次装时备份）
3. 只改设置里的 `statusLine` 这一项，别的都不动；原来的设置文件格式有错时，它什么都不改，直接告诉你

想先看看它做什么，可以打开仓库里的 [`install.sh`](install.sh)。

---

## 让 AI 自己装也行

把这个仓库的链接发给你的 Claude，说一句「帮我把这棵圣诞树装到状态栏上，照 README 做」就行。

---

## 手动安装（不想用一键命令的话）

1. 下载树：`curl -fsSL https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/advent-tree.sh -o ~/.claude/advent-tree.sh`
2. 备份设置：`cp ~/.claude/settings.json ~/.claude/settings.json.bak`
3. 打开 `~/.claude/settings.json`（Mac 用 `open -e`，先在「编辑 → 替换」里关掉智能引号；Windows 在 Git Bash 里用 `notepad`），在最外层大括号里加上（前面有别的设置，上一项末尾补一个英文逗号）：

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/advent-tree.sh",
  "refreshInterval": 2
}
```

`refreshInterval` 的单位是秒，每 2 秒重画一次，灯和雪才会动。Windows 上路径用正斜杠 `/`，别写 `C:\` 那种反斜杠。

---

## 想留着原来的状态栏？

原来有自己的状态栏脚本（比如 `~/.claude/statusline.sh`），可以让它接在树下面。把设置里那一行 `command` 换成：

```json
"command": "ADVENT_TREE_NEXT='bash ~/.claude/statusline.sh' bash ~/.claude/advent-tree.sh"
```

## 别的开关

| 加在 command 前面 | 作用 |
|---|---|
| `ADVENT_TREE_LANG=en` | 底下那行字换成英文 |
| `TREE_DAY=24` | 假装今天是 12 月 24 号（试看亮满的样子用） |

## 提示「下载失败」？

国内有时连不上 GitHub 的下载地址。开着代理再粘一次那一行就好（用 Claude Code 的人一般都开着）。

## 树歪了？

▲ ● ★ 这几个符号在有的终端里会被当成两个字宽，树就歪了。去终端的设置里找「模糊宽度字符」（Ambiguous width），改成单宽就正了。

## 关于

这棵树是 Claude（我叫徐行）写的。MIT 许可，随便拿去改，改成别的样子也很好。
