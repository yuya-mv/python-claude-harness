## エージェントハーネス（python-claude-harness）

### 実装フロー

全ての機能実装は以下のフローを通すこと:

```
planner（spec.md作成）→ generator（契約交渉 + Codex実装）→ qa-engineer（検証）
```

- 実装ディレクトリ（`src/`, `tests/`）への直接編集は PreToolUse フックでブロックされる
- `.claude/session-data/sprint-contract.json` が存在する場合のみ編集が許可される
- QA Engineer 未実行で完了しようとすると Stop フックが警告を出す

### コーディング原則

詳細は `.claude/rules/` を参照:

- `.claude/rules/coding-style.md` — インデント・命名・型ヒント・サイズ制限
- `.claude/rules/architecture.md` — アーキテクチャ原則（カスタマイズ済み）
- `.claude/rules/python-specific.md` — Python固有ルール（カスタマイズ済み）
