-- Run supabase-schema.sql first. Create the owner account in Supabase Auth > Users.
-- Copy that user's UUID, then replace the placeholder below and execute this file.
-- This is the ONLY account you should insert unless you deliberately appoint another admin.
insert into public.admin_users (user_id)
values ('YOUR-OWNER-AUTH-USER-UUID');

-- Verify the allow-list: the result should contain the owner's UUID only.
select user_id, created_at from public.admin_users;
