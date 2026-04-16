#!/usr/bin/env bash
# Stop hook: sprint-contract が存在するのに qa-engineer が実行されていない完了を検出
set -u

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)"
if [[ -z "$PROJECT_ROOT" ]]; then
  exit 0
fi

CONTRACT="$PROJECT_ROOT/.claude/session-data/sprint-contract.json"
EVAL_RESULT="$PROJECT_ROOT/.claude/session-data/evaluation-result.json"

# 契約が存在しない = 実装フロー外 → 何もしない
[[ -f "$CONTRACT" ]] || exit 0

# 契約が空 (criteria なし) → 何もしない
CRITERIA_COUNT="$(node -e "
  const fs = require('fs');
  try {
    const c = JSON.parse(fs.readFileSync(process.argv[1], 'utf8'));
    console.log(Array.isArray(c.criteria) ? c.criteria.length : 0);
  } catch { console.log(0); }
" "$CONTRACT" 2>/dev/null)"
[[ "$CRITERIA_COUNT" -gt 0 ]] || exit 0

# 評価結果が契約より新しい → 評価済み → OK
CONTRACT_MTIME=$(stat -f %m "$CONTRACT" 2>/dev/null || stat -c %Y "$CONTRACT" 2>/dev/null)
if [[ -f "$EVAL_RESULT" ]]; then
  EVAL_MTIME=$(stat -f %m "$EVAL_RESULT" 2>/dev/null || stat -c %Y "$EVAL_RESULT" 2>/dev/null)
  if [[ "$EVAL_MTIME" -ge "$CONTRACT_MTIME" ]]; then
    exit 0
  fi
fi

# 未評価 → 警告 (stderr)
cat >&2 <<'ERRMSG'
[WARN] sprint-contract.json が evaluation-result.json より新しい状態で完了しようとしています。

QA Engineer 未実行の可能性があります。以下のいずれかを実行してください:
  1. qa-engineer エージェントで検証を実行する
  2. 実装が既に検証済みの場合は sprint-contract.json の criteria を空にしてアーカイブする

(この警告は .claude/hooks/check-qa-engineer-run.sh から出力されています)
ERRMSG
exit 0
