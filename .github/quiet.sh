#!/usr/bin/env bash
# quiet.sh <叫什么> <命令…>：这里的日志谁都能看，成了只说一声，没成就去掉源码再说原因。
set -uo pipefail
name="$1"; shift
log="$(mktemp)"
start=$SECONDS
if "$@" > "$log" 2>&1; then
  echo "$name：好了，$((SECONDS - start)) 秒"
else
  code=$?
  echo "$name：没成（$code），$((SECONDS - start)) 秒"
  # 编译器引用的源码都带竖线或箭头
  grep -vE '^ *([0-9]+ *)?\||^ *(-->|:::|=|\.\.\.)|^ *(Compiling|Downloading|Downloaded|Checking|Updating|Locking) ' "$log" | tail -25
  # 管理面板读得到这一行
  said="$(grep -m1 '^没有发布：' "$log" || grep -m1 -E '^error(\[E[0-9]+\])?: ' "$log" | sed "s/^/$name没成：/" || true)"
  said="${said:-$name没成，在自己电脑上编一遍看原因}"
  echo "::error::${said//%/%25}"
  exit 1
fi
