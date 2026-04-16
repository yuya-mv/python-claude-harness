#!/bin/bash
# Codex CLI 実装スクリプト
#
# 役割の分担:
#   このスクリプト → Codex へのユーザープロンプト（仕様書 + 固定実装ルール）
#
# 呼び出し元: .claude/agents/generator.md の Step 4

set -e

SPEC_FILE=".claude/session-data/spec.md"
CONTRACT_FILE=".claude/session-data/sprint-contract.json"
RESULT_FILE="/tmp/codex-result-$$.md"

trap "rm -f $RESULT_FILE" EXIT

# OS 判定による sandbox 切替:
#   Windows では Codex v0.47.0 の workspace-write sandbox が機能せず
#   apply_patch に進まずハングする (2026-04-16 検証済み)。
#   そのため Windows では --dangerously-bypass-approvals-and-sandbox を使い、
#   代わりに外側 (Claude Code の hooks + 本スクリプト後段の git diff レビュー) で抑制する。
#   mac/Linux では Seatbelt / Landlock が効くため従来の --full-auto を維持。
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    CODEX_SANDBOX_FLAGS=(--dangerously-bypass-approvals-and-sandbox)
    echo "=== Codex sandbox: bypass (Windows) ===" >&2
    ;;
  *)
    CODEX_SANDBOX_FLAGS=(--full-auto)
    echo "=== Codex sandbox: full-auto (Unix) ===" >&2
    ;;
esac

if [ ! -f "$SPEC_FILE" ]; then
  echo "Error: $SPEC_FILE が存在しません" >&2
  exit 1
fi
if [ ! -f "$CONTRACT_FILE" ]; then
  echo "Error: $CONTRACT_FILE が存在しません" >&2
  exit 1
fi

{
  cat << 'PREAMBLE'
## 作業手順

実装を始める前に、以下の順番で進めること。

### Step 1: ExecPlan の作成（実装前に必須）

コードベースを探索し、`.claude/session-data/exec-plan.md` に ExecPlan を作成すること。
実装はExecPlan作成後に開始する。ExecPlanのフォーマット:

```
# ExecPlan: <タスク名>

## Purpose
実装後に何が動くか。確認方法も記述。

## Context and Orientation
関連する既存ファイルのパスと役割を列挙。用語を定義。

## Plan of Work
実装の順序を散文で記述。

## Concrete Steps
実行するコマンド・作成/変更するファイル・期待される出力。

## Progress
- [ ] ステップ1
- [ ] ステップ2

## Surprises & Discoveries
実装中に発見した想定外の事実を記録する。

## Decision Log
判断とその根拠を記録する。
```

ExecPlan作成後、Progressチェックリストを更新しながら実装を進めること。

### Step 2: 仕様書と検証基準の確認

PREAMBLE

  cat "$SPEC_FILE"

  printf "\n\n## Sprint Contract\n\`\`\`json\n"
  cat "$CONTRACT_FILE"
  printf "\n\`\`\`\n\n"

  # コーディング原則を rules/ から動的に読み込む（単一ソース）
  echo "## コーディング原則（必須遵守）"
  cat ".claude/rules/coding-style.md"
  cat ".claude/rules/architecture.md"
  cat ".claude/rules/python-specific.md"

  cat << 'POSTCHECK'

### Step 3: 実装後の自己チェック（必須）

実装が完了したら、以下を順番に実行し、エラーが0になるまで自分で修正すること。
1. ruff check src/ tests/
2. python -m mypy src/ --ignore-missing-imports
3. pytest tests/ -v

エラーが残った状態で終了しないこと。
POSTCHECK
} | codex exec "${CODEX_SANDBOX_FLAGS[@]}" --output-last-message "$RESULT_FILE" -

echo "=== Codex 完了 ==="
if [ -f "$RESULT_FILE" ]; then
  cat "$RESULT_FILE"
fi
