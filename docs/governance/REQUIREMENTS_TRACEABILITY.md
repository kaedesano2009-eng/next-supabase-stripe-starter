# REQUIREMENTS_TRACEABILITY — 要件トレーサビリティマトリクス

最終更新: 2026-11-28 ／ 版: 1.0

## 凡例
- **ID 体系**: FR（機能）／NFR（非機能）／SEC（セキュリティ）／LEG（法令）／QA（ウェブ品質）／OPS（運用）
- **根拠**: MS＝MASTER_SPECIFICATION §、AS＝ADDITIONAL_MASTER_SPECIFICATION §、G-nn＝GOVERNMENT_GUIDELINES_REGISTER の ID
- **区分**: L＝法的義務／G＝政府向け基準を参考／V＝自主基準／C＝契約／B＝事業要件（オーナー指示）
- **状況**: C＝COMPLIANT／P＝PARTIALLY／N＝NON_COMPLIANT／NA／NV＝NOT_VERIFIED
- **テスト**: U＝`tests/unit`、E＝`tests/e2e`、D＝`supabase/tests`（DB）、M＝実測・手動
- **担当**: 現在は全項目「開発（AI 支援）／承認者未定」。体制確定後に記入する（IT_GOVERNANCE）
- **承認**: オーナーによる要件承認の記録。現時点では正式承認された要件はない（Phase 01 のマージ＝成果物の受領とし、要件承認とはみなさない）

| ID | 要件 | 根拠（該当箇所） | 区分 | 実装 | テスト | 結果 | 状況 | 未解決事項 | 承認 |
|---|---|---|---|---|---|---|---|---|---|
| FR-001 | 公式サイト 30 ページ（日英） | MS §07 | B | `src/app/[locale]/*`, `src/content/*`, `src/config/routes.ts` | E `public-site.spec.ts`（60 ページ×2 端末） | 合格 | C | 実写真・確定情報が未反映 | 未承認 |
| FR-002 | トップページ 13 構成 | MS §07 | B | `src/app/[locale]/page.tsx` | E（表示）、M（目視） | 合格 | C | — | 未承認 |
| FR-003 | 日英切り替え | MS §05 | B | `language-switcher.tsx`, `i18n/*` | U `content-i18n.test.ts`, E | 合格 | C | — | 未承認 |
| FR-004 | プラン比較（料金・上限をコードに固定しない） | MS §08 | B | `features/membership/*`, migration（plan versions） | U `plans-design.test.ts`, D §7 | 合格 | P | 管理画面は Phase 05 | 未承認 |
| FR-005 | プランのバージョン管理（既存契約を保護） | MS §08 | B | トリガー `guard_published_plan_version` | D「published version is immutable」 | 合格 | P | 契約テーブルは Phase 02 | 未承認 |
| FR-006 | 入会申請（承認制・最小限の情報） | MS §09 | B | `features/applications/*`, `submit_membership_application` | U `forms.test.ts`, E `forms.spec.ts`, D §1 | 合格 | C | 書類提出は Phase 02 | 未承認 |
| FR-007 | 申請ステータス 10 種・内部の審査記録 | MS §09 | B | enum `application_status`, `application_reviews` | D §4 | 合格 | P | 審査 UI は Phase 02 | 未承認 |
| FR-008 | 見学・相談・問い合わせ | MS §07 | B | `features/inquiries/*` | E `forms.spec.ts`, `csrf.spec.ts` | 合格 | C | 日程確定の運用 | 未承認 |
| FR-009 | 会員ログイン | MS §10, §25 | B | `features/auth/*`, `login/page.tsx` | E（未接続時の無効化、next の検証） | 部分 | NV | 実ログインは未検証 | 未承認 |
| FR-010 | 会員ダッシュボード（試作） | MS §10, §35 | B | `prototype/dashboard/page.tsx` | E（架空データ表示・noindex） | 合格 | P | 本実装は Phase 02〜05 | 未承認 |
| FR-011 | 利用回数台帳（仮確保→確定→返還） | MS §12 | B | `features/membership/ledger.ts` | U `ledger.test.ts`（14 件） | 合格 | P | DB 実装は Phase 02 | 未承認 |
| FR-012 | 統合予約・排他制御 | MS §12 | B | 設計のみ（BOOKING_RULES） | — | — | N | Phase 02 | 未承認 |
| FR-013 | 愛犬プロフィール・健康書類 | MS §11 | B | 設計のみ | — | — | N | Phase 02 | 未承認 |
| FR-014 | 送迎管理・引き渡しコード | MS §13 | B | 設計のみ | — | — | N | Phase 04 | 未承認 |
| FR-015 | ウェルビーイング記録（Five Domains） | MS §14 | B | 設計のみ（ANIMAL_WELFARE） | — | — | N | Phase 03 | 未承認 |
| FR-016 | 決済（ホスト型・Webhook 冪等） | MS §18 | B/C | 設計のみ | — | — | N | Phase 04 | 未承認 |
| FR-017 | スタッフ業務・服薬の二重確認 | MS §19 | B | 設計のみ | — | — | N | Phase 03 | 未承認 |
| FR-018 | 経営 KPI ダッシュボード | MS §21 | B | 設計のみ | — | — | N | Phase 05 | 未承認 |
| FR-019 | 緊急事態管理 | MS §32 | B | 設計のみ（INCIDENT_RESPONSE §5） | — | — | N | Phase 05 | 未承認 |
| NFR-01 | 月間稼働率 99.95% | AS §03 | B | — | — | — | N | 現構成では契約上達成不可（NFR 文書 §2） | 未承認 |
| NFR-02 | RPO 15 分（旧: 1 時間） | AS §03, MS §26 | B | — | — | — | NV | PITR が必要（費用承認） | 未承認 |
| NFR-03 | RTO 2 時間（旧: 4 時間） | AS §03, MS §26 | B | — | 復旧訓練 | 未実施 | NV | 実測が必要 | 未承認 |
| NFR-04 | 24/365 の自動監視 | AS §03 | B | `/api/health` | E（200 応答） | 合格 | N | 監視サービスが未選定 | 未承認 |
| NFR-05 | LCP p75 2.5 秒以内 | AS §03 | V | フォント構成（D-017） | M（ラボ: 1.9〜2.1 秒） | 合格（ラボ） | P | 実利用者の計測手段がない | 未承認 |
| NFR-06 | JIS X 8341-3 AA / WCAG 2.2 AA | AS §03, G-23, G-24 | V | `components/*`、トークン | E axe（16 件）、U コントラスト | 合格（自動） | P | 人による試験・方針公表 | 未承認 |
| NFR-07 | TLS 1.3 優先・1.2 以上、HSTS | AS §03, MS §25 | V | `next.config.ts`（HSTS） | E（ヘッダー） | 合格（HSTS） | NV | 本番 TLS の検査 | 未承認 |
| NFR-08 | 保存データの暗号化 | AS §03 | V | — | — | — | NV | 契約時に確認 | 未承認 |
| NFR-09 | 従業員・管理者の MFA 必須 | AS §03, MS §25 | V | AAL 確認のみ（`auth/actions.ts`） | — | — | N | Phase 02 | 未承認 |
| NFR-10 | モバイル対応・横スクロールなし | MS §05 | B | 全ページ | E（全ページ×iPhone） | 合格 | C | WebKit・実機 | 未承認 |
| NFR-11 | 動きの軽減設定に対応 | MS §05 | V | `globals.css`, `reveal.tsx` | M（Playwright reducedMotion） | 合格 | C | — | 未承認 |
| SEC-01 | RLS で会員間のデータを分離（IDOR/BOLA） | MS §20, §25, §34 | V | migration | D §2〜3 | 合格 | C | 予約・写真等は各フェーズ | 未承認 |
| SEC-02 | 権限昇格の防止・即時の権限停止 | MS §20 | V | role_assignments の制約・RLS | D §5 | 合格 | C | — | 未承認 |
| SEC-03 | 監査ログ（追記専用・改ざん検知） | MS §27 | V | `audit_logs`、ハッシュチェーン | D §6 | 合格 | P | 対象操作の網羅は各フェーズ、外部 WORM | 未承認 |
| SEC-04 | CSP（nonce）・セキュリティヘッダー | MS §25, G-11 5-(x), 9 | V | `proxy.ts`, `csp.ts`, `next.config.ts` | U `security.test.ts`, E | 合格 | C | style-src に unsafe-inline（D-009） | 未承認 |
| SEC-05 | CSRF 対策 | MS §25, G-11 6 | V | Server Actions | E `csrf.spec.ts` | 合格 | C | — | 未承認 |
| SEC-06 | XSS 対策 | G-11 5 | V | React、JSON-LD のエスケープ | E（ペイロードのエスケープ） | 合格 | C | — | 未承認 |
| SEC-07 | 入力値検証（サーバー側） | MS §25, G-05 4.2.3 | V | zod スキーマ、DB の CHECK 制約 | U `forms.test.ts`, D | 合格 | C | — | 未承認 |
| SEC-08 | ログイン試行回数の制限 | MS §25, G-12 (8) | V | `rate-limit.ts`, `auth/actions.ts` | U（rate limit） | 合格（単体） | P | メモリ方式（D-015） | 未承認 |
| SEC-09 | オープンリダイレクトの防止 | THREAT T-18 | V | `safe-redirect.ts` | U（8 件）、E | 合格 | C | — | 未承認 |
| SEC-10 | 保護領域の多層防御・noindex | MS §07 | V | `proxy.ts`、member layout | E（6 経路＋RSC プリフェッチ） | 合格 | C | — | 未承認 |
| SEC-11 | 内部情報を含まないエラー | G-11 1-(iii), G-12 (5) | V | `submit.ts` | E（404 本文の検査） | 合格 | C | — | 未承認 |
| SEC-12 | 秘密情報の管理・シークレットスキャン | MS §25 | V | `.gitignore`, `server-only`, gitleaks | CI | 未実行（CI 上） | P | 鍵ローテーションの運用 | 未承認 |
| SEC-13 | SCA・SBOM | AS §05 | V | npm audit、`npm run sbom`、Dependabot | M（脆弱性 0、57 コンポーネント） | 合格 | C | — | 未承認 |
| SEC-14 | SAST | AS §05 | V | — | — | — | N | G-10 | 未承認 |
| SEC-15 | DAST・外部診断 | AS §05, §12 | V | — | — | — | N | G-1 | 未承認 |
| SEC-16 | ファイルアップロードの安全対策 | MS §25 | V | 受付なし | — | — | NA（現時点） | Phase 02 | 未承認 |
| SEC-AUTH-05 | セッションの有効期限・無操作タイムアウト | G-11 4-(vi) | V | — | — | — | P | Supabase 設定（Phase 02） | 未承認 |
| LEG-01 | 個人情報: 利用目的の公表 | G-16 | L | `/legal/privacy`（草案） | E（表示） | 合格（表示） | P | 法務確認 | 未承認 |
| LEG-02 | 個人情報: 同意の目的別記録・撤回履歴 | MS §24 | L/B | `consent_records` | D | 合格 | C | 撤回 UI は Phase 05 | 未承認 |
| LEG-03 | 個人情報: 漏えい報告期限の管理（3〜5日／30日／60日） | G-18 | L | 設計のみ | — | — | N | Phase 03 | 未承認 |
| LEG-04 | 外国にある第三者への提供 | G-17 | L | 評価表のみ | — | — | N | G-5 | 未承認 |
| LEG-05 | 令和8年改正法への対応 | G-19 | L | — | — | — | N | G-3 | 未承認 |
| LEG-06 | データ最小化（所得・資産・本人確認書類を取得しない） | MS §09 | L/B | 申請スキーマ | U（禁止項目名の検査） | 合格 | C | — | 未承認 |
| LEG-07 | 特商法の表記・最終確認画面 | MS §30, G-30 | L | 表記ページ（草案） | E（表示） | 合格（表示） | P | 最終確認画面は Phase 04 | 未承認 |
| LEG-08 | 動物取扱業の登録情報の表示・管理 | MS §31, G-29 | L | 会社概要に「未登録」と表示 | E（表示） | 合格 | P | 登録後に掲載し管理機能を作る | 未承認 |
| LEG-09 | 虚偽表示の防止（未完成の施設、イメージ表記、認証未取得） | MS §05, §30 | L | `ImagePlaceholder`、注記 | E「images are labelled」 | 合格 | C | — | 未承認 |
| LEG-10 | 外部送信の説明 | MS §07, §30 | L | `/legal/external-transmission` | E（表示） | 合格 | C | 該当性の法務確認 | 未承認 |
| QA-01 | エラーメッセージの明確さ・誤入力防止 | AS §10, G-05 4.2.3 | G | フォーム部品 | E（要約へのフォーカス・項目関連付け・値保持） | 合格 | C | — | 未承認 |
| QA-02 | キーボード操作・フォーカス表示 | AS §10 | V | スキップリンク、`:focus-visible`、Radix Dialog | E（axe）、M | 合格（自動） | P | 人による試験 | 未承認 |
| QA-03 | 画像の代替テキスト | AS §10 | V | `ImagePlaceholder`（role=img と aria-label、装飾は aria-hidden） | E axe | 合格 | C | — | 未承認 |
| QA-04 | コンテンツの更新履歴・ポリシーの最新性 | AS §10, G-09 16.2 | G | 規約ページに最終更新日 | E（表示） | 部分 | P | 全ページの更新履歴 | 未承認 |
| QA-05 | 予約・契約内容の最終確認画面 | AS §10 | L/G | — | — | — | N | Phase 02・04 | 未承認 |
| QA-06 | アクセシビリティ方針の公表 | G-09 7.3 | G | — | — | — | N | G-9 | 未承認 |
| OPS-01 | 定期運用（日・週・月・四半期・半年・年） | AS §11, G-12 | V | MAINTENANCE_SCHEDULE | — | 未運用 | N | 運用体制 | 未承認 |
| OPS-02 | バックアップ・復旧訓練 | MS §26, AS §11 | V | BACKUP_POLICY | — | 未実施 | N | インフラ契約 | 未承認 |
| OPS-03 | 環境の分離（LOCAL / DEV / STG / PROD） | AS §08 | V | `APP_ENV` | E（robots・プロトタイプの挙動） | 部分 | P | インフラ構築 | 未承認 |
| OPS-04 | 本番変更の承認・ロールバック | AS §08, §12 | V | CHANGE_MANAGEMENT、RELEASE_APPROVAL | — | 未運用 | P | ブランチ保護（G-7） | 未承認 |
| OPS-05 | 本番公開審査（自己評価のみで承認しない） | AS §12 | B | RELEASE_APPROVAL | — | — | P | — | 未承認 |
| OPS-06 | 本番データを外部 AI・開発環境に入れない | MS §29, AS §07 | B | CLAUDE.md、規程 | — | — | P | 社内規程 | 未承認 |
| OPS-07 | 独自ドメインの管理（更新期限・DNS） | G-08 3.1（参考） | V | — | — | — | N | ドメイン未取得 | 未承認 |
