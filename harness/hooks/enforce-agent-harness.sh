#!/usr/bin/env bash
# PreToolUse hook: 実装ファイルの編集を sprint-contract.json なしでブロックする
set -u

INPUT_JSON="$(cat)"

# node で JSON パース（jq が未インストールの環境対応）
FILE_PATH="$(node -e "
  const d = JSON.parse(process.argv[1]);
  console.log(d.tool_input?.file_path || d.tool_input?.path || '');
" "$INPUT_JSON" 2>/dev/null)"

# ファイルパスが取得できない場合は許可
if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

# プロジェクトルートを取得し、相対パスに変換
PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)"
if [[ -z "$PROJECT_ROOT" ]]; then
  exit 0
fi
REL_PATH="${FILE_PATH#$PROJECT_ROOT/}"

# 許可リスト: これらのパスは常に編集可能（設定・ドキュメント・計画系）
case "$REL_PATH" in
  .claude/*|docs/*|tasks/*|templates/*|config/*|output/*|logs/*)
    exit 0 ;;
  CLAUDE.md|README.md)
    exit 0 ;;
  *.yaml|*.yml|*.spec|*.bat|*.ini|.gitignore)
    exit 0 ;;
esac

# 保護ディレクトリ: これらの配下は sprint-contract が必要
PROTECTED=false
case "$REL_PATH" in
  src/*|tests/*)
    PROTECTED=true ;;
esac

# 保護対象外なら許可
if [[ "$PROTECTED" != "true" ]]; then
  exit 0
fi

# sprint-contract.json の存在と有効性をチェック
CONTRACT="$PROJECT_ROOT/.claude/session-data/sprint-contract.json"
if [[ -f "$CONTRACT" ]]; then
  CRITERIA_COUNT="$(node -e "
    const fs = require('fs');
    try {
      const c = JSON.parse(fs.readFileSync(process.argv[1], 'utf8'));
      console.log(Array.isArray(c.criteria) ? c.criteria.length : 0);
    } catch { console.log(0); }
  " "$CONTRACT" 2>/dev/null)"
  if [[ "$CRITERIA_COUNT" -gt 0 ]]; then
    exit 0  # 有効な契約あり → 編集許可
  fi
fi

# ブロック: sprint-contract なし
cat >&2 <<'ERRMSG'
BLOCKED: sprint-contract.json が存在しません。

実装ファイル（src/, tests/）を直接編集することはできません。
以下のエージェントハーネスフローに従ってください:

  1. planner エージェントを起動 → .claude/session-data/spec.md を作成
  2. generator エージェントを起動 → qa-engineer と契約交渉 → sprint-contract.json 作成 → 実装
  3. qa-engineer エージェントで検証

直接実装は禁止されています。必ず planner → generator → qa-engineer のフローを使用してください。
ERRMSG
exit 2
