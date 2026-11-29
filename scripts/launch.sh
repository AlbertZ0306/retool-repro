#!/usr/bin/env bash
# 用法：bash scripts/launch.sh <run-name> <python 脚本> [参数...]
# 后台运行（setsid nohup，会话断开不受影响），日志与元信息写入 runs/<run-name>/。
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/env.sh
name="$1"; shift
dir="runs/$name"
if [ -e "$dir/train.log" ]; then echo "已存在 $dir/train.log，换一个 run-name 或手动删除"; exit 1; fi
mkdir -p "$dir"
{
  echo "date: $(date '+%F %T %z')"
  echo "git: $(git rev-parse --short HEAD)$(git diff --quiet || echo ' (dirty)')"
  printf 'cmd: python'; printf ' %q' "$@"; echo
} > "$dir/meta.txt"
setsid nohup python -u "$@" > "$dir/train.log" 2>&1 < /dev/null &
echo $! > "$dir/pid"
echo "started $name pid=$(cat "$dir/pid")  log: $dir/train.log"
