#!/usr/bin/env bash
# data.sh publish <游戏> [--force|--again]   在取来的源码里整理并发布一个游戏的条目数据
# data.sh record <游戏> <叫什么>             记下发布到了哪一版
#
# 这里的日志谁都能看，所以只写结果。要看详细的，在自己电脑上运行 ./tools/data.sh make。
# 结果另外写成 ::notice:: 和 ::error::，管理面板读的是它。
set -uo pipefail
cmd="$1" game="$2"; shift 2

case "$cmd" in
  publish)
    cd src
    log="$RUNNER_TEMP/data.log"
    if bash tools/data.sh publish "$game" "$@" > "$log" 2>&1; then
      told="$(grep -E '^(上游没动过|图库还没跟上|没有要发布的|发布好了|和上一份比)' "$log")"
      echo "$told"
      echo "::notice::${told//$'\n'/%0A}"
    else
      # 编译出错会带出源码，只挑自己写的那几句
      told="$(grep -E '^(没有发布：|整理出来的数据不对|从上游取数据没成|有不认识的物品类型|- (少了|上游是|类型|[0-9]+ [个把套件种]|这几把|基质|帝江号|命途|属性|道具|词条|主词条|副词条|角色|光锥|遗器|圣遗物|魔物|选单|指令里|干员|武器|装备|物品|设备|科技|任务|日常任务|活动|卡池|旅人|秘纹|音符|纪录|英文译名|图库里))' "$log" || true)"
      echo "$told"
      told="${told//%/%25}"
      echo "::error::没有发布，大家用的还是上一份%0A${told//$'\n'/%0A}"
      exit 1
    fi
    ;;
  record)
    set -e
    [ -f src/target/data/edition ] || exit 0
    mkdir -p data
    cat src/target/data/edition > "data/$game.txt"
    git add "data/$game.txt"
    git diff --cached --quiet && exit 0
    git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
      commit -qm "$1数据 $(cat "data/$game.txt")"
    for n in 1 2 3; do
      # 另一个游戏可能刚好也在记
      git push -q "https://x-access-token:$TOKEN@github.com/$GITHUB_REPOSITORY" "HEAD:$GITHUB_REF_NAME" && exit 0
      sleep $((n * 3))
      git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
        pull -q --rebase "https://x-access-token:$TOKEN@github.com/$GITHUB_REPOSITORY" "$GITHUB_REF_NAME"
    done
    exit 1
    ;;
esac
