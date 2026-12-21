-- 10_task_delete_cascade.sql
-- Fixes: deleting a scheduled-task list failed with
--   update or delete on table "task_lists" violates foreign key constraint "task_runs_list_id_fkey" on table "task_runs"
-- The delete dialog promises to remove the list with its items and old execution records,
-- so every foreign key that points at task_lists / task_items / task_runs becomes ON DELETE CASCADE.
-- Safe to re-run. Run on Residential AND ZEC (SQL Editor).
do $$
declare r record;
begin
  for r in
    select c.conname, c.conrelid::regclass as tbl, c.confrelid::regclass as ref,
           (select string_agg(quote_ident(a.attname), ', ' order by k.ord)
              from unnest(c.conkey) with ordinality k(attnum, ord)
              join pg_attribute a on a.attrelid = c.conrelid and a.attnum = k.attnum) as cols,
           (select string_agg(quote_ident(a.attname), ', ' order by k.ord)
              from unnest(c.confkey) with ordinality k(attnum, ord)
              join pg_attribute a on a.attrelid = c.confrelid and a.attnum = k.attnum) as refcols
    from pg_constraint c
    where c.contype = 'f'
      and c.confdeltype <> 'c'
      and c.confrelid in ('public.task_lists'::regclass, 'public.task_items'::regclass, 'public.task_runs'::regclass)
  loop
    execute format('alter table %s drop constraint %I', r.tbl, r.conname);
    execute format('alter table %s add constraint %I foreign key (%s) references %s (%s) on delete cascade',
                   r.tbl, r.conname, r.cols, r.ref, r.refcols);
    raise notice 'cascade set: % on %', r.conname, r.tbl;
  end loop;
end $$;
