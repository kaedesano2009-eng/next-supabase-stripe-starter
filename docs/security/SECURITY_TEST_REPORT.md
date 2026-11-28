# SECURITY_TEST_REPORT — セキュリティテスト報告

実施日: 2026-11-28 ／ 対象: 本ブランチ（main の Phase 01 ＋追加仕様対応の修正）の本番ビルド（`APP_ENV=staging`、Supabase 未接続）／ 実施者: 開発チーム（AI 支援）
> **本報告は自己評価である。外部セキュリティ診断の代替にはならない（AS §12）。**

## 1. 実施結果
| 種類 | ツール・方法 | 結果 |
|---|---|---|
| 静的検査（品質） | ESLint（`react/no-danger` を含む）、TypeScript strict | エラー 0 |
| SAST（セキュリティ専用） | — | **未実施**（G-10） |
| SCA | `npm audit --audit-level=high` | 脆弱性 0 |
| SBOM | `npm sbom`（CycloneDX 1.5、本番依存） | 57 コンポーネント（CI の成果物として保存） |
| シークレットスキャン | gitleaks（CI） | CI で実行（本ブランチの PR で結果を確認） |
| 認可・データ分離（DB） | `npm run test:db`（PostgreSQL 16 ＋ Supabase 互換スタブ） | 41 項目合格（会員 A→B の拒否、IDOR、経理担当による健康情報参照の拒否、権限昇格の拒否、監査ログの改ざん検知、プラン版の不変性ほか） |
| 認証・アクセス制御（HTTP） | Playwright | 未認証で保護領域（6 経路＋RSC プリフェッチ）にアクセスするとログインへ転送され noindex。外部の `next` を無視 |
| CSRF | Playwright（`csrf.spec.ts`） | 外部 Origin からの Server Action を拒否。同一 Origin は受理 |
| XSS | Playwright | フォームに入れたペイロードがエスケープされ、実行されない |
| セキュリティヘッダー | Playwright | リクエストごとの CSP nonce、HSTS、XFO DENY、nosniff、Referrer-Policy、Permissions-Policy、charset、X-Powered-By なし |
| エラー時の情報漏えい | Playwright、curl | 404 と不正な Server Action は汎用メッセージのみ |
| HTTP メソッド | curl | TRACE は内容を反射しない（XST は不成立）。ただし 500 を返す（Low、V-2026-003） |
| ソースマップの公開 | ビルド成果物の確認 | 本番ビルドでソースマップは公開されない |
| 入力値の検証 | Vitest（`forms.test.ts`, `security.test.ts`） | 合格 |
| DAST | OWASP ZAP 等 | **未実施**（ステージングの構築後） |
| 外部診断 | 第三者 | **未実施**（本番前に必須） |

E2E 全体: 190 合格／2 スキップ（端末限定のテストを対象外の端末で飛ばしたもの）／失敗 0。単体 65 合格。

## 2. 発見事項
| ID | 深刻度 | 内容 | 状態 |
|---|---|---|---|
| F-01 | Low | TRACE が 405 ではなく 500 を返す（反射はしない） | オープン（WAF で対応、Phase 06） |
| F-02 | Medium（設計上の制限） | ログイン試行制限がプロセス内メモリで、サーバーレス環境では共有されない | オープン（Phase 02、D-015） |
| F-03 | Info | `style-src 'unsafe-inline'` を許容している（スクリプトは nonce で厳格に制限） | リスク受容の候補（D-009） |
| F-04 | Medium（未検証） | 実際の Supabase 認証での Cookie 属性・セッション更新・有効期限を検証していない | オープン（Phase 02） |

**重大（Critical）・高（High）の未解決の発見事項: なし**（自己評価の範囲）。

## 3. 未実施の試験（本番公開の条件）
SAST、DAST、外部診断、負荷試験、実認証基盤での認証試験、WAF の設定確認、本番 TLS の設定確認。
