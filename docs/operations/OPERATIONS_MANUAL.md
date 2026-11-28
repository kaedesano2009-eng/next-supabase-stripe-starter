# OPERATIONS_MANUAL — 運用マニュアル（システム）

最終更新: 2026-11-28 ／ 状態: **骨子**（本番構築後に具体的な画面操作・連絡先を追記する）

## 1. 体制と連絡
役割と責任は IT_GOVERNANCE §2。連絡先は INCIDENT_RESPONSE_PLAN §5（未確定）。

## 2. 日常運用
- 日次: DAILY_OPERATIONS
- 定期: MAINTENANCE_SCHEDULE
- SLO の確認: SERVICE_LEVEL_OBJECTIVES

## 3. 主な運用作業
| 作業 | 手順書 | 承認 |
|---|---|---|
| アカウントの発行・権限付与（従業員） | ACCESS_CONTROL_POLICY §1〜3（SECURITY_ADMIN が付与し、付与者と受領者は別の人） | セキュリティ担当 |
| 退職・異動時の権限停止 | 当日中に `revoked_at` を設定し、外部サービスのアカウントも停止 | セキュリティ担当 |
| リリース | CHANGE_MANAGEMENT §3 | 技術責任者（本番は承認者） |
| ロールバック | CHANGE_MANAGEMENT §3-5 | 技術責任者 |
| バックアップからの復旧 | DISASTER_RECOVERY_PLAN §2 | 技術責任者 |
| 脆弱性の緊急対応 | VULNERABILITY_MANAGEMENT §4 | 技術責任者 |
| インシデント対応 | INCIDENT_RESPONSE_PLAN | インシデント責任者 |
| 開示等の請求への対応 | Phase 03 で手順化（privacy_requests） | 個人情報保護管理責任者 |
| コンテンツの更新 | CONTENT_GOVERNANCE | プロダクト責任者 |

## 4. 禁止事項
- 本番データを開発・ステージング環境、個人の端末、外部 AI サービスに複製・入力すること
- 共有アカウントの使用、パスワードの共有
- 承認のない本番変更、本番データの削除
- 実在の顧客への承認のない一斉通知

## 5. スタッフ向けの業務マニュアル（施設運営）
予約・チェックイン・給餌・投薬・送迎・緊急時の業務マニュアルは、運営ポータルの実装（Phase 03〜05）にあわせて作成する（MS §35 Phase 06）。
