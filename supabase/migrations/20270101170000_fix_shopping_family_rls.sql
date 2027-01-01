-- Tighten family/list/folder ownership checks in shopping RLS policies.
-- Fixes tautological comparisons that previously compared a column to itself.

drop policy if exists shopping_folders_insert_member on public.shopping_folders;
create policy shopping_folders_insert_member
on public.shopping_folders
for insert to authenticated
with check (
  private.is_family_member(family_id)
  and created_by = (select auth.uid())
  and exists (
    select 1 from public.shopping_lists l
    where l.id = shopping_folders.list_id
      and l.family_id = shopping_folders.family_id
      and l.folder_key = 'shopping'
  )
);

drop policy if exists shopping_folders_update_member on public.shopping_folders;
create policy shopping_folders_update_member
on public.shopping_folders
for update to authenticated
using (private.is_family_member(family_id))
with check (
  private.is_family_member(family_id)
  and exists (
    select 1 from public.shopping_lists l
    where l.id = shopping_folders.list_id
      and l.family_id = shopping_folders.family_id
      and l.folder_key = 'shopping'
  )
);

drop policy if exists shopping_items_insert_member on public.shopping_items;
create policy shopping_items_insert_member
on public.shopping_items
for insert to authenticated
with check (
  private.is_family_member(family_id)
  and created_by = (select auth.uid())
  and exists (
    select 1 from public.shopping_lists l
    where l.id = shopping_items.list_id
      and l.family_id = shopping_items.family_id
      and l.folder_key = any (array['bulk'::text, 'shopping'::text])
  )
  and (
    folder_id is null
    or exists (
      select 1 from public.shopping_folders f
      where f.id = shopping_items.folder_id
        and f.family_id = shopping_items.family_id
        and f.list_id = shopping_items.list_id
    )
  )
);

drop policy if exists shopping_items_update_member on public.shopping_items;
create policy shopping_items_update_member
on public.shopping_items
for update to authenticated
using (private.is_family_member(family_id))
with check (
  private.is_family_member(family_id)
  and exists (
    select 1 from public.shopping_lists l
    where l.id = shopping_items.list_id
      and l.family_id = shopping_items.family_id
      and l.folder_key = any (array['bulk'::text, 'shopping'::text])
  )
  and (
    folder_id is null
    or exists (
      select 1 from public.shopping_folders f
      where f.id = shopping_items.folder_id
        and f.family_id = shopping_items.family_id
        and f.list_id = shopping_items.list_id
    )
  )
);
