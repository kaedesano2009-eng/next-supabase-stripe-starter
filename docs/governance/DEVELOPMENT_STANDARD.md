# DEVELOPMENT_STANDARD — 開発標準

最終更新: 2026-11-28。実装上の詳細なルールは CLAUDE.md に記載し、本書はその上位の標準とする。

## 1. ブランチ・PR
- `main` は常にリリース可能な状態に保つ。作業は機能ブランチで行い、PR でのみ `main` に取り込む。
- PR には PR テンプレートの各項目（テスト結果・個人情報を含まないこと・未実装の明示・判断の記録）を記入する。
- **レビュー**: 実装者以外が 1 名以上承認する（体制が整うまでの例外は RELEASE_APPROVAL に記録）。AI が作成した変更も人がレビューする。
- コミットメッセージには変更の理由を書く。

## 2. コーディング
- TypeScript strict（`noUncheckedIndexedAccess`）、ESLint（Next.js の推奨設定と import 順序）、Prettier。
- ルートは薄く保ち、ロジックは `src/features/<domain>` に置く。
- サーバー専用のコードは `import 'server-only'` を付ける。秘密情報には `NEXT_PUBLIC_` を付けない。
- 書き込みは「サーバー側 zod 検証 → 認可 → DB（RLS ／ 権限を限定した DB 関数）」の順で行う。
- 金額は円の整数、日時は UTC で保存し Asia/Tokyo で表示・計算する。
- 個人情報・トークンをログに出さない（エラーコードのみ）。
- 新しいテーブルは RLS を有効にし、他会員のデータにアクセスできないことを確認する DB テストを追加する。
- 依存パッケージの追加は、必要性・保守状況・ライセンス・脆弱性を確認し、PR に理由を書く（不必要なライブラリを入れない: MS §37-10）。

## 3. テスト（完了の定義）
| 種類 | 必須の条件 |
|---|---|
| lint / 型検査 | エラー 0 |
| 単体（Vitest） | ドメインロジック（台帳・金額・検証・権限ユーティリティ）を追加したら必ずテストも追加 |
| DB（`npm run test:db`） | マイグレーションを変えたら RLS・制約のテストを追加 |
| E2E（Playwright） | 新しい公開ページは routes 登録で自動的に検査される。フォーム・認可は個別にテスト |
| アクセシビリティ | axe で serious / critical 0 |
| 性能 | 主要ページのラボ LCP 2.5 秒以内（NFR §4 の方法） |

## 4. 文書化
- 設計判断: docs/DECISIONS.md（ID 付き）
- 変更履歴: docs/CHANGELOG.md
- 要件とテストの対応: docs/governance/REQUIREMENTS_TRACEABILITY.md
- 未実装・仮設定は画面と文書の両方に明示する

## 5. 環境
| 環境 | 用途 | データ | 主な設定 |
|---|---|---|---|
| LOCAL | 開発者の PC・クラウド開発環境 | 架空のみ。Supabase 未接続でも可 | `APP_ENV=development` |
| DEVELOPMENT | 共有の開発環境（Supabase 開発プロジェクト） | 架空のみ | 本番とは別のキー・DB・ストレージ |
| STAGING | 本番相当の検証・UAT・DAST | 架空のみ | `APP_ENV=staging`、Basic 認証等でアクセスを制限、robots で全拒否 |
| PRODUCTION | 本番 | 実データ | `APP_ENV=production`、管理者アクセスを制限、変更は承認制 |

本番データを他の環境へコピーしない。本番のキーを他の環境で使わない。
