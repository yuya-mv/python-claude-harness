# セキュリティ評価基準

> QA Engineer が評価時に参照するセキュリティ基準。
> Python プロジェクト向け汎用基準。プロジェクト固有のリスクは `.claude/rules/python-specific.md` に追記すること。

## Pass 1 — CRITICAL（最高重大度）

1件でも FAIL があれば全体 FAIL。

### SEC-1: パスワード・機密情報

| ID | 基準 | 検出方法 |
|----|------|----------|
| SEC-1a | 設定ファイルにパスワードが平文保存されていない | grep: password |
| SEC-1b | ソースコード内にハードコードされたパスワードがない | grep: password =, secret = |
| SEC-1c | 機密設定ファイルが .gitignore に含まれている | .gitignore 確認 |

### SEC-2: ファイル操作の安全性

| ID | 基準 | 検出方法 |
|----|------|----------|
| SEC-2a | パストラバーサル: ユーザー入力のパスを検証している | コード検査: os.path.join, Path |
| SEC-2b | 一時ファイルが適切に削除されている | コード検査: tempfile 使用箇所 |

## Pass 2 — INFORMATIONAL（中重大度）

### SEC-3: エラーハンドリング

| ID | 基準 | 検出方法 |
|----|------|----------|
| SEC-3a | except Exception が新規追加されていない | grep: except Exception |
| SEC-3b | エラーメッセージに機密情報が露出していない | コード検査: エラー出力内容 |

### SEC-4: 依存性

| ID | 基準 | 検出方法 |
|----|------|----------|
| SEC-4a | `.claude/rules/architecture.md` の禁止ライブラリが使用されていない | grep: import [禁止ライブラリ名] |
| SEC-4b | requirements.txt に不要な依存がない | requirements.txt 確認 |
