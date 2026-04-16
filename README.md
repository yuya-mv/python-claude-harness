# python-claude-harness

Python プロジェクト向け Claude Code エージェントハーネス。

Planner → Generator → QA Engineer の3エージェントパターンと、
Codex CLI を使った自律実装フローを提供します。

## インストール

```bash
git clone https://github.com/yuya-mv/python-claude-harness.git
cd python-claude-harness
./install.sh /path/to/your-project
```

## インストール後のセットアップ

### 1. ルールファイルのカスタマイズ（必須）

インストール後、以下のテンプレートファイルをプロジェクトに合わせて編集してください:

| ファイル | 内容 |
|----------|------|
| `.claude/rules/architecture.md` | アーキテクチャ原則・禁止ライブラリ・依存方向 |
| `.claude/rules/python-specific.md` | プロジェクト固有のPythonルール（使用ライブラリ固有の安全性等） |

`coding-style.md` は汎用コアルールのため変更不要です。

### 2. CLAUDE.md への追記

プロジェクトの `CLAUDE.md` に `claude-md-snippet.md` の内容を追記してください。

### 3. settings.json のマージ（既存プロジェクトの場合）

既存の `settings.json` がある場合は `.claude/settings.json.harness` が生成されます:

```bash
diff .claude/settings.json .claude/settings.json.harness
```

差分を確認して手動マージしてください。

## 使い方

```bash
# 1. Planner で仕様書を作成
claude agent planner "〇〇機能を追加したい"

# 2. Generator が仕様書を読んで Sprint Contract を提案し Codex で実装
claude agent generator

# 3. QA Engineer が Sprint Contract の全基準を検証
claude agent qa-engineer
```

## アップデート

```bash
cd python-claude-harness
git pull
./install.sh /path/to/your-project
```

テンプレートファイル（`rules/architecture.md`・`rules/python-specific.md`）は
既存ファイルがある場合スキップされるため、カスタマイズ内容は保持されます。

## ファイル構成

```
.claude/
├── agents/
│   ├── planner.md             # 仕様書生成（ハイレベル仕様 → spec.md）
│   ├── generator.md           # 実装（Sprint Contract提案 + Codex実行）
│   ├── qa-engineer.md         # 検証（Sprint Contract全基準をPASS/FAIL判定）
│   ├── tech-lead-reviewer.md  # コードレビュー（任意）
│   └── criteria/
│       ├── quality.md         # QL基準: ruff / mypy / pytest
│       ├── security.md        # SEC基準: パスワード・パストラバーサル等
│       └── technical.md       # TC基準: アーキテクチャ・関数サイズ・Pythonicパターン
├── hooks/
│   ├── enforce-agent-harness.sh  # PreToolUse: sprint-contract なしで src/ 編集をブロック
│   ├── format-lint-on-write.sh   # PostToolUse: .py 保存時に ruff 自動フォーマット
│   └── check-qa-engineer-run.sh  # Stop: QA Engineer 未実行を警告
├── scripts/
│   └── codex-implement.sh     # Codex CLI 実行スクリプト（spec.md + rules/ を渡す）
└── rules/
    ├── coding-style.md        # コアルール（変更不要）
    ├── architecture.md        # ★ カスタマイズ必須
    └── python-specific.md     # ★ カスタマイズ必須
```

## 設計思想

- **Sprint Contract**: Generator が「何を作るか・どう検証するか」を提案し、QA Engineer が合意
- **Codex 委譲**: 実装は Codex CLI に委譲。Claude はレビューと修正指示のみ
- **PreToolUse 強制**: Sprint Contract なしに `src/`, `tests/` を直接編集できない
- **シングルソース**: コーディングルールは `.claude/rules/` に集約し、Codex プロンプト・エージェントが参照

## ライセンス

MIT
