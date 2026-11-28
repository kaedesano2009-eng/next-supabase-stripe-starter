# ARCHITECTURE — システム構成

最終更新: 2026-11-28。第 I 部 §04（モジュラーモノリス）。旧版の API_SPECIFICATION と REQUIREMENTS（サイトマップ）を統合した。

## 1. 方針
- **モジュラーモノリス**: 1 つの Next.js アプリと 1 つの PostgreSQL。マイクロサービス・複雑なサーバー構成・過剰なクラウドサービスは使わない
- 機能は `src/features/<module>` と DB のテーブル群で**論理的に分離**し、モジュールをまたぐ参照は公開関数・DB 関数を通す
- 独自の暗号・独自の認証基盤は作らない（Supabase Auth、Stripe）
- 技術スタックは維持する: Next.js 16 / React 19 / TypeScript 5 / Tailwind CSS 3 / PostgreSQL（Supabase）/ Vercel / GitHub。Stripe は Phase 03 で導入
- 拡張: 施設は `facilities`、権限の施設スコープは `role_assignments.facility_id`。送迎拠点の追加は `transport_routes` に拠点を追加するだけで済む設計（Phase 03）

```mermaid
flowchart LR
  B[ブラウザ（iPhone / Android / PC）] -->|HTTPS| P[proxy.ts<br/>ロケール・CSP nonce・認証ガード・noindex]
  P --> N[Next.js App Router<br/>Server Components / Server Actions]
  N -->|利用者の権限（RLS）| D[(PostgreSQL<br/>RLS・監査ログ)]
  N -->|service_role は限定用途の DB 関数のみ| D
  N --> A[Supabase Auth]
  N -.Phase 02〜04.-> S[(Storage 非公開)]
  N -.Phase 03.-> ST[Stripe ホスト型決済]
  ST -.Webhook 署名検証.-> N
```

## 2. モジュール（第 I 部 §04 の 17 機能）
| モジュール | コード | DB | 状態 |
|---|---|---|---|
| 公式ウェブサイト | `src/app/[locale]/*`, `src/content`, `src/components` | — | ✅ |
| コンテンツ管理（CMS） | `src/features/cms` | `content_items`, `content_revisions`, `published_content`, `cms_*` 関数 | ✅ 基盤（管理画面は Phase 02） |
| 会員認証 | `src/features/auth`, `src/proxy.ts`, `src/app/[locale]/member/layout.tsx` | Supabase Auth, `user_profiles`, `role_assignments` | 一部 ✅ |
| 入会審査 | `src/features/applications` | `membership_applications`, `application_pets`, `application_reviews`, `submit_membership_application` | ✅ 受付 ／ 審査 UI は Phase 02 |
| 会員契約・会員プラン | `src/features/membership` | `membership_plans`, `membership_plan_versions`, `plan_entitlements`（契約は Phase 02） | 一部 ✅ |
| 利用権限管理（台帳） | `src/features/membership/ledger.ts` | `entitlement_ledger`（Phase 02） | ロジック ✅ |
| 愛犬情報 | — | `pets` ほか（Phase 02） | 🟡 |
| 予約管理 | — | `bookings`, `booking_items`, `resource_allocations`（Phase 02） | 🟡 |
| ホテル・トレーニング・リハビリ・ウェルビーイング・スタッフ | — | Phase 03 | 🟡 |
| 送迎管理・引き渡し | — | Phase 03 | 🟡 |
| 決済管理 | — | Phase 03 | 🟡 |
| 通知 | — | Phase 02 | 🟡 |
| コンシェルジュ | `src/features/inquiries`（受付のみ） | `inquiries`, `submit_inquiry` | 受付 ✅ ／ メッセージは Phase 04 |
| 監査ログ | — | `audit_logs`, `private.write_audit`, `private.verify_audit_chain` | ✅ |
| 経営管理 | — | Phase 04（匿名化した集計ビュー） | 🟡 |

## 3. ディレクトリ
```
src/
  app/[locale]/        公開サイト・会員領域（ルートは薄く保つ）
  proxy.ts             入口（ロケール・CSP・認証ガード・noindex）
  config/              brand.ts（名称の一元管理）、routes.ts（サイトマップ）、env.ts
  content/             初期コンテンツ（CMS 未接続時の表示用）
  features/            モジュール（membership, applications, inquiries, auth, forms, cms）
  lib/                 共通（supabase, security, money, datetime, metadata）
  components/          UI
  data/provisional/    仮設定（本番は DB）
  data/fixtures/       架空のデモデータ（プロトタイプ専用）
supabase/migrations/   スキーマの正本
supabase/tests/        DB・権限テスト
tests/unit, tests/e2e  自動テスト
legacy/starter/        元のスターターテンプレート（ビルド対象外）
```

## 4. アクセス制御（多層防御）
1. `proxy.ts`（全ページ・プリフェッチ）: 保護領域（`/member`, `/ops`, `/transport`, `/admin`）で未認証ならログインへ。noindex と `Cache-Control: private, no-store`
2. サーバー処理: レイアウト・Server Action で `auth.getUser()` を再確認
3. RLS: 全テーブルで有効（デフォルト拒否）。ロール判定は `private.has_role()`

## 5. サイトマップ（定義: `src/config/routes.ts`）
`/ja` と `/en` の下に: about, wellbeing, facilities/{nagano,tokyo-cafe}, services/{hotel,training,rehabilitation,grounds,enrichment,transport}, safety, staff, membership, membership/guide, apply, visit, concierge, news, faq, contact, careers, company, login（noindex）, legal/{privacy,terms,membership-agreement,cancellation,tokushoho,external-transmission}。認証が必要な領域: member/**（ops/**, transport/**, admin/** は将来）。prototype/dashboard は架空データで本番では 404。

## 6. インターフェース
### HTTP
| メソッド | パス | 説明 |
|---|---|---|
| GET | `/api/health` | `{"status":"ok"}`（内部情報を返さない、no-store） |
| GET | `/sitemap.xml`, `/robots.txt` | 公開ページのみ。production 以外は全体を Disallow |

### Server Actions（POST・Origin 検証）
| アクション | 入力 | 保存先 |
|---|---|---|
| `submitApplication` | 入会申請（`src/features/applications/schema.ts`） | `submit_membership_application`（service_role のみ） |
| `submitInquiry` | 見学・相談・問い合わせ（`src/features/inquiries/schema.ts`） | `submit_inquiry`（service_role のみ） |
| `signIn` / `signOut` | email・password・next | Supabase Auth |
共通: zod によるサーバー検証、レート制限（5 件／10 分／クライアント）、ハニーポット、汎用エラー、推測困難な受付番号、保存先がない本番では失敗させる。

### DB 関数
| 関数 | 実行可能 | 説明 |
|---|---|---|
| `submit_membership_application(jsonb)` / `submit_inquiry(jsonb)` | service_role | 単一トランザクションで保存＋同意＋監査 |
| `cms_submit_for_review` / `cms_review` / `cms_publish` / `cms_unpublish` | authenticated（CMS ロール） | CMS のワークフロー（BUSINESS_RULES §9） |
| `private.has_role`, `private.write_audit`, `private.verify_audit_chain` | 内部 | 権限判定・監査 |

## 7. 非機能要件（第 I 部 §20）
目標と実現性は OPERATIONS_MANUAL §8、バックアップは BACKUP_AND_RECOVERY。要点:
- 稼働率: 初期 99.9%、拡大後 99.95%。Supabase の SLA は Enterprise 契約でのみ 99.9%（Pro・Team はなし）、Vercel は Enterprise で 99.99% → 初期は**努力目標**として扱い、契約で保証されない旨を明記する
- RPO: PITR（最悪 2 分）で 1 時間・15 分とも達成見込み（約 $100/月〜、未契約）。RTO は事業者の保証がなく、実測で判断する
- 性能: ラボ LCP 1.9〜2.1 秒（TEST_REPORT §4）。和文本文は端末のフォントを使用（D-017）
- 可用性の区別: 一般ウェブサイトはクラウドの可用性に依存してよいが、犬のケアはオフライン手順で継続する（BACKUP_AND_RECOVERY §5）
