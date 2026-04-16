# Quality Criteria — コード品質基準

Python プロジェクトに適用する静的解析・テスト品質基準。
QA Engineer の Step 6 で使用する。

---

## QL-1: コードフォーマット / Lint

**基準**: ruff によるフォーマット・Lint エラーが0件

```bash
ruff check src/ tests/
```

- 終了コード 0 かつ警告0件 → PASS
- エラー・警告あり → FAIL

> **注意**: Generator の PostToolUse フックで自動実行される。QA Engineer では重複実行不要。

---

## QL-2: 型チェック

**基準**: mypy による型エラーが0件

```bash
python -m mypy src/ --ignore-missing-imports
```

- 終了コード 0 かつ `Success: no issues found` → PASS
- エラーあり → FAIL

---

## QL-3: テスト

**基準**: pytest が全テスト PASS

```bash
pytest tests/ -v
```

- 終了コード 0 かつ FAILED/ERROR が0件 → PASS
- 失敗・エラーあり → FAIL

---

## QL-4: テストカバレッジ（参考）

ビジネスロジック（services/ または相当するディレクトリ）のテストが存在するか確認:

```bash
find tests/ -name "*.py" | head -20
```

- ビジネスロジックに対応するテストファイルが存在する → PASS
- テストファイルが存在しない → WARNING（FAIL にはしないが記録する）
