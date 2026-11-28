# COMPLIANCE_MATRIX — ギャップ分析（公的ガイドライン × 既存実装）

評価日: 2026-11-28 ／ 対象: main（Phase 01 マージ済み）＋本ブランチ ／ 評価者: 開発チーム（AI 支援・**自己評価**）

判定基準（追加仕様 §14）
- **COMPLIANT**: 検証済みの対応（実装ファイルと、テストまたは実測の根拠がある）
- **PARTIALLY_COMPLIANT**: 一部対応
- **NON_COMPLIANT**: 未対応
- **NOT_APPLICABLE**: 適用対象外（理由を記載）
- **NOT_VERIFIED**: 未検証（実装・方針はあるが、確認できていない／資料を未精読）

政府機関向けの資料（区分 GOV）は民間への義務ではない。参考として、項目ごとに適用可否を判断した。

## 0. サマリー
評価は「行」単位（1 行に複数のチェック項目番号をまとめた場合がある）。件数は本書の各表から集計した。

| 領域 | 評価行 | C | P | N | N/A | NV |
|---|---|---|---|---|---|---|
| IPA セキュリティ実装（§1） | 30 | 17 | 3 | 1 | 5 | 4 |
| IPA 運用 20ヶ条（§2） | 12 | 2 | 6 | 1 | 1 | 2 |
| DS-680.1 ウェブサイト（§3） | 28 | 9 | 10 | 4 | 5 | 0 |
| DS-680.2 ウェブコンテンツ（§4） | 31 | 6 | 9 | 4 | 12 | 0 |
| DS-670.1 ユーザビリティ（§5） | 25 | 6 | 11 | 6 | 2 | 0 |
| 個人情報保護（§6） | 15 | 2 | 6 | 6 | 0 | 1 |
| 非機能要件（§7） | 11 | 2 | 2 | 3 | 0 | 4 |
| SSDLC（§8） | 13 | 6 | 4 | 3 | 0 | 0 |
| 環境分離・変更管理（§9） | 6 | 1 | 2 | 3 | 0 | 0 |
| **合計** | **171** | **51** | **53** | **31** | **25** | **11** |

詳細は各節に記載。**重大・高の未対応項目は §10 で優先順位を付け、ROADMAP に組み込んだ。**

## 1. IPA「安全なウェブサイトの作り方」セキュリティ実装チェックリスト
→ docs/security/IPA_SECURITY_CHECKLIST.md §1（全 30 行の判定と根拠）

## 2. IPA「運用管理に向けての20ヶ条」
→ docs/security/IPA_SECURITY_CHECKLIST.md §2。サーバ OS・ネットワーク機器の項目（9,10,13,15,16,18）は PaaS 利用のため事業者の責任範囲で NOT_APPLICABLE とした。管理アカウントとログは当社側の運用として残る。

## 3. DS-680.1 ウェブサイトガイドライン（遵守状況チェックリスト 2025年10月版の項目番号）
| No | 観点 | 判定 | 根拠／理由 |
|---|---|---|---|
| 1.1 | 適用対象の把握 | COMPLIANT | ルート登録（`src/config/routes.ts`）で公開サイトの範囲を一元管理 |
| 3.1, 3.1a, 3.1b | go ドメイン管理 | NOT_APPLICABLE | 府省のドメイン管理規定。※独自ドメインの管理（更新期限・DNSSEC 等）は OPS-07 として採用 |
| 3.2 | サイトの集約 | COMPLIANT | 単一サイト・単一コードベース（ARCHITECTURE D-007） |
| 3.3 | 不要サイトの廃止 | PARTIALLY_COMPLIANT | プロトタイプは本番で無効。定期的な自己点検は未運用（MAINTENANCE_SCHEDULE） |
| 3.4 | 標準適合・移植性 | COMPLIANT | HTML/CSS 標準。Next.js と PostgreSQL のため移植可能（D-003） |
| 3.4a | 緊急時の可用性（アクセス集中） | NON_COMPLIANT | 負荷テストと災害時の告知手段が未整備（Phase 06） |
| 3.5 | 外部リンクの告知方針 | NOT_APPLICABLE | 現在、外部サイトへのリンクなし。設置時に方針を定める |
| 3.6 | 重複コンテンツ管理 | COMPLIANT | 本文は `src/content` に一元化 |
| 3.7 | 各国プライバシー法制 | PARTIALLY_COMPLIANT | 日本法を前提。英語版の利用者（EU 居住者等）への GDPR 適用可否は未評価（R-09） |
| 4 | サイト・機能の命名 | NOT_APPLICABLE | 府省サイトの命名規則 |
| 5 | 情報セキュリティポリシーに基づく対策 | PARTIALLY_COMPLIANT | SECURITY_POLICY と本書群。社内規程は未制定 |
| 5.1 | 通信暗号化・証明書・鍵管理 | PARTIALLY_COMPLIANT | HSTS・CSP は実装済み（E2E）。本番 TLS は未構築 |
| 5.1a | 非 go ドメインの真正性 | NOT_APPLICABLE | 府省向け |
| 5.2 | 保存データの暗号化・鍵・アクセス管理 | PARTIALLY_COMPLIANT | RLS は実装済み（DB テスト）。保存時の暗号化は Supabase 側（未契約のため NV）。列暗号化は Phase 02 |
| 5.3 | Cookie の把握・管理 | COMPLIANT | 外部送信ページ（`/legal/external-transmission`）で認証 Cookie のみと明示。解析タグなし（D-011） |
| 6.1 | 普及端末・ブラウザへの対応 | PARTIALLY_COMPLIANT | E2E は Chromium（PC・iPhone エミュレーション）のみ。WebKit と実機は未検証 |
| 6.2 | ブラウザ・ライブラリの脆弱性監視 | PARTIALLY_COMPLIANT | Dependabot と npm audit は CI に組み込み済み。運用担当の週次確認は未運用 |
| 6.3 | サポート終了技術の把握 | COMPLIANT | Next 16 / React 19 / Node 22 系（DECISIONS D-002）。依存の監視は Dependabot |
| 7.1 | CSS/JS が使えない利用者への配慮 | PARTIALLY_COMPLIANT | 本文は SSR のため JS なしでも閲覧可。フォーム送信は JS 必須（Server Actions の段階的強化は未検証） |
| 7.2 | 標準技術の適切なマークアップ | COMPLIANT | axe で重大な違反 0（E2E 16 ケース） |
| 7.3 | 第三者 JS フレームワークの把握 | COMPLIANT | `package.json` で最小限の依存。SBOM を生成（`npm run sbom`） |
| 8.1 | レスポンシブデザイン | COMPLIANT | 全公開ページを PC 1440px と iPhone で横スクロールなしと確認（E2E） |
| 8.2, 8.2a | デジタル庁デザインシステムの採用 | NOT_APPLICABLE | 府省の国民向けサービスが対象。本事業は独自ブランドを維持し、考え方のみ参考（追加仕様 §10） |
| 9.1, 9.2 | 利用ニーズの特定・見直し | PARTIALLY_COMPLIANT | ターゲットは仕様 §03 で定義済み。利用者調査は未実施 |
| 10 | 定期的な品質評価（アクセシビリティ、ポリシーの最新性等） | NON_COMPLIANT | 評価周期は MAINTENANCE_SCHEDULE で定義したが、未運用 |
| 10.2, 10.2a | KPI とユーザビリティ評価 | NON_COMPLIANT | サイト KPI が未定義（USER_ACCEPTANCE_TEST、Phase 06） |
| 10.3 | アクセス解析の適正実施 | NON_COMPLIANT | 意図的に未導入（外部送信規律への配慮）。導入するなら同意設計の後に行う |
| 11, 11a, 11b | 自己点検の定期実施・周知・最新版確認 | PARTIALLY_COMPLIANT | 本書が初回の自己点検。四半期の更新ルールは台帳 §4 |


## 4. DS-680.2 ウェブコンテンツガイドライン
| No | 観点 | 判定 | 根拠／理由 |
|---|---|---|---|
| 1.1 | 適用対象 | COMPLIANT | 同上 |
| 3.1〜3.3 | 行政活動・法定公表・社会的有効活用情報 | NOT_APPLICABLE | 行政機関向け。※民間の法定表示（特商法・動物取扱業の標識・プライバシーポリシー）は 3.2 の趣旨に沿い対応（LEG 系） |
| 3.4 | 公開すべきでない情報の判定基準 | PARTIALLY_COMPLIANT | DATA_CLASSIFICATION を新設。公開承認のプロセスは CONTENT_GOVERNANCE に定めたが未運用 |
| 4.1, 4.1a | 多様なアクセス手段・公開当初からのアクセシビリティ | PARTIALLY_COMPLIANT | ウェブ・日英対応。axe を CI で自動実行。人による試験は未実施 |
| 4.1b | 合理的配慮の周知 | NON_COMPLIANT | 問い合わせ窓口での合理的配慮の受付方針を未公表 |
| 5.1 | 意見・要望の受付欄 | COMPLIANT | `/contact`（E2E で送信を確認） |
| 5.2 | 回答集（FAQ） | PARTIALLY_COMPLIANT | `/faq` あり。定期見直しの体制は未運用 |
| 5.3 | ソーシャルメディア | NOT_APPLICABLE | 現在アカウントなし |
| 5.4 | 府省間連携 | NOT_APPLICABLE | 行政向け |
| 6 | 公共データ利用規約 | NOT_APPLICABLE | 行政データ向け |
| 7 | 情報の所在・管理運営方針の明示 | PARTIALLY_COMPLIANT | 運営者情報は「未定」と明示（会社概要）。サイトポリシーは未作成 |
| 7.1, 7.1a | コピーライトポリシー | NON_COMPLIANT | 未作成（写真の二次利用条件を含めて Phase 03） |
| 7.2 | ソーシャルメディアポリシー | NOT_APPLICABLE | アカウント開設時に作成 |
| 7.3, 7.3a | **ウェブアクセシビリティ方針と試験結果の公表** | NON_COMPLIANT | 方針ページが未作成。**優先度 高**（G-1） |
| 8, 8.1 | 利用者視点・利用者別メニュー | PARTIALLY_COMPLIANT | 入会検討者向けの導線（申請・見学・相談）あり。会員・スタッフ別メニューは各フェーズで整備 |
| 8.2 | こども向けイベント | NOT_APPLICABLE | |
| 9.1, 9.1a | 文章表現の基準 | PARTIALLY_COMPLIANT | CONTENT_GOVERNANCE に表記基準を新設 |
| 9.2 | プレインランゲージ（法律用語の言い換え） | PARTIALLY_COMPLIANT | 規約草案は平易化が未了（法務確認と同時に実施） |
| 9.3 | インクルーシブランゲージ | PARTIALLY_COMPLIANT | 表記基準に追加。点検は未実施 |
| 9.4 | やさしい日本語 | NOT_APPLICABLE | 主対象は富裕層顧客と英語話者。必要性は利用者調査後に判断 |
| 9.5 | 図・表・写真の活用 | COMPLIANT | イメージ表現と表を使用し、「イメージ」と明示（E2E） |
| 9.6 | 装飾のアクセシビリティ | COMPLIANT | コントラスト比のユニットテスト、`gold-ink` トークン |
| 9.7 | 国名・地名表記 | NOT_APPLICABLE | |
| 9.8 | 表現基準の見直し | NON_COMPLIANT | 見直し周期は定義したが、未運用 |
| 10 | 多言語対応 | COMPLIANT | 日英の全ページ、辞書キーの一致テスト |
| 11 | 生成 AI 利用時の信頼性 | PARTIALLY_COMPLIANT | 方針（AI 生成レポートはスタッフ承認後に公開）は定義済み。機能は Phase 05 |
| 12.1, 12.2, 13, 14, 14.1, 15, 15.1, 19 | 本省サイト・オープンデータ・e-Gov・無償提供 | NOT_APPLICABLE | 行政向け |
| 16.1, 16.2 | データ品質・最新性 | PARTIALLY_COMPLIANT | 最終更新日を規約ページに表示。全ページの更新履歴は未整備 |
| 16.3 | 無効になった情報の明示 | NOT_APPLICABLE | 現時点で該当なし |
| 17.1, 17.2 | コンテンツのライフサイクル | NOT_APPLICABLE | 府省のアーカイブ規定。※民間向けに CONTENT_GOVERNANCE で保持方針を定めた |
| 18 | 記録管理 | COMPLIANT | Git 履歴と監査ログ（コンテンツはコードとしてバージョン管理） |
| 20, 20a, 20b | 監査・最新版確認・周知 | NOT_APPLICABLE（20a）／PARTIALLY（20, 20b） | |

## 5. DS-670.1 ユーザビリティガイドライン
| No | 観点 | 判定 | 根拠／理由 |
|---|---|---|---|
| 3.1 | 利用者属性・目的の反映 | COMPLIANT | 仕様 §03 のターゲットを導線に反映（申請・見学・相談・FAQ） |
| 3.1.1 | ユーザビリティテスト・ヒューリスティック評価の計画 | PARTIALLY_COMPLIANT | USER_ACCEPTANCE_TEST に計画を作成。未実施 |
| 3.1.2 | 多言語・補助の要求 | COMPLIANT | 日英対応 |
| 3.2, 3.2.1, 3.2.4 | 配慮すべき利用者の把握 | PARTIALLY_COMPLIANT | ACCESSIBILITY_CHECKLIST で想定（高齢者・視覚障害・運動障害）。調査は未実施 |
| 3.2.2 | 支援機器への対応 | PARTIALLY_COMPLIANT | ランドマーク・ラベル・ARIA の自動検査は合格。スクリーンリーダー実機試験は未実施 |
| 3.2.3 | 感覚モダリティ | PARTIALLY_COMPLIANT | 色だけに依存しない表示（必須／任意を文字で表示）。音声・動画は未使用 |
| 3.3, 3.3.1, 3.3.2 | 実態調査 | NON_COMPLIANT | 顧客調査は事業側の未実施事項 |
| 3.3.3 | 家族等の代理・複数人の同意 | PARTIALLY_COMPLIANT | 家族アカウントを個別 ID で設計（Phase 05） |
| 3.3.4 | 手続中の状況変化 | NON_COMPLIANT | 申請中の連絡先変更手段が未設計 |
| 3.3.5 | 災害等の影響 | PARTIALLY_COMPLIANT | INCIDENT_RESPONSE・BCP で想定。システム上の告知機能は Phase 05 |
| 3.3.6 | 保守・障害時の影響 | PARTIALLY_COMPLIANT | DR 計画は作成済み。メンテナンス告知の手段は未整備 |
| 3.3.7 | 窓口のアクセシビリティ | NOT_APPLICABLE | 実店舗の設備は施設設計で検討（システム外） |
| 3.4.1 | 利用品質目標（有効性・効率性・満足度） | NON_COMPLIANT | 未設定（SERVICE_LEVEL_OBJECTIVES に追加予定） |
| 3.4.2 | 利用者要求とシステム要件の対応 | COMPLIANT | REQUIREMENTS_TRACEABILITY |
| 3.4.3 | プロトタイプ作成と評価 | PARTIALLY_COMPLIANT | ダッシュボードの試作あり。関係者による模擬操作の評価は未実施 |
| 3.4.4 | アクセシビリティ設計の評価 | PARTIALLY_COMPLIANT | 自動試験のみ |
| 4.1.1, 4.1.2 | 使用エラーの重大脅威の特定・管理 | PARTIALLY_COMPLIANT | RISK_REGISTER に誤申請・誤予約・個人情報の誤送信を登録 |
| 4.2.1 | フェイルセーフ | COMPLIANT | 保存先がない本番では受付を偽装しない（fail closed）。福祉上の中止は常に返還（ユニットテスト） |
| 4.2.2 | フールプルーフ | PARTIALLY_COMPLIANT | 過去日を選べない（min 属性とサーバー検証）。予約の最終確認画面は Phase 02 |
| 4.2.3 | バリデーションの確実な実施 | COMPLIANT | サーバー・クライアント双方で検証。エラーを項目に関連付け、要約にフォーカス、値を保持（E2E） |
| 4.2.4 | 教育訓練・手順書 | NON_COMPLIANT | スタッフ向けマニュアルは Phase 06 |
| 5.1.1 | 運用中の定量評価 | NON_COMPLIANT | 計測手段が未導入 |
| 5.1.2 | 未利用者の把握 | NOT_APPLICABLE | 開業前 |
| 5.2.1〜5.2.3 | 使用エラーインシデントの調査・管理・報告 | NON_COMPLIANT（5.2.1, 5.2.2）／NOT_APPLICABLE（5.2.3: デジタル庁への報告は府省向け） | incident_reports は Phase 03 |
| 5.3.1 | フィードバックフォーム | COMPLIANT | `/contact` |

## 6. 個人情報保護（通則ガイドライン「講ずべき安全管理措置」の区分）
| 項目 | 実現手段 | 判定 | 根拠 |
|---|---|---|---|
| 基本方針の策定 | 規程 | PARTIALLY_COMPLIANT | プライバシーポリシー草案（法務確認前） |
| 取扱規程の整備 | 規程 | NON_COMPLIANT | 社内規程は未制定 |
| 組織的: 責任者・体制 | 規程＋システム | PARTIALLY_COMPLIANT | `system_settings.privacy.officer_user_id`（未選任） |
| 組織的: 取扱状況の確認（台帳） | 規程 | PARTIALLY_COMPLIANT | INFORMATION_ASSET_REGISTER（初版） |
| 組織的: 漏えい等の報告体制 | 規程＋システム | PARTIALLY_COMPLIANT | 期限（3〜5日・30日・60日）は公式ページで確認済み。管理機能は Phase 03 |
| 人的: 教育・誓約 | 規程 | NON_COMPLIANT | STAFF_SECURITY_TRAINING（計画のみ） |
| 物理的: 取扱区域・機器・書類 | 規程 | NON_COMPLIANT | 施設未開業。紙の緊急手順書の管理方法のみ定義 |
| 技術的: アクセス制御 | システム | COMPLIANT | RLS と最小権限（DB テスト） |
| 技術的: アクセス者の識別・認証 | システム | PARTIALLY_COMPLIANT | 個人 ID 必須。MFA は未実装 |
| 技術的: 不正アクセス防止 | システム | PARTIALLY_COMPLIANT | CSP・CSRF・試行回数制限。WAF は未設定 |
| 技術的: 漏えい防止（暗号化等） | システム | NOT_VERIFIED | 通信と保存の暗号化はインフラ契約後に確認 |
| 外的環境の把握（外国でのデータ取扱い） | 規程＋契約 | NON_COMPLIANT | クラウド事業者の評価表は CLOUD_SECURITY_POLICY に作成。外国にある第三者ガイドライン（令和7年12月一部改正）に基づく判断は未了 |
| 同意・目的外利用の制限 | システム | COMPLIANT | 同意を目的別に記録（追記専用、DB テスト） |
| 開示等請求への対応 | 規程＋システム | NON_COMPLIANT | privacy_requests は Phase 03 |
| 令和8年改正法への対応 | 規程＋システム | NON_COMPLIANT | 改正内容が未精読（R-01） |

## 7. 非機能要件 → NON_FUNCTIONAL_REQUIREMENTS.md
| ID | 目標 | 判定 | 根拠 |
|---|---|---|---|
| NFR-01 | 月間稼働率 99.95% | NON_COMPLIANT（現構成では契約上達成不可） | Supabase の SLA は Enterprise でも 99.9%（公式 SLA ページ） |
| NFR-02 | RPO 15 分 | NOT_VERIFIED（達成可能見込み） | Supabase PITR の最悪 RPO は 2 分（公式ドキュメント）。未契約 |
| NFR-03 | RTO 2 時間 | NOT_VERIFIED | 復旧時間の保証はない。復旧訓練での実測が必要 |
| NFR-04 | 24 時間 365 日の監視 | NON_COMPLIANT | 監視サービスは未選定 |
| NFR-05 | LCP p75 2.5 秒以内 | PARTIALLY_COMPLIANT | ラボ測定（モバイル相当の回線・CPU 制限）で 1.9〜2.1 秒（2026-11-28、本ブランチで改善）。実利用者の p75 は計測手段がない |
| NFR-06 | JIS X 8341-3 AA / WCAG 2.2 AA | PARTIALLY_COMPLIANT | axe（WCAG 2.2 AA タグ）で重大な違反 0。人による試験は未実施のため準拠宣言は不可 |
| NFR-07 | TLS 1.3 優先・1.2 以上 | NOT_VERIFIED | ホスティングの既定値。本番で検査が必要 |
| NFR-08 | 保存データの暗号化 | NOT_VERIFIED | 同上 |
| NFR-09 | 従業員・管理者の MFA 必須 | NON_COMPLIANT | Phase 02 |
| NFR-10 | CLS 等の表示安定性 | COMPLIANT | ラボ CLS 0〜0.017 |
| NFR-11 | 横スクロールなし（モバイル対応） | COMPLIANT | E2E |

## 8. SSDLC（追加仕様 §05）→ SECURE_DEVELOPMENT_POLICY.md
| 活動 | 判定 | 根拠 |
|---|---|---|
| 脅威モデリング | COMPLIANT | THREAT_MODEL.md（STRIDE 20 項目） |
| セキュリティ要件定義 | COMPLIANT | SECURITY_POLICY、REQUIREMENTS_TRACEABILITY（SEC-*） |
| セキュアコーディング | PARTIALLY_COMPLIANT | 規約は CLAUDE.md と DEVELOPMENT_STANDARD。ESLint にセキュリティ専用ルールは未導入 |
| コードレビュー | PARTIALLY_COMPLIANT | PR テンプレートあり。人によるレビュー体制がない（1 名運用） |
| SAST | NON_COMPLIANT | CodeQL 等は未導入（無料／有償の条件はリポジトリの公開設定による。要確認） |
| DAST | NON_COMPLIANT | ZAP 等は未導入（Phase 02 でステージングに対して実施） |
| SCA（依存関係の脆弱性検査） | COMPLIANT | `npm audit`（CI）、Dependabot。2026-11-28 時点で 0 件 |
| シークレットスキャン | COMPLIANT | gitleaks（CI） |
| SBOM 生成 | COMPLIANT | `npm run sbom`（CycloneDX、npm 標準機能）を追加し、CI で成果物化 |
| 認証・認可テスト | PARTIALLY_COMPLIANT | 未認証時のガード（E2E）と RLS（DB）。実ログインは未検証 |
| DB アクセス制御テスト | COMPLIANT | DB テスト 41 項目 |
| API セキュリティテスト | PARTIALLY_COMPLIANT | Server Action の CSRF・入力検証・RPC 権限は確認済み。公開 API なし |
| 外部セキュリティ診断 | NON_COMPLIANT | 本番前に必須（費用の承認が必要） |
| 重大・高リスクの未解決脆弱性 | — | 現時点で既知のものはない（外部診断で再確認） |

## 9. 環境分離・変更管理（追加仕様 §08）
| 項目 | 判定 | 根拠 |
|---|---|---|
| LOCAL / DEVELOPMENT / STAGING / PRODUCTION の分離 | PARTIALLY_COMPLIANT | `APP_ENV` で挙動を分離（robots・プロトタイプ・仮データ）。環境ごとのインフラは未構築 |
| 認証情報・DB・ストレージ・キーの分離 | NON_COMPLIANT | Supabase プロジェクトが未作成 |
| 本番管理者アクセスの制限 | NON_COMPLIANT | 未構築 |
| 本番変更の承認・履歴・ロールバック計画 | PARTIALLY_COMPLIANT | CHANGE_MANAGEMENT・RELEASE_APPROVAL を定義。GitHub の main 保護ルールは未設定 |
| main ブランチ保護 | NON_COMPLIANT | 設定されていない（PR #1 はレビューなしでマージ可能だった）。リポジトリ設定はオーナーが行う |
| 自動テスト・CI | COMPLIANT | `.github/workflows/ci.yml` |

## 10. 優先順位付きギャップ一覧（開発計画に反映）
重大度: **Critical**（本番公開不可・法的リスク）／**High**／**Medium**／**Low**

| ID | ギャップ | 重大度 | 対応 | 計画 |
|---|---|---|---|---|
| G-1 | 外部セキュリティ診断・DAST が未実施 | Critical | 本番公開の必須条件 | Phase 06（DAST は Phase 02 から） |
| G-2 | MFA（従業員・管理者）が未実装 | Critical | Supabase MFA（TOTP）＋運営ルートで AAL2 を強制 | Phase 02 |
| G-3 | 令和8年改正個人情報保護法の影響が未評価 | Critical | 条文の精読と専門家確認 | Phase 02 開始前 |
| G-4 | 稼働率 99.95% が現構成では契約上達成不可 | High | 目標の承認、または構成変更（NFR 文書の選択肢） | オーナー判断 |
| G-5 | クラウド事業者の外国移転評価・DPA が未了 | High | CLOUD_SECURITY_POLICY の評価表を完成 | インフラ契約前 |
| G-6 | 共有レート制限・WAF がない | High | WAF の導入と DB/KV 方式のレート制限 | Phase 02（実装）／Phase 06（WAF） |
| G-7 | main ブランチ保護・本番承認フローがない | High | ブランチ保護と GitHub Environments の承認者設定 | オーナー操作（手順は CHANGE_MANAGEMENT） |
| G-8 | 社内規程（取扱規程・教育・誓約）がない | High | IPA 中小企業ガイドライン第4.0版に基づき制定 | 開業準備（事業側） |
| G-9 | アクセシビリティ方針の公表・人による試験 | Medium | 方針ページの追加、JIS X 8341-3 の試験 | Phase 03（試験は Phase 06） |
| G-10 | SAST がない | Medium | CodeQL（費用条件を確認）または Semgrep OSS | Phase 02 |
| G-11 | 監視（24/365）・SLO がない | Medium | 外形監視、エラー監視、アラート | インフラ契約時 |
| G-12 | 利用品質目標・ユーザビリティ評価 | Medium | UAT・ヒューリスティック評価 | Phase 03〜06 |
| G-13 | コピーライト／サイトポリシーがない | Low | ページ追加 | Phase 03 |
| G-14 | WebKit・実機での検証 | Medium | Playwright WebKit プロジェクトと実機チェック | Phase 02 |
| G-15 | TRACE を 405 で拒否していない | Low | WAF／プラットフォーム設定 | Phase 06 |
