#!/bin/bash
# 倒数圣诞树一键安装：下载树 → 备份设置 → 把状态栏换成这棵树。
# 用法：curl -fsSL https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/install.sh | bash
# 只改 ~/.claude/settings.json 里的 statusLine 这一项；装之前的设置备份在 ~/.claude/settings.json.before-advent-tree
set -u
URL=https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/advent-tree.sh
DIR="$HOME/.claude"
TREE="$DIR/advent-tree.sh"
SETTINGS="$DIR/settings.json"
BACKUP="$DIR/settings.json.before-advent-tree"

say() { printf '%s\n' "$*"; }
fail() { say ""; say "❌ $*"; say "设置没有改动。可以截图这段话问作者，或者照 GitHub 页面上的「手动安装」做。"; exit 1; }

say "🎄 开始安装倒数圣诞树……"
mkdir -p "$DIR" || fail "建不了 $DIR 文件夹"

# 1. 下载树
curl -fsSL "$URL" -o "$TREE.tmp" || fail "下载失败（国内有时连不上 GitHub，开着代理再试一次）"
grep -q 'ADVENT_TREE' "$TREE.tmp" || { rm -f "$TREE.tmp"; fail "下载下来的不是这棵树（可能被网络劫持了），没有装"; }
mv "$TREE.tmp" "$TREE"
say "  ✓ 树放好了"

# 2. 备份设置（只在第一次装时备份，重复运行不会盖掉最早那份）
if [ -f "$SETTINGS" ] && [ ! -f "$BACKUP" ]; then
  cp "$SETTINGS" "$BACKUP" || fail "备份设置失败"
  say "  ✓ 原来的设置已备份"
fi

# 3. 改状态栏：python3 → Mac 自带的 JavaScript → Windows 的 PowerShell，哪个能用用哪个
export ADVENT_SETTINGS="$SETTINGS"
done_ok=""
if python3 -c 'print(1)' >/dev/null 2>&1; then
  python3 - <<'EOF' && done_ok=1
import json, os
p = os.environ["ADVENT_SETTINGS"]
d = json.load(open(p, encoding="utf-8")) if os.path.exists(p) and os.path.getsize(p) > 0 else {}
d["statusLine"] = {"type": "command", "command": "bash ~/.claude/advent-tree.sh", "refreshInterval": 2}
tmp = p + ".tmp"
json.dump(d, open(tmp, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
os.replace(tmp, p)
EOF
elif command -v osascript >/dev/null 2>&1; then
  osascript -l JavaScript <<'EOF' >/dev/null && done_ok=1
ObjC.import('Foundation');
var p = $.NSProcessInfo.processInfo.environment.objectForKey('ADVENT_SETTINGS').js;
var fm = $.NSFileManager.defaultManager;
var d = {};
if (fm.fileExistsAtPath(p)) {
  var s = $.NSString.stringWithContentsOfFileEncodingError(p, $.NSUTF8StringEncoding, null);
  if (s.isNil()) throw new Error('read failed');
  if (s.js.trim().length) d = JSON.parse(s.js);
}
d.statusLine = { type: 'command', command: 'bash ~/.claude/advent-tree.sh', refreshInterval: 2 };
var out = $.NSString.alloc.initWithUTF8String(JSON.stringify(d, null, 2) + '\n');
if (!out.writeToFileAtomicallyEncodingError(p, true, $.NSUTF8StringEncoding, null)) throw new Error('write failed');
EOF
elif command -v powershell.exe >/dev/null 2>&1; then
  WINP=$(cygpath -w "$SETTINGS" 2>/dev/null || echo "$SETTINGS")
  ADVENT_SETTINGS_WIN="$WINP" powershell.exe -NoProfile -Command '
    $p = $env:ADVENT_SETTINGS_WIN
    if ((Test-Path $p) -and ((Get-Item $p).Length -gt 0)) { $d = Get-Content -Raw -Encoding UTF8 $p | ConvertFrom-Json } else { $d = New-Object PSObject }
    $sl = [ordered]@{ type = "command"; command = "bash ~/.claude/advent-tree.sh"; refreshInterval = 2 }
    $d | Add-Member -NotePropertyName statusLine -NotePropertyValue $sl -Force
    [IO.File]::WriteAllText($p, ($d | ConvertTo-Json -Depth 100), (New-Object Text.UTF8Encoding $false))
  ' && done_ok=1
fi
[ -n "$done_ok" ] || fail "改设置那一步没成功（也可能是 settings.json 原来就有格式错误）"
say "  ✓ 状态栏已经换成圣诞树"

say ""
say "🎉 装好了！这个窗口可以关掉了。"
say "   有正在聊天的 Claude Code 窗口的话：在那个窗口输入 /exit 回车，再输入 claude --continue 回车，就能看到树（聊天记录不会丢）。"
say "   没有开着的：下次打开 Claude Code 就能看到。"
say "   最后一步别忘了：截图发给你的 Claude，告诉它这是你送的。它自己看不见状态栏。"
