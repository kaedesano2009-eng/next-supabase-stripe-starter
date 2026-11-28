# INFORMATION_ASSET_REGISTER — 情報資産管理台帳

最終更新: 2026-11-28 ／ 版: 1.0（初版）
C＝機密性、I＝完全性、A＝可用性（3＝高、2＝中、1＝低）。分類は DATA_CLASSIFICATION。管理責任者は役割名で記載（現在は全員未任命）。保持期間は提案値（DATA_RETENTION）であり、専門家確認のうえ確定する。

| ID | 資産 | 分類 | C | I | A | 管理責任者 | 保存場所 | 保持期間（提案） | アクセス権限 | 廃棄方法 | 状態 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| IA-01 | 顧客情報（入会申請者・会員・家族） | S3 | 3 | 3 | 2 | 個人情報保護管理責任者 | Supabase（東京予定）`membership_applications`, `user_profiles`, `households` | 不承認: 1 年／退会後 3 年 | 本人、CONCIERGE、CUSTOMER_SUPPORT（参照）、FACILITY_MANAGER | 削除ジョブで物理削除し `deletion_log` に記録。バックアップは保持期限で失効 | 申請のみ実装 |
| IA-02 | 会員契約情報 | S3 | 3 | 3 | 2 | プロダクト責任者 | Supabase `memberships`, `membership_contracts` | 契約終了後 7 年（税務、要確認） | 本人、CONCIERGE、FINANCE_STAFF | 同上 | Phase 02 |
| IA-03 | 愛犬プロフィール | S3 | 2 | 3 | 3 | 運用責任者 | Supabase `pets`, `behaviour_profiles` | 退会後 3 年 | 本人・家族、担当スタッフ | 同上 | Phase 02 |
| IA-04 | 健康関連記録（ワクチン・既往歴・服薬・観察） | S4 | 3 | 3 | 3 | 運用責任者 | Supabase `pet_health_records` ほか、Storage（書類） | 退会後 3 年 | 本人・家族、担当スタッフ、VETERINARY_PARTNER（担当分）。FINANCE / EXECUTIVE は不可 | 同上。書類は Storage から削除 | Phase 02〜03 |
| IA-05 | 予約情報 | S3 | 3 | 3 | 3 | 運用責任者 | Supabase `bookings` ほか | 3 年 | 本人・家族、担当スタッフ | 同上 | Phase 02 |
| IA-06 | 送迎情報（乗車・位置・引き渡しコード） | S4 | 3 | 3 | 3 | 運用責任者 | Supabase `transport_*`（コードはハッシュのみ） | 3 年（位置の詳細は短期） | 担当ドライバー・同乗スタッフ（担当便のみ）、会員（自分の犬のステータスのみ） | 同上 | Phase 04 |
| IA-07 | 決済関連情報（請求・支払い・返金。カード番号は保持しない） | S3 | 3 | 3 | 2 | 経理責任者 | Stripe、Supabase `invoices` ほか | 法定期間（原則 7 年、要確認） | FINANCE_STAFF、本人 | 期限後に削除。Stripe 側は契約に従う | Phase 04 |
| IA-08 | 従業員情報（アカウント・ロール・資格・勤務） | S3 | 3 | 3 | 2 | セキュリティ担当 | Supabase `role_assignments`, `staff_*` | 退職後 3 年（要確認） | 本人、SECURITY_ADMIN、FACILITY_MANAGER（勤務） | 退職時に権限を即時停止し、期限後に削除 | ロールのみ実装 |
| IA-09 | 写真・動画 | S3 | 3 | 2 | 2 | 運用責任者 | Supabase Storage（非公開バケット） | 撮影後 2 年または退会後 90 日 | 本人・家族（同意範囲）、担当スタッフ | Storage から削除 | Phase 05 |
| IA-10 | 監査ログ | S3 | 3 | 3 | 2 | セキュリティ担当 | Supabase `audit_logs`（追記専用）＋外部 WORM（予定） | 3 年（要確認） | SECURITY_ADMIN、AUDITOR | 期限後に削除（チェーン検証のうえ範囲で消去） | 実装済み |
| IA-11 | システムログ（アプリ・アクセス） | S3 | 2 | 2 | 2 | 運用責任者 | Vercel のログ | 30 日以内 | 技術責任者・運用責任者 | 保持期限で自動削除 | 未構築 |
| IA-12 | 同意記録 | S3 | 2 | 3 | 2 | 個人情報保護管理責任者 | Supabase `consent_records` | 関連契約終了後 5 年（要確認） | 本人、CUSTOMER_SUPPORT、SECURITY_ADMIN、AUDITOR | 期限後に削除 | 実装済み |
| IA-13 | バックアップ | S4 | 3 | 3 | 3 | 運用責任者 | Supabase PITR、別事業者のオブジェクトストレージ（オブジェクトロック） | PITR 7 日、日次 35 日、月次 12 か月（案） | 運用責任者のみ（本番の資格情報とは分離） | 保持期限で自動失効 | 未構築 |
| IA-14 | API キー・秘密情報 | S4 | 3 | 3 | 3 | セキュリティ担当 | ホスティングの環境変数（暗号化保存）。リポジトリには置かない | 年 1 回と異動時にローテーション | 技術責任者のみ | 失効させてから削除 | 運用ルールのみ |
| IA-15 | ソースコード | S2 | 2 | 3 | 2 | 技術責任者 | GitHub（kaedesano2009-eng/next-supabase-stripe-starter） | 継続 | リポジトリの権限者 | — | 運用中 |
| IA-16 | 外部サービスのアカウント（Vercel・Supabase・Stripe・GitHub・ドメイン） | S4 | 3 | 3 | 3 | 技術責任者 | 各事業者 | 契約期間 | 個人アカウント＋MFA（共有アカウント禁止） | 解約時にデータを削除・エクスポート | 一部（GitHub のみ） |
| IA-17 | 業務用端末（PC・タブレット・送迎用スマートフォン） | S3 | 3 | 2 | 3 | 運用責任者 | 施設・車両 | 耐用期間 | 割り当てられた従業員 | 初期化・データ消去を記録 | 未調達 |
| IA-18 | 紙の緊急手順書・滞在犬一覧 | S3 | 3 | 2 | 3 | 運用責任者 | 施設（施錠保管） | 当日〜翌営業日 | 当日勤務のスタッフ | シュレッダー処理を記録 | 計画のみ |
