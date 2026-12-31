#!/usr/bin/env bash
# 运行记录只留最近两次，正在跑的这次算一次。每个工作流开头跑它，只管自己的。
# 删不掉不影响正事，下次再删。要 actions: write 和 GH_TOKEN。
set -uo pipefail
file="${GITHUB_WORKFLOW_REF%%@*}" file="${file##*/}"
runs="repos/$GITHUB_REPOSITORY/actions"
gh api "$runs/workflows/$file/runs?per_page=100" \
  --jq '.workflow_runs | sort_by(.run_number) | reverse | .[2:][] | select(.status == "completed") | .id' |
  while read -r id; do
    gh api -X DELETE "$runs/runs/${id%$'\r'}" --silent < /dev/null && echo "删掉了 $id" || echo "没删掉 $id"
  done
exit 0
