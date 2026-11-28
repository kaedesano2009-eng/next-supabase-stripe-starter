# IPA_SECURITY_CHECKLIST — IPA チェックリスト適用状況

評価日: 2026-11-28 ／ 評価対象: main（Phase 01）＋本ブランチの追加修正 ／ 評価者: 開発チーム（AI 支援）※**自己評価であり、外部診断の代替ではない**

原本（2026-11-28 取得）:
- 「安全なウェブサイトの作り方 改訂第7版」セキュリティ実装 チェックリスト（Excel） https://www.ipa.go.jp/security/vuln/websecurity/ug65p900000196e2-att/000044403.xlsx
- 「安全なウェブサイトの運用管理に向けての20ヶ条」チェックリスト（Excel） https://www.ipa.go.jp/security/vuln/websecurity/ug65p900000197fc-att/000070296.xlsx

判定: **COMPLIANT**（実装＋自動テストまたは実測で確認）／**PARTIALLY_COMPLIANT**／**NON_COMPLIANT**／**NOT_APPLICABLE**／**NOT_VERIFIED**（実装はあるが、認証基盤未接続等で検証できていない）

## 1. セキュリティ実装 チェックリスト（11 種類の脆弱性）

| No | 項目 | 実施項目 | 判定 | 根拠（実装・テスト） |
|---|---|---|---|---|
| 1-(i) | SQLインジェクション | SQL はプレースホルダで組み立て | COMPLIANT | supabase-js（PostgREST）のパラメータ化と DB 関数（`supabase/migrations/…_phase01_foundation.sql`）。アプリでは SQL 文字列を組み立てない。マイグレーション内の `execute` はトリガー定義と権限付与のみで、動的 SQL はない（grep で確認） |
| 1-(ii) | 同上 | パラメータに SQL を直接指定しない | COMPLIANT | 同上 |
| 1-(iii) | 同上 | エラーメッセージをそのまま表示しない | COMPLIANT | `src/features/forms/submit.ts`（汎用エラーのみ返し、ログはエラーコードのみ）。E2E `security.spec.ts`「unknown or traversal paths return 404 without internal details」 |
| 1-(iv) | 同上 | DB アカウントに適切な権限 | COMPLIANT | 全テーブル RLS、anon の権限剥奪、公開フォーム保存は service_role 限定の関数のみ。DB テスト 41 項目（`supabase/tests/10_rls_and_integrity.sql`） |
| 2-(i)(ii) | OS コマンド・インジェクション | シェル起動機能を使わない | COMPLIANT | `src/` に child_process / exec / spawn の使用なし（grep で確認） |
| 3-(i) | パス名パラメータ／ディレクトリ・トラバーサル | パラメータでファイル名を指定しない | COMPLIANT | ページ解決は登録済みパスとの完全一致のみ（`src/content/index.ts` の `getContentPage`）。サーバーでファイルを読み込む処理はない。E2E でトラバーサル風の URL が 404 になることを確認 |
| 3-(ii)(iii) | 同上 | アクセス権限・ファイル名チェック | NOT_APPLICABLE | ファイル入出力の機能がない（アップロードは Phase 02 で再評価） |
| 4-(i) | セッション管理の不備 | 推測困難なセッション ID | NOT_VERIFIED | Supabase Auth（JWT とリフレッシュトークン）に委任。実環境が未接続のため検証していない |
| 4-(ii) | 同上 | セッション ID を URL に入れない | NOT_VERIFIED | `@supabase/ssr` の Cookie 方式を採用（設計上は満たす）。実ログインで未検証 |
| 4-(iii) | 同上 | Cookie に secure 属性 | NOT_VERIFIED | `src/lib/supabase/server.ts`・`src/proxy.ts` で `secure: true, httpOnly: true, sameSite: 'lax'` を強制。実 Cookie では未検証 |
| 4-(iv) | 同上 | ログイン成功後に新しいセッション | NOT_VERIFIED | `signInWithPassword` で新しいトークンが発行される（Supabase の仕様）。未検証 |
| 4-(v)(vi) | 同上 | 固定値にしない・有効期限に注意 | PARTIALLY_COMPLIANT | `@supabase/ssr` の既定 Cookie 有効期限は長い。アクセストークンの有効期限、リフレッシュトークンのローテーション、無操作時タイムアウトは Supabase 側の設定で Phase 02 に定める（SEC-AUTH-05） |
| 5-(i) | XSS | 出力時のエスケープ | COMPLIANT | React の自動エスケープ。`dangerouslySetInnerHTML` は JSON-LD のみで `<` をエスケープ。ESLint `react/no-danger` で検出。E2E「script payloads in form input are escaped」 |
| 5-(ii) | 同上 | URL は http(s) のみ | NOT_APPLICABLE | 利用者が入力した URL を出力する機能がない |
| 5-(iii) | 同上 | script 要素を動的生成しない | COMPLIANT | 動的に生成するのは JSON-LD（固定データ）のみ |
| 5-(iv) | 同上 | 任意サイトのスタイルシートを取り込まない | COMPLIANT | CSP の `style-src 'self' 'unsafe-inline'`（外部オリジンは不可）。ユニットテスト `security.test.ts` |
| 5-(v) | 同上 | 入力値チェック | COMPLIANT | zod によるサーバー側検証と DB の CHECK 制約。ユニットテスト `forms.test.ts` |
| 5-(vi)(vii) | 同上 | HTML 入力の構文解析・除去 | NOT_APPLICABLE | HTML 入力を受け付けない |
| 5-(viii) | 同上 | Content-Type に charset | COMPLIANT | `text/html; charset=utf-8`（E2E のヘッダー検査） |
| 5-(ix) | 同上 | HttpOnly と TRACE 無効化 | PARTIALLY_COMPLIANT | HttpOnly はコードで強制（実 Cookie は未検証）。TRACE は内容を反射せず 500 を返す（2026-11-28 に実測、XST は不成立）。405 で拒否する設定は WAF / ホスティング側で行う（Phase 06） |
| 5-(x) | 同上 | ブラウザの保護機能を有効にするヘッダー | COMPLIANT | nonce 付き CSP、`X-Content-Type-Options` ほか（E2E） |
| 6-(i) | CSRF | 正規ページからの要求のみ処理 | COMPLIANT | Server Actions の Origin 検証。E2E `csrf.spec.ts`: 外部 Origin からの再送は拒否、同一 Origin は受理 |
| 6-(ii) | 同上 | 重要操作時のメール通知 | NON_COMPLIANT | メール配信が未実装（Phase 02: パスワード変更・MFA 変更・ログイン通知） |
| 7 | HTTP ヘッダ・インジェクション | ヘッダー出力 API を使う／改行除去 | COMPLIANT | ヘッダーは Next.js の API のみで設定。リダイレクト先は `safeNextPath` で制御文字を拒否（ユニットテスト） |
| 8 | メールヘッダ・インジェクション | — | NOT_APPLICABLE | メール送信機能がない（Phase 02 で再評価） |
| 9-(i) | クリックジャッキング | X-Frame-Options | COMPLIANT | `X-Frame-Options: DENY` と `frame-ancestors 'none'`（E2E） |
| 9-(ii) | 同上 | マウスのみで重要処理を完結させない | NOT_APPLICABLE | 現時点で重要処理（決済等）がない。Phase 04 で再評価 |
| 10 | バッファオーバーフロー | 直接メモリにアクセスしない言語・修正版ライブラリ | COMPLIANT | TypeScript／Node.js。`npm audit` で脆弱性 0（2026-11-28） |
| 11-(i) | アクセス制御・認可制御の欠落 | 認証機能 | PARTIALLY_COMPLIANT | ログイン・保護領域のガードは実装済み（E2E で未認証時の拒否を確認）。MFA と実ログインは未検証 |
| 11-(ii) | 同上 | 認可制御（なりすまし防止） | COMPLIANT（実装済み範囲） | RLS による会員 A→B の拒否、経理担当による健康情報参照の拒否、自己へのロール付与の拒否（DB テスト）。予約・写真・請求は各フェーズで追加 |

**集計（30 行）**: COMPLIANT 17 ／ PARTIALLY 3 ／ NON 1 ／ N/A 5 ／ NOT_VERIFIED 4。重大・高リスクの未解決脆弱性: **なし**（本番公開前に外部診断で再確認が必要）。

## 2. 運用管理 20ヶ条（現状と運用時の担当）
| No | 項目 | 判定 | 根拠・今後の対応 |
|---|---|---|---|
| (1) | 公開すべきでないファイルを公開していない | PARTIALLY_COMPLIANT | `.env` は Git 管理外、gitleaks を CI で実行、本番ビルドにソースマップなし（確認済み）。本番環境での公開ファイルの確認は未実施 |
| (2) | 不要なページを公開していない | COMPLIANT | プロトタイプは本番で 404（`arePrototypesEnabled`）。旧テンプレートは `legacy/` にありビルド対象外 |
| (3) | 「作り方」の脆弱性対策 | PARTIALLY_COMPLIANT | §1 のとおり |
| (4) | 構成ソフトウェアの脆弱性対策を定期実施 | PARTIALLY_COMPLIANT | Dependabot（週次）と CI の `npm audit`。運用担当による週次確認は未運用（DAILY_OPERATIONS） |
| (5) | 不必要なエラーメッセージを返さない | COMPLIANT | §1 1-(iii) |
| (6) | アプリログの保管・確認 | PARTIALLY_COMPLIANT | DB の監査ログ（追記専用）は実装済み。アプリケーションログの保管先と確認運用は未決定 |
| (7) | 通信の暗号化 | NOT_VERIFIED | HSTS と upgrade-insecure-requests は実装済み。本番 TLS 設定は未構築 |
| (8) | 不正ログイン対策 | PARTIALLY_COMPLIANT | 試行回数の制限は実装済み（メモリ方式の暫定実装）。MFA・不審ログイン通知は Phase 02 |
| (9)〜(14) | サーバ（OS・サービス・アカウント・パスワード・ファイル権限・ログ） | NOT_APPLICABLE（一部） | サーバーレス PaaS（Vercel / Supabase）ではサーバ OS の管理は事業者の責任範囲。管理コンソールのアカウント棚卸し（11）、パスワードと MFA（12）、ログ確認（14）は当社の責任として運用（MAINTENANCE_SCHEDULE） |
| (15)〜(18) | ネットワーク（境界遮断・FW・IDS/IPS/WAF・機器ログ） | NOT_VERIFIED | WAF（Vercel Firewall 等）を本番前に設定（Phase 06、費用の承認が必要） |
| (19) | クラウドの責任範囲の把握 | PARTIALLY_COMPLIANT | CLOUD_SECURITY_POLICY に責任分界表を作成。契約時に確定 |
| (20) | 定期的な検査・監査 | NON_COMPLIANT | 外部脆弱性診断は未実施（本番公開の条件。RELEASE_APPROVAL） |
