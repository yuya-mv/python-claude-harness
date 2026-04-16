#!/bin/bash
# python-claude-harness インストーラー
#
# 使用方法:
#   ./install.sh [ターゲットディレクトリ]
#
# 例:
#   ./install.sh                    # カレントディレクトリにインストール
#   ./install.sh /path/to/project   # 指定ディレクトリにインストール
#
# 再インストール（アップデート）も同じコマンドで実行できます。
# テンプレートファイル（rules/architecture.md 等）は既存ファイルがある場合スキップされます。

set -e

HARNESS_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${1:-$(pwd)}"
CLAUDE_DIR="$TARGET_DIR/.claude"

echo "=== python-claude-harness インストーラー ==="
echo "ハーネス: $HARNESS_DIR"
echo "ターゲット: $TARGET_DIR"
echo ""

if [ ! -d "$TARGET_DIR" ]; then
  echo "エラー: ターゲットディレクトリが存在しません: $TARGET_DIR" >&2
  exit 1
fi

# .claude/ ディレクトリ構造を作成
mkdir -p "$CLAUDE_DIR/agents/criteria"
mkdir -p "$CLAUDE_DIR/hooks"
mkdir -p "$CLAUDE_DIR/scripts"
mkdir -p "$CLAUDE_DIR/rules"
mkdir -p "$CLAUDE_DIR/session-data"
echo "[ ディレクトリ構造を作成しました ]"
echo ""

# エージェントファイルをコピー（常に上書き）
cp "$HARNESS_DIR/harness/agents/"*.md "$CLAUDE_DIR/agents/"
cp "$HARNESS_DIR/harness/agents/criteria/"*.md "$CLAUDE_DIR/agents/criteria/"
echo "✓ agents/ をコピーしました"

# フック・スクリプトをコピー（常に上書き）
cp "$HARNESS_DIR/harness/hooks/"*.sh "$CLAUDE_DIR/hooks/"
cp "$HARNESS_DIR/harness/scripts/"*.sh "$CLAUDE_DIR/scripts/"
chmod +x "$CLAUDE_DIR/hooks/"*.sh
chmod +x "$CLAUDE_DIR/scripts/"*.sh
echo "✓ hooks/ scripts/ をコピーしました"

# rules/coding-style.md はコアルール（常に上書き）
cp "$HARNESS_DIR/harness/rules/coding-style.md" "$CLAUDE_DIR/rules/"
echo "✓ rules/coding-style.md をコピーしました"

# テンプレートファイル: 既存がなければ作成、あればスキップ
for template in "$HARNESS_DIR/harness/rules/"*.template; do
  [ -f "$template" ] || continue
  filename="$(basename "${template%.template}")"
  dest="$CLAUDE_DIR/rules/$filename"
  if [ ! -f "$dest" ]; then
    cp "$template" "$dest"
    echo "✓ 作成: rules/$filename  ← ★ カスタマイズが必要です"
  else
    echo "- スキップ: rules/$filename（既存ファイルを保持）"
  fi
done

# settings.json の処理
SETTINGS_SRC="$HARNESS_DIR/settings.json.template"
SETTINGS_DEST="$CLAUDE_DIR/settings.json"
if [ ! -f "$SETTINGS_DEST" ]; then
  cp "$SETTINGS_SRC" "$SETTINGS_DEST"
  echo "✓ settings.json を作成しました"
else
  cp "$SETTINGS_SRC" "$SETTINGS_DEST.harness"
  echo "! settings.json が既に存在します"
  echo "  settings.json.harness として保存しました。手動でマージしてください:"
  echo "  diff \"$SETTINGS_DEST\" \"$SETTINGS_DEST.harness\""
fi

# session-data の初期化（存在しない場合のみ）
[ ! -f "$CLAUDE_DIR/session-data/sprint-contract.json" ] && echo '{}' > "$CLAUDE_DIR/session-data/sprint-contract.json"
[ ! -f "$CLAUDE_DIR/session-data/evaluation-result.json" ] && echo '{}' > "$CLAUDE_DIR/session-data/evaluation-result.json"

echo ""
echo "=== インストール完了 ==="
echo ""
echo "【次のステップ】"
echo ""
echo "1. 以下のファイルをプロジェクトに合わせてカスタマイズしてください:"
echo "   $CLAUDE_DIR/rules/architecture.md    ← アーキテクチャ原則"
echo "   $CLAUDE_DIR/rules/python-specific.md ← プロジェクト固有Pythonルール"
echo ""
echo "2. CLAUDE.md に以下を追記してください:"
echo "   ──────────────────────────────────────"
cat "$HARNESS_DIR/claude-md-snippet.md"
echo "   ──────────────────────────────────────"
echo ""
if [ -f "$SETTINGS_DEST.harness" ]; then
  echo "3. settings.json を手動マージしてください:"
  echo "   diff \"$SETTINGS_DEST\" \"$SETTINGS_DEST.harness\""
  echo ""
fi
echo "詳細は README.md を参照してください。"
