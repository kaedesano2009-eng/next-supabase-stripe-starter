-- コンテンツ管理（標準 §30）のためのロール追加。
-- PostgreSQL では追加した enum 値を同一トランザクション内で使用できないため、独立したマイグレーションとする。
alter type public.app_role add value if not exists 'CONTENT_EDITOR';
alter type public.app_role add value if not exists 'CONTENT_APPROVER';
