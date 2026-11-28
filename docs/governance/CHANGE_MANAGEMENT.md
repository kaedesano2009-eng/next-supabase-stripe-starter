# CHANGE_MANAGEMENT — 変更管理

最終更新: 2026-11-28

## 1. 変更の分類
| 分類 | 例 | 承認者 | 手続 |
|---|---|---|---|
| 標準変更 | 文言修正、依存パッケージのパッチ更新、テストの追加 | 技術責任者（PR レビュー） | PR ＋ CI 合格 |
| 通常変更 | 機能追加、マイグレーション、権限・RLS の変更 | 技術責任者＋セキュリティ担当（権限関連） | PR ＋ CI ＋ステージング検証＋ロールバック計画 |
| 重大変更 | 非機能目標・仕様の変更、インフラ・契約の変更、個人情報の取扱いの変更 | 経営責任者（＋個人情報保護管理責任者） | 変更申請（下記）、DECISIONS に記録 |
| 緊急変更 | 重大な脆弱性への対応、障害の復旧 | 技術責任者（事後に経営責任者へ報告） | VULNERABILITY_MANAGEMENT §4。事後 24 時間以内に記録 |

## 2. 変更申請の記録項目
変更 ID ／ 申請者 ／ 内容 ／ 理由 ／ 影響範囲（データ・権限・利用者）／ リスク ／ テスト計画 ／ **ロールバック計画** ／ 承認者・承認日 ／ 実施日 ／ 結果

## 3. 本番への反映（PRODUCTION）
1. PR を `main` にマージ（レビュー承認と CI 合格が条件）
2. ステージングへ自動デプロイし、スモークテストを行う
3. GitHub Environments の `production` で承認者が承認する（要設定）
4. 本番デプロイ後、スモークテスト（`/api/health`、主要ページ、ログイン、フォーム）
5. 問題があれば即時ロールバック（Vercel の前回デプロイを Promote。DB は「追加 → 移行 → 削除」の順で互換性を保つ）

## 4. リポジトリ設定（オーナーの操作が必要・未設定）
GitHub → Settings → Branches → `main` に保護ルールを追加:
- Require a pull request before merging（Required approvals: 1）
- Require status checks to pass（CI の `test` と `secret-scan`）
- Do not allow bypassing the above settings

GitHub → Settings → Environments → `production` を作成し、Required reviewers を設定する。

※ 現時点では未設定のため、PR がレビューなしでマージできる状態（R-17）。

## 5. 変更履歴
- 機能・文書の変更: docs/CHANGELOG.md
- 設計判断: docs/DECISIONS.md
- 本番の変更記録: 本番構築後に変更台帳（本書の付録）として運用する
