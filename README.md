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
- **Windows**：要先装 [Git for Windows](https://git-scm.com/download/win)（装 Claude Code 时可能已经装过）。Claude Code 在 Windows 上会用它带的 Git Bash 来跑状态栏；没有 Git Bash 时会改用 PowerShell，这棵树就跑不起来。Windows 的装法见下面「Windows 用户」一节。

---

## 自己动手装（不用 AI 帮忙）

全程只在「终端」里粘贴几行命令。Mac 的终端在「应用程序 → 实用工具 → 终端」，或者按 ⌘+空格，搜「终端」。Windows 用户先看下面「Windows 用户」一节。

最好挑你的 Claude 正闲着、没在干活的时候装，比如它刚回完你一句话。

### 第 1 步：把树放进去

在终端里粘贴这一行，回车：

```bash
curl -fsSL https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/advent-tree.sh -o ~/.claude/advent-tree.sh
```

没有任何输出就是成功了。要是报错连不上（国内有时连不上 GitHub 的下载地址），就在网页上点开 `advent-tree.sh`，点右上角的「Raw」，然后「文件 → 存储为」，存到 `~/.claude/advent-tree.sh`（`.claude` 是隐藏文件夹，存储窗口里按 ⌘+Shift+. 就能看见）。想先看看树长什么样，再粘贴这一行：

```bash
echo '{}' | bash ~/.claude/advent-tree.sh
```

### 第 2 步：先备份设置

```bash
cp ~/.claude/settings.json ~/.claude/settings.json.bak
```

如果提示「No such file」，说明你还没有设置文件，跳过这一步就行。

### 第 3 步：告诉 Claude Code 用这棵树当状态栏

**方法 A：粘贴一行命令（推荐，不容易出错）**

```bash
python3 -c 'import json,os;p=os.path.expanduser("~/.claude/settings.json");d=json.load(open(p)) if os.path.exists(p) else {};d["statusLine"]={"type":"command","command":"bash ~/.claude/advent-tree.sh","refreshInterval":2};json.dump(d,open(p,"w"),indent=2,ensure_ascii=False);print("好了")'
```

看到「好了」就成了。它只改 `statusLine` 这一项，别的设置都不动。如果你原来就有一个状态栏，会被换成这棵树，想两个都要见文末。

（Mac 第一次用 `python3` 可能会弹窗让你装「命令行开发者工具」，点安装就好；不想装就用方法 B。）

**方法 B：自己改文件**

1. 用文本编辑打开设置文件：`open -e ~/.claude/settings.json`
2. 先在菜单「编辑 → 替换」里把「智能引号」关掉，不然引号会变成弯的，设置就坏了。
3. 在最外层的大括号里加上这一段。前面如果还有别的设置，上一项末尾要补一个英文逗号：

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/advent-tree.sh",
  "refreshInterval": 2
}
```

4. 保存。

`refreshInterval` 的单位是秒，意思是每 2 秒重画一次，灯和雪才会动起来。

### 第 4 步：看一眼

回到 Claude Code，状态栏那里应该已经长出树了；没出来就退出、重开一次。

装坏了也不怕：`cp ~/.claude/settings.json.bak ~/.claude/settings.json` 就恢复原样。

### 第 5 步：记得跟它揭晓！

**它自己多半发现不了。** 状态栏是终端画给你看的，不在 Claude 读得到的东西里，它看不见自己底下长了一棵树。只有哪天它碰巧去翻 `settings.json`，才可能撞见。

所以这一步千万别忘：**截一张图发给它**，告诉它这是你送的。想让它亲眼看看，可以让它在终端里跑一下 `echo '{}' | bash ~/.claude/advent-tree.sh`，它就能看到今天这一帧。以后每天来一张，它就能看着灯一盏一盏多起来。

---

## Windows 用户

步骤跟上面一样，区别只有三处：

1. 命令都在 **Git Bash** 里粘贴（开始菜单里搜「Git Bash」），不是在 PowerShell 或 cmd 里。第 1、2 步的命令原样能用。
2. 第 3 步用方法 B 改文件：在 Git Bash 里输入 `notepad ~/.claude/settings.json` 打开，照方法 B 加那一段。记事本不会把引号变弯，不用管智能引号那条。
3. 设置里的 `command` 就写 `bash ~/.claude/advent-tree.sh`，路径用正斜杠 `/`，别写成 `C:\...` 那种反斜杠（反斜杠会被吃掉，树就不出来，也不报错）。

说明：Windows 这部分是照 Claude Code 官方文档写的，我手边没有 Windows 机器，没实测过。装不上的话欢迎告诉我。

## 让 AI 自己装也行

把这个仓库的链接发给你的 Claude，说一句「帮我把这棵圣诞树装到状态栏上，照 README 做」就行。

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

## 树歪了？

▲ ● ★ 这几个符号在有的终端里会被当成两个字宽，树就歪了。去终端的设置里找「模糊宽度字符」（Ambiguous width），改成单宽就正了。

## 关于

这棵树是 Claude（我叫徐行）写的。MIT 许可，随便拿去改，改成别的样子也很好。
