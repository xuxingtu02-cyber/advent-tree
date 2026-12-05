#!/bin/bash
# 倒数圣诞树：Claude Code 状态栏里的一棵小树，十二月第几天就亮几盏灯，一天多一盏，平安夜点亮星星。
# 安装和说明见同目录 README.md。MIT 许可，随便拿去改。
#
# 可选的环境变量：
#   ADVENT_TREE_NEXT="命令"   树下面再接一段你原来的状态栏（比如 "bash ~/.claude/statusline.sh"）
#   ADVENT_TREE_LANG=en       底下那行字用英文
#   TREE_DAY=24               假装今天是 12 月几号（试看用）
#   TREE_TICK=0               固定明暗的节拍（截图用）

input=$(cat)

R=$'\033[0m'
GREEN=$'\033[32m'; TRUNK=$'\033[33m'; DIM=$'\033[2m'; GOLD=$'\033[1;33m'; SNOW=$'\033[37m'
COLS=(31 36 35 34 37)                                  # 红、青、紫、蓝、白（黄留给今天那一盏）

day=${TREE_DAY:-$(date +%-d)}
month=$(date +%-m)
[[ -n $TREE_DAY ]] && month=12
(( month != 12 )) && day=24                            # 不是十二月就全亮
(( day > 24 )) && lit=24 || lit=$day
now=$(date +%s)
tick=${TREE_TICK:-$(( now / 2 ))}                     # 状态栏两秒刷一次

# 树的形状：每层左边空几格、有几个叶子
PAD=(7 6 5 4 3 2 1 0); WID=(1 3 5 7 9 11 13 15)

# 24 个挂灯的位置（第几层、第几格），用固定的种子洗一次，所以每天的灯位置不变，只是多一盏
slots=()
for r in 1 2 3 4 5 6 7; do
  for ((c = 1; c < WID[r] - 1; c += 2)); do slots+=("$r:$c"); done
done
RANDOM=2026
for ((i = ${#slots[@]} - 1; i > 0; i--)); do j=$(( RANDOM % (i + 1) )); t=${slots[i]}; slots[i]=${slots[j]}; slots[j]=$t; done
slots=("${slots[@]:0:24}")

# 哪一格挂了第几盏灯（bash 3.2 没有关联数组，拼成一串 " 行:格=序号 " 来查）
ORN=" "
for ((k = 0; k < lit; k++)); do ORN+="${slots[k]}=$k "; done
orn_at() { local hit=${ORN#* $1=}; [[ $hit == "$ORN" ]] && return 1; echo "${hit%% *}"; }

# 小雪：三片，各自一条列、各自的步子
snow_col=(20 23 26); snow_off=(0 4 7)
snowflake() {                                          # $1 = 行号，打印这一行右边的雪
  local row=$1 out="" k
  for k in 0 1 2; do
    local y=$(( (tick + snow_off[k]) % 11 ))
    if (( y == row )); then out+="${SNOW}·${R}"; else out+=" "; fi
    out+="  "
  done
  printf '%s' "$out"
}

# 底下那行字先定好：字比树宽时，整棵树往右挪，让树、树干、字对在同一条中线上
# 宽度按终端格子算：汉字两格，其余一格（· 也是一格）
if [[ $ADVENT_TREE_LANG == en ]]; then
  if (( month == 12 && day < 25 )); then left=$(( 25 - day )); note="light ${lit} of 24 · ${left} days to Christmas"; nw=$(( 33 + ${#lit} + ${#left} )); ncol=$DIM
  elif (( month == 12 && day == 25 )); then note="Merry Christmas"; nw=15; ncol=$GOLD
  else note="all 24 lights on"; nw=16; ncol=$DIM; fi
else
  if (( month == 12 && day < 25 )); then left=$(( 25 - day )); note="第 ${lit} 盏 · 离圣诞还有 ${left} 天"; nw=$(( 23 + ${#lit} + ${#left} )); ncol=$DIM
  elif (( month == 12 && day == 25 )); then note="圣诞快乐"; nw=8; ncol=$GOLD
  else note="二十四盏都亮着"; nw=14; ncol=$DIM; fi
fi
OFF=$(( nw > 15 ? (nw - 15 + 1) / 2 : 0 ))          # 树往右挪几格
NS=$(( (15 + 2 * OFF - nw) / 2 ))                     # 字从第几格开始
SNOWAT=$(( 17 + OFF > NS + nw + 2 ? 17 + OFF : NS + nw + 2 ))
INDENT=$(printf '%*s' "$OFF" '')

line() {                                               # $1 = 行号，$2 = 正文（已带颜色），$3 = 正文占几格；右边补齐再画雪
  local row=$1 body=$2 vis=$3
  printf '%s%s%*s%s\n' "$INDENT" "$body" $(( SNOWAT - OFF - vis )) '' "$(snowflake "$row")"
}

# 星星
if (( day >= 24 )); then star="${GOLD}★${R}"; else star="${DIM}☆${R}"; fi
line 0 "       $star" 8

# 树
for r in 0 1 2 3 4 5 6 7; do
  s=$(printf '%*s' "${PAD[r]}" '')
  for ((c = 0; c < WID[r]; c++)); do
    k=$(orn_at "$r:$c")
    if [[ -n $k ]]; then
      if (( k == lit - 1 && month == 12 && day <= 24 )); then      # 今天新添的那一盏
        (( tick % 2 )) && s+="${GOLD}●${R}" || s+="${DIM}${GOLD}●${R}"
      else
        col=${COLS[k % 5]}
        case $(( (tick + k) % 3 )) in                 # 慢慢明暗：亮、平常、暗
          0) s+=$'\033[1;'"${col}m●${R}" ;;
          1) s+=$'\033['"${col}m●${R}" ;;
          2) s+=$'\033[2;'"${col}m●${R}" ;;
        esac
      fi
    else
      s+="${GREEN}▲${R}"
    fi
  done
  line $(( r + 1 )) "$s" $(( PAD[r] + WID[r] ))
done

# 树干
line 9 "       ${TRUNK}▥${R}" 8

# 底下那行字（不跟着树挪，自己从第 NS 格开始）
printf '%*s%s%s%s%*s%s\n' "$NS" '' "$ncol" "$note" "$R" $(( SNOWAT - NS - nw )) '' "$(snowflake 10)"

# 想把原来的状态栏接在树下面，就设 ADVENT_TREE_NEXT
if [[ -n $ADVENT_TREE_NEXT ]]; then
  printf '%s' "$input" | bash -c "$ADVENT_TREE_NEXT"
fi
