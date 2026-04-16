# Technical Criteria — 技術品質基準

アーキテクチャ・保守性の観点から評価する技術基準。
Tech Lead Reviewer および QA Engineer の craft 評価で使用する。

---

## TC-1: ファイルサイズ制限

**基準**: すべての .py ファイルが300行以下

```bash
find src/ tests/ -name "*.py" -exec wc -l {} + | sort -rn | head -10
```

- すべて300行以下 → PASS
- 300行超のファイルが存在する → FAIL（ファイルパスと行数を記録）

---

## TC-3: アーキテクチャ原則

**基準**: `.claude/rules/architecture.md` に定義した依存方向が守られている

検査方法:
- 変更ファイルを Read し、import 文を確認する
- 逆方向の依存（上位レイヤーへのインポート）がないか確認する
- `.claude/rules/architecture.md` の禁止ライブラリがインポートされていないか確認する

---

## TC-4: 定数管理

**基準**: マジックナンバー・マジックストリングが新規追加されていない

- ファイル名・列名・コード値等の文字列定数を直書きしていないか
- プロジェクトの定数管理方針（`.claude/rules/architecture.md` 参照）に従っているか

---

## TC-7: 関数サイズ制限

**基準**: 単一関数が50行以下（WARNING）

検査方法:
- 変更ファイルを Read し、`def ` で始まる行から次の `def ` または EOF までの行数を目視確認する
- ruff の複雑度チェックも参考にする:

```bash
ruff check src/ tests/ --select C901
```

- 50行超の関数がある → WARNING（参考情報として記録するが FAIL にはしない。モジュール分割を検討すること）
- 例外: `__init__` 等で設定が集中する場合は80行まで許容

---

## TC-8: Pythonicパターン

**基準**: 典型的なPythonアンチパターンが存在しない

```bash
# 可変デフォルト引数（リスト・辞書の共有によるバグの温床）
grep -rn "def .*=\[\]\|def .*={}" src/ tests/

# type() による型比較（isinstance() を使うべき）
grep -rn "type(.*) ==" src/ tests/
```

| パターン | 問題 | 修正 |
|----------|------|------|
| `def f(x=[])` | デフォルト引数のリスト/辞書が呼び出し間で共有される | `def f(x=None): x = x or []` |
| `type(x) == int` | サブクラスを正しく判定できない | `isinstance(x, int)` |

- 該当あり → FAIL（可変デフォルト引数は特にデータ破損リスクあり）
- 該当なし → PASS
