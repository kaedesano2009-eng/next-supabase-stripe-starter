# QUALITY_ASSURANCE_PLAN — 品質保証計画

最終更新: 2026-11-28

## 1. 品質目標
| 観点 | 目標 | 根拠 |
|---|---|---|
| 機能 | REQUIREMENTS_TRACEABILITY の必須要件がすべて COMPLIANT | AS §04 |
| セキュリティ | 重大・高の未解決脆弱性が 0（外部診断で確認） | AS §05 |
| アクセシビリティ | JIS X 8341-3:2016 AA ／ WCAG 2.2 AA（自動試験＋人による試験） | AS §03 |
| 性能 | LCP p75 2.5 秒以内、CLS 0.1 以下 | AS §03 |
| ユーザビリティ | 主要タスク（入会申請・見学予約・予約・キャンセル）の完了率と満足度の目標を UAT で設定 | DS-670.1 3.4.1 |
| コンテンツ | 掲載情報の正確性（未確定事項は「仮設定」と明示） | MS §37-5 |

## 2. 品質保証の活動
| 活動 | 方法 | 時期 | 記録 |
|---|---|---|---|
| 静的検査 | ESLint、TypeScript strict | 全 PR | CI |
| 単体・DB・E2E テスト | Vitest、PostgreSQL、Playwright | 全 PR | CI、TEST_PLAN |
| アクセシビリティ自動試験 | axe（WCAG 2.2 AA タグ） | 全 PR | CI |
| アクセシビリティ人的試験 | キーボード操作、スクリーンリーダー（VoiceOver / NVDA / TalkBack）、拡大表示 | 各フェーズの終了時、本番前 | ACCESSIBILITY_CHECKLIST |
| 性能測定 | ラボ測定（NFR §4 の方法） | 各フェーズの終了時 | NON_FUNCTIONAL_REQUIREMENTS |
| 品質の自己点検 | WEBSITE_QUALITY_CHECKLIST | 四半期 | 同左 |
| ユーザー受入テスト | USER_ACCEPTANCE_TEST | 各フェーズの終了時、本番前 | 同左 |
| 本番前の総合確認 | PRODUCTION_READINESS_CHECKLIST | 本番前 | RELEASE_APPROVAL |

## 3. 不具合の管理
GitHub Issues で管理する（重大度: Critical / High / Medium / Low）。Critical と High はリリースを止める。

## 4. 現在の品質（2026-11-28）
テスト結果は SECURITY_TEST_REPORT と TEST_PLAN。主な未達: 人によるアクセシビリティ試験、WebKit・実機の確認、負荷試験、UAT。
