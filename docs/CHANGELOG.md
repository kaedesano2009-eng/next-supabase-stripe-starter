# CHANGELOG

## [0.3.0] — 2026-11-28 — 上位基準（ENTERPRISE DEVELOPMENT & SECURITY STANDARD）の適用

### Added
- MASTER_SPECIFICATION を統合版（第 I 部 上位基準／第 II 部 事業仕様／第 III 部 公的ガイドライン）に再構成し、矛盾点と解決を記載
- コンテンツ管理の基盤（`content_items`・`content_revisions`・`published_content`・`cms_*` 関数、ロール CONTENT_EDITOR / CONTENT_APPROVER、重要種別の四つの目、公開予約、変更履歴、監査ログ）
- お知らせ・FAQ を CMS の公開コンテンツから読み込む（未接続時は初期コンテンツ）
- DB テスト 24 項目（CMS）、監査ログ改ざん後の復元の確認
- 統合文書: BUSINESS_RULES、SECURITY_AND_PRIVACY、COMPLIANCE_CHECKLIST、TEST_REPORT

### Changed
- 文書を第 I 部 §33 の構成に集約（D-020）。OPERATIONS_MANUAL・BACKUP_AND_RECOVERY・INCIDENT_RESPONSE・ARCHITECTURE・DATABASE_SCHEMA・ROADMAP を更新
- フェーズを Phase 01〜05 に再編。非機能目標を初期と事業拡大後の 2 段階に
- 状態の分類を VERIFIED / PARTIAL / NOT_IMPLEMENTED / NOT_APPLICABLE / NOT_VERIFIED に統一

### Fixed
- CMS の状態保護をセッション変数から実行ロールの判定に変更（自身の実装の欠陥をレビューで発見。D-024）

### Removed
- 重複する旧文書（Git 履歴に保存）


## [0.2.0] — 2026-11-28 — 追加仕様（公的ガイドライン準拠）の適用とギャップ分析

### Added
- 追加マスター仕様書（docs/ADDITIONAL_MASTER_SPECIFICATION.md）
- docs/governance/（10 文書）、docs/security/（11 文書）、docs/operations/（7 文書）、docs/quality/（6 文書）
- 公的資料の台帳: デジタル庁・IPA・個人情報保護委員会の公式ページとチェックリスト原本を取得し、版・日付を記録（経済産業省はサイト側が取得を拒否したため未確認）
- ギャップ分析（171 行、COMPLIANT / PARTIALLY / NON / N/A / NOT_VERIFIED）と優先順位付きの対応計画
- E2E: CSRF（外部 Origin の Server Action を拒否）、XSS ペイロードのエスケープ、トラバーサル風の URL、charset
- `npm run sbom`（CycloneDX）と CI での SBOM 保存

### Changed
- 本文の和文 Web フォントを廃止し、端末搭載フォントへ変更（ラボ LCP 2.6〜3.5 秒 → 1.9〜2.1 秒、D-017）
- ヒーロー見出しのフェードインアニメーションを削除（LCP 要素の描画を遅らせないため）


## [0.1.0] — 2026-11-28 — Phase 01

### Added
- マスター仕様書の保存（docs/MASTER_SPECIFICATION.md）と設計文書一式（docs/）
- 公式ウェブサイト（日本語・英語）: トップ（13 セクション）、ブランド、ウェルビーイング、施設 2、サービス 6、安全管理、スタッフ、プラン比較、入会案内、入会申請、施設見学予約、コンシェルジュ相談、お知らせ、FAQ、お問い合わせ、採用、会社概要、ログイン、規約・ポリシー 6（草案）
- デザインシステム（CSS 変数のブランドトークン、自己ホストフォント、SVG イメージ表現、動き軽減対応）
- 公開フォーム（サーバー側検証、レート制限、ハニーポット、同意の分離記録）
- 会員ログイン（Supabase Auth、試行回数制限、安全なリダイレクト、MFA 誘導）と会員領域の多層ガード
- 会員ダッシュボードのプロトタイプ（架空データ、本番無効）
- 利用回数台帳・利用権限判定・キャンセル判定ロジック、整数円の金額ユーティリティ、Asia/Tokyo 日付ユーティリティ
- Supabase マイグレーション（ロール、世帯、施設、プラン版管理、申請、問い合わせ、同意、監査ログ（ハッシュチェーン）、RLS）
- テスト: Vitest、DB/RLS テスト、Playwright E2E（PC・iPhone）、axe アクセシビリティ検査
- CI（GitHub Actions）、Dependabot、gitleaks
- セキュリティヘッダー、nonce 付き CSP、noindex 制御、sitemap / robots

### Changed
- Next.js 15 → 16、React 19.0 → 19.3、zod 3 → 4、ESLint フラット設定へ移行
- 依存関係の整理（未使用の Stripe・Resend・react-email・analytics 等を削除。Stripe は Phase 04 で再導入予定）

### Moved
- 元のスターターテンプレート一式を `legacy/starter/` へ移動（削除なし、D-001）
