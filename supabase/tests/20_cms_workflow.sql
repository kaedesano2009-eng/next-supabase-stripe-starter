-- CMS（標準 §30）のワークフロー・権限テスト。架空のユーザーのみ使用。
\set ON_ERROR_STOP on
set client_min_messages = notice;

create or replace function pg_temp.expect_error(sql text, label text) returns void language plpgsql as $$
begin
  execute sql;
  raise exception 'EXPECTED ERROR BUT SUCCEEDED: %', label;
exception when others then
  if sqlerrm like 'EXPECTED ERROR%' then raise; end if;
  raise notice 'ok (denied): % [%]', label, sqlerrm;
end $$;
create or replace function pg_temp.assert(cond boolean, label text) returns void language plpgsql as $$
begin
  if not coalesce(cond, false) then raise exception 'ASSERTION FAILED: %', label; end if;
  raise notice 'ok: %', label;
end $$;
grant execute on all functions in schema pg_temp to anon, authenticated, service_role;

insert into auth.users values
  ('00000000-0000-0000-0000-0000000000d1', 'editor@example.test'),
  ('00000000-0000-0000-0000-0000000000a1', 'approver1@example.test'),
  ('00000000-0000-0000-0000-0000000000a2', 'approver2@example.test'),
  ('00000000-0000-0000-0000-0000000000f9', 'member9@example.test');
insert into public.role_assignments (user_id, role, reason) values
  ('00000000-0000-0000-0000-0000000000d1', 'CONTENT_EDITOR', 'test'),
  ('00000000-0000-0000-0000-0000000000a1', 'CONTENT_APPROVER', 'test'),
  ('00000000-0000-0000-0000-0000000000a2', 'CONTENT_APPROVER', 'test');

-- ===== 1. 編集者が下書きを作成（公開されない）=====
set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000d1';
insert into public.content_items (id, type, slug, locale, created_by)
  values ('c0000000-0000-0000-0000-000000000001', 'NEWS', 'opening-update', 'ja', '00000000-0000-0000-0000-0000000000d1');
insert into public.content_revisions (id, item_id, revision_no, title, body, author_id)
  values ('d0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000001', 1, '開業準備のお知らせ（架空）', '{"paragraphs":["テスト"]}', '00000000-0000-0000-0000-0000000000d1');
select pg_temp.expect_error($$select public.cms_publish('d0000000-0000-0000-0000-000000000001')$$, 'editor cannot publish');
select pg_temp.expect_error($$update public.content_revisions set status = 'PUBLISHED' where id = 'd0000000-0000-0000-0000-000000000001'$$, 'direct status change is rejected');
-- 回帰テスト: セッション変数を設定しても直接の状態変更はできない
select set_config('app.cms_transition', 'on', false) is not null as gu_set \gset
select pg_temp.expect_error($$update public.content_revisions set status = 'APPROVED', reviewed_by = '00000000-0000-0000-0000-0000000000d1' where id = 'd0000000-0000-0000-0000-000000000001'$$, 'session variable cannot bypass workflow guard');
select pg_temp.expect_error($$update public.content_items set is_published = true where id = 'c0000000-0000-0000-0000-000000000001'$$, 'direct publish flag change is rejected');
update public.content_revisions set title = '開業準備のお知らせ（架空・修正）' where id = 'd0000000-0000-0000-0000-000000000001';
select public.cms_submit_for_review('d0000000-0000-0000-0000-000000000001');
-- 確認依頼後は RLS により更新対象にならない（0 件更新）。内容が変わらないことを確認する
update public.content_revisions set title = 'x' where id = 'd0000000-0000-0000-0000-000000000001';
select pg_temp.assert((select title from public.content_revisions where id = 'd0000000-0000-0000-0000-000000000001') = '開業準備のお知らせ（架空・修正）', 'submitted revision is locked (edit has no effect)');
reset role;

set role anon;
select pg_temp.assert((select count(*) from public.published_content) = 0, 'draft / in-review content is not public');
select pg_temp.assert((select count(*) from public.content_revisions) = 0, 'anon cannot read unpublished revisions');
reset role;

-- ===== 2. 承認と公開（通常の種別）=====
set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
select pg_temp.expect_error($$select public.cms_review('d0000000-0000-0000-0000-000000000001', false, '')$$, 'request changes requires a note');
select public.cms_review('d0000000-0000-0000-0000-000000000001', true, null);
select public.cms_publish('d0000000-0000-0000-0000-000000000001');
reset role;
set role anon;
select pg_temp.assert((select title from public.published_content where slug = 'opening-update') = '開業準備のお知らせ（架空・修正）', 'approved content is published');
reset role;

-- ===== 3. 公開予約: 予約時刻まで旧版が表示され続ける =====
set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000d1';
insert into public.content_revisions (id, item_id, revision_no, title, body, author_id)
  values ('d0000000-0000-0000-0000-000000000002', 'c0000000-0000-0000-0000-000000000001', 2, '新しい版（予約）', '{}', '00000000-0000-0000-0000-0000000000d1');
select public.cms_submit_for_review('d0000000-0000-0000-0000-000000000002');
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
select public.cms_review('d0000000-0000-0000-0000-000000000002', true, null);
select pg_temp.expect_error($$select public.cms_publish('d0000000-0000-0000-0000-000000000002', now() - interval '1 day')$$, 'cannot publish in the past');
select public.cms_publish('d0000000-0000-0000-0000-000000000002', now() + interval '1 hour');
reset role;
set role anon;
select pg_temp.assert((select title from public.published_content where slug = 'opening-update') = '開業準備のお知らせ（架空・修正）', 'scheduled revision is not shown before publish_at');
reset role;
-- 予約時刻の到来を模擬（テスト用に時刻を過去へ移す。本番では時間の経過で切り替わる）
update public.content_revisions set publish_at = now() - interval '1 second' where id = 'd0000000-0000-0000-0000-000000000002';
set role anon;
select pg_temp.assert((select title from public.published_content where slug = 'opening-update') = '新しい版（予約）', 'scheduled revision appears after publish_at');
reset role;

-- ===== 4. 重要な種別は作成者以外の承認が必須（四つの目）=====
set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
insert into public.content_items (id, type, slug, locale, created_by)
  values ('c0000000-0000-0000-0000-000000000002', 'LEGAL', 'privacy-policy', 'ja', '00000000-0000-0000-0000-0000000000a1');
insert into public.content_revisions (id, item_id, revision_no, title, body, author_id)
  values ('d0000000-0000-0000-0000-000000000003', 'c0000000-0000-0000-0000-000000000002', 1, 'プライバシーポリシー（草案）', '{}', '00000000-0000-0000-0000-0000000000a1');
select public.cms_submit_for_review('d0000000-0000-0000-0000-000000000003');
select pg_temp.expect_error($$select public.cms_review('d0000000-0000-0000-0000-000000000003', true, null)$$, 'author cannot approve own critical content');
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a2';
select public.cms_review('d0000000-0000-0000-0000-000000000003', true, '法務確認済み（テスト）');
reset role;
select pg_temp.assert((select reviewed_by from public.content_revisions where id = 'd0000000-0000-0000-0000-000000000003') = '00000000-0000-0000-0000-0000000000a2', 'critical content approved by a second person');

-- ===== 5. 非公開化・権限のない利用者 =====
set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
select pg_temp.expect_error($$select public.cms_unpublish('c0000000-0000-0000-0000-000000000001', '')$$, 'unpublish requires a reason');
select public.cms_unpublish('c0000000-0000-0000-0000-000000000001', '内容の見直しのため（テスト）');
set request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000f9';
select pg_temp.expect_error($$insert into public.content_items (type, slug, locale, created_by) values ('NEWS','x','ja','00000000-0000-0000-0000-0000000000f9')$$, 'member cannot create content');
select pg_temp.expect_error($$select public.cms_submit_for_review('d0000000-0000-0000-0000-000000000001')$$, 'member cannot run workflow');
reset role;
set role anon;
select pg_temp.assert((select count(*) from public.published_content where slug = 'opening-update') = 0, 'unpublished content disappears');
select pg_temp.expect_error($$select public.cms_publish('d0000000-0000-0000-0000-000000000001')$$, 'anon cannot call workflow functions');
reset role;

set role service_role;
select pg_temp.expect_error($$update public.content_revisions set status = 'PUBLISHED' where id = 'd0000000-0000-0000-0000-000000000003'$$, 'service_role cannot bypass workflow');
select pg_temp.expect_error($$delete from public.content_items where id = 'c0000000-0000-0000-0000-000000000002'$$, 'content items cannot be deleted (history kept)');
reset role;

-- ===== 6. 変更履歴と監査ログ =====
select pg_temp.assert((select count(*) from public.content_revisions where item_id = 'c0000000-0000-0000-0000-000000000001') = 2, 'all revisions are kept as history');
select pg_temp.assert((select count(*) from public.audit_logs where action like 'cms.%') >= 8, 'workflow actions are audit-logged');
select pg_temp.assert(not exists (select 1 from private.verify_audit_chain()), 'audit chain still verifies');

\echo 'ALL CMS TESTS PASSED'
