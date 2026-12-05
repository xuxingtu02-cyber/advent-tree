#!/bin/bash
# 倒数圣诞树一键卸载：只撤掉状态栏里的这棵树，换回装之前的状态栏（没有就留空），别的设置都不碰。
# 用法：curl -fsSL https://raw.githubusercontent.com/xuxingtu02-cyber/advent-tree/main/uninstall.sh | bash
set -u
DIR="$HOME/.claude"
export ADVENT_SETTINGS="$DIR/settings.json" ADVENT_BACKUP="$DIR/settings.json.before-advent-tree"
say() { printf '%s\n' "$*"; }
[ -f "$ADVENT_SETTINGS" ] || { say "没找到设置文件，不用卸载。"; exit 0; }

ok=""
if python3 -c 'print(1)' >/dev/null 2>&1; then
  python3 - <<'EOF' && ok=1
import json, os
p, b = os.environ["ADVENT_SETTINGS"], os.environ["ADVENT_BACKUP"]
d = json.load(open(p, encoding="utf-8"))
if "advent-tree" in str(d.get("statusLine", {}).get("command", "")):
    old = json.load(open(b, encoding="utf-8")).get("statusLine") if os.path.exists(b) else None
    if old and "advent-tree" not in str(old.get("command", "")): d["statusLine"] = old
    else: d.pop("statusLine", None)
    tmp = p + ".tmp"; json.dump(d, open(tmp, "w", encoding="utf-8"), indent=2, ensure_ascii=False); os.replace(tmp, p)
EOF
elif command -v osascript >/dev/null 2>&1; then
  osascript -l JavaScript <<'EOF' >/dev/null && ok=1
ObjC.import('Foundation');
var env = $.NSProcessInfo.processInfo.environment;
var p = env.objectForKey('ADVENT_SETTINGS').js, b = env.objectForKey('ADVENT_BACKUP').js;
var read = function (f) { var s = $.NSString.stringWithContentsOfFileEncodingError(f, $.NSUTF8StringEncoding, null); if (s.isNil()) throw new Error('read'); return JSON.parse(s.js); };
var d = read(p);
if (d.statusLine && String(d.statusLine.command || '').indexOf('advent-tree') >= 0) {
  var old = $.NSFileManager.defaultManager.fileExistsAtPath(b) ? read(b).statusLine : null;
  if (old && String(old.command || '').indexOf('advent-tree') < 0) d.statusLine = old; else delete d.statusLine;
  var out = $.NSString.alloc.initWithUTF8String(JSON.stringify(d, null, 2) + '\n');
  if (!out.writeToFileAtomicallyEncodingError(p, true, $.NSUTF8StringEncoding, null)) throw new Error('write');
}
EOF
elif command -v powershell.exe >/dev/null 2>&1; then
  ADVENT_SETTINGS_WIN=$(cygpath -w "$ADVENT_SETTINGS" 2>/dev/null || echo "$ADVENT_SETTINGS") \
  ADVENT_BACKUP_WIN=$(cygpath -w "$ADVENT_BACKUP" 2>/dev/null || echo "$ADVENT_BACKUP") \
  powershell.exe -NoProfile -Command '
    $p = $env:ADVENT_SETTINGS_WIN; $b = $env:ADVENT_BACKUP_WIN
    $d = Get-Content -Raw -Encoding UTF8 $p | ConvertFrom-Json
    if ($d.statusLine -and ("$($d.statusLine.command)" -like "*advent-tree*")) {
      $old = $null
      if (Test-Path $b) { $old = (Get-Content -Raw -Encoding UTF8 $b | ConvertFrom-Json).statusLine }
      if ($old -and -not ("$($old.command)" -like "*advent-tree*")) { $d.statusLine = $old } else { $d.PSObject.Properties.Remove("statusLine") }
      [IO.File]::WriteAllText($p, ($d | ConvertTo-Json -Depth 100), (New-Object Text.UTF8Encoding $false))
    }
  ' && ok=1
fi
[ -n "$ok" ] || { say "❌ 没卸载成功，设置没有改动。"; exit 1; }
rm -f "$DIR/advent-tree.sh"
say "✓ 圣诞树撤掉了，状态栏换回了原来的样子。重开 Claude Code 生效。"
