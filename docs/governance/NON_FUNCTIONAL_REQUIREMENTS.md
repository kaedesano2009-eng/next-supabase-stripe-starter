# NON_FUNCTIONAL_REQUIREMENTS — 非機能要件

最終更新: 2026-11-28 ／ 項目体系は IPA「非機能要求グレード2018」の大項目（可用性・性能拡張性・運用保守性・移行性・セキュリティ・システム環境/エコロジー）を参考にした。グレード表の詳細は未取得（G-15）。

## 1. 目標値と現状
| ID | 項目 | 旧仕様（MS §26） | 追加仕様の暫定値（AS §03） | 現状 | 判定 |
|---|---|---|---|---|---|
| NFR-01 | 月間稼働率 | —（記載なし） | 99.95% 以上 | 本番未構築 | NON_COMPLIANT（§2） |
| NFR-02 | RPO | 1 時間以内 | **15 分以内** | 本番未構築 | NOT_VERIFIED（PITR で達成見込み） |
| NFR-03 | RTO | 4 時間以内 | **2 時間以内** | 本番未構築 | NOT_VERIFIED（実測が必要） |
| NFR-04 | 監視 | 稼働監視 | 24 時間 365 日の自動監視 | `/api/health` のみ | NON_COMPLIANT |
| NFR-05 | LCP | — | p75 2.5 秒以内 | ラボ 1.9〜2.1 秒 | PARTIALLY（実利用者データがない） |
| NFR-06 | アクセシビリティ | WCAG 2.2 AA 目標 | JIS X 8341-3:2016 AA ＋ WCAG 2.2 AA | 自動試験で重大な違反 0 | PARTIALLY |
| NFR-07 | TLS | 1.2 以上・1.3 優先 | 同左 | HSTS は実装済み | NOT_VERIFIED |
| NFR-08 | 保存データの暗号化 | 必須 | 適切な暗号化 | — | NOT_VERIFIED |
| NFR-09 | MFA | 従業員・管理者は必須 | 同左 | 未実装 | NON_COMPLIANT |

**旧仕様との差異（承認が必要）**: RPO 1h→15min、RTO 4h→2h、稼働率 99.95% を新設。正式決定前にオーナーの承認を得る（D-019）。

## 2. 稼働率 99.95% の実現性（2026-11-28 の公開情報）
| 構成要素 | 公表 SLA | 出典 |
|---|---|---|
| Supabase | **Enterprise 契約でのみ 99.9%**（各製品）。Pro・Team には SLA なし | https://supabase.com/docs/guides/platform/sla 、https://supabase.com/support-policy |
| Vercel | **Enterprise で 99.99%**。Pro の SLA は公式に明記なし（未確認） | https://vercel.com/legal/sla |

- 直列構成の可用性は概ね各要素の積になる: 99.99% × 99.9% ≒ **99.89%** となり、**99.95% を契約上保証できない**。
- 99.95% は月あたりの停止許容が約 22 分。99.9% は約 43 分。

### 選択肢（オーナーの判断事項）
| 案 | 内容 | 稼働率（保証） | 費用感（**概算、要見積**） | 技術的制約 |
|---|---|---|---|---|
| A | 目標を 99.9% に改める（Supabase Enterprise と Vercel Enterprise） | 99.9% 程度（DB 側の SLA に依存） | 両社とも Enterprise は個別見積（公開価格なし） | 開業規模に対して費用が過大になるおそれ |
| B | Supabase Pro と Vercel Pro のまま、SLA なしの**努力目標**として 99.95% を掲げる | 保証なし | Supabase Pro $25/月〜（PITR 込みで $125/月〜）＋ Vercel Pro $20/人/月〜 | 障害時の補償なし。監視と迅速な切り戻しで補う |
| C | AWS 東京リージョンへ移行（Aurora PostgreSQL のマルチ AZ、マルチ AZ のコンテナ／Lambda、CloudFront、WAF） | 構成次第で 99.95% 以上を設計可能（各サービス SLA の確認が必要） | 月額数万〜十数万円規模の見込み（要見積）＋構築・運用の人件費 | Supabase Auth と Storage の置き換えが必要（Cognito 等）。運用負荷が増える |

**推奨**: 開業初期は案 B。稼働率は「努力目標 99.95%／保証なし」と明記し、予約・ケアの業務は紙のオフライン手順で継続できるようにする。会員数が増えた段階で案 C を再評価する。**いずれも費用が発生するため承認が必要。**

## 3. RPO / RTO の実現性
| 項目 | 方式 | 見込み | 出典・根拠 |
|---|---|---|---|
| RPO 15 分 | Supabase PITR（WAL を 2 分間隔でバックアップ） | **最悪 2 分**（低負荷時は延びる場合あり）→ 達成見込み | https://supabase.com/docs/guides/platform/backups |
| RPO（災害時の独立コピー） | 日次の暗号化ダンプを別事業者へ保存 | 24 時間 → 15 分は満たさない。広域災害時の最終手段と位置づける | BACKUP_POLICY |
| RTO 2 時間 | PITR 復旧（新規プロジェクトへの復元を推奨）＋アプリの接続先切り替え | **保証なし**。DB 容量に依存し、Supabase は復旧時間を公表していない。四半期の復旧訓練で実測する | 同上、RESTORE_TEST_REPORT |
| 費用 | PITR 7 日: 約 $100/月（14 日 $200、28 日 $400）＋ Small 以上のコンピュート | — | https://supabase.com/docs/guides/platform/manage-your-usage/point-in-time-recovery |

## 4. 性能（LCP）の測定記録
- 方法: 本番ビルド（`next start`）に対し、Playwright で Pixel 7 をエミュレーション。回線は RTT 150ms・下り 1.6Mbps、CPU は 4 倍の制限。PerformanceObserver で LCP と CLS を 3 回測り中央値を採用（Lighthouse の実行は環境の権限で許可されなかったため、同等条件の自作計測で代替）。
- 結果（2026-11-28）:

| ページ | 改善前 LCP | 改善後 LCP | CLS |
|---|---|---|---|
| /ja | 3,352 ms | **2,136 ms** | 0 |
| /ja/membership | 2,624 ms | **2,020 ms** | 0 |
| /ja/apply | 2,784 ms | **2,080 ms** | 0 |
| /en | 2,564 ms | **1,892 ms** | 0 |

- 改善内容: 和文本文の Web フォントを廃止（D-017）。描画をブロックしていた約 167KB の `@font-face` CSS を削減。
- 未達: 実利用者の **p75**（フィールドデータ）は計測手段がない。解析ツールを導入する場合は外部送信の説明と同意設計が前提（D-011）。

## 5. その他の非機能項目（非機能要求グレードの大項目別）
| 大項目 | 現状・方針 |
|---|---|
| 可用性 | §2〜3。業務継続はオフライン手順で担保（BUSINESS_CONTINUITY_PLAN） |
| 性能・拡張性 | サーバーレスで自動スケール。負荷テストは Phase 06（AS §12） |
| 運用・保守性 | CI、Dependabot、監査ログ。監視と通知は未整備 |
| 移行性 | PostgreSQL 標準と RLS のため移行可能。廃止・移行手順は SYSTEM_LIFECYCLE §16 |
| セキュリティ | SECURE_DEVELOPMENT_POLICY ほか |
| システム環境 | 東京リージョンを優先（データ所在は CLOUD_SECURITY_POLICY） |
