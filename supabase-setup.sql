create table if not exists public.outage_checklist (
  check_key text primary key,
  done boolean not null default false,
  constraint outage_checklist_valid_key check (
    check_key in (
      '01 / MATERIALES:0', '01 / MATERIALES:1', '01 / MATERIALES:2', '01 / MATERIALES:3',
      '02 / HERRAMIENTAS:0', '02 / HERRAMIENTAS:1', '02 / HERRAMIENTAS:2', '02 / HERRAMIENTAS:3',
      '03 / IZAJE:0', '03 / IZAJE:1', '03 / IZAJE:2', '03 / IZAJE:3',
      '04 / ACCESOS:0', '04 / ACCESOS:1', '04 / ACCESOS:2', '04 / ACCESOS:3',
      '05 / ÁREAS:0', '05 / ÁREAS:1', '05 / ÁREAS:2', '05 / ÁREAS:3',
      '06 / RECURSOS:0', '06 / RECURSOS:1', '06 / RECURSOS:2', '06 / RECURSOS:3',
      '07 / EQUIPO DETENIDO:0', '07 / EQUIPO DETENIDO:1',
      '07 / EQUIPO DETENIDO:2', '07 / EQUIPO DETENIDO:3'
    )
  )
);

alter table public.outage_checklist
  drop constraint if exists outage_checklist_valid_key;

alter table public.outage_checklist
  add constraint outage_checklist_valid_key check (
    check_key ~ '^GANTT:[0-9]{1,4}:[0-9]{1,3}$'
    or check_key ~ '^(01 / MATERIALES|02 / HERRAMIENTAS|03 / IZAJE|04 / ACCESOS|05 / ÁREAS|06 / RECURSOS|07 / EQUIPO DETENIDO):[0-3]$'
  );

alter table public.outage_checklist enable row level security;

revoke all on table public.outage_checklist from anon, authenticated;
grant select, insert, update on table public.outage_checklist to anon;

drop policy if exists "Public can read outage checklist" on public.outage_checklist;
create policy "Public can read outage checklist"
  on public.outage_checklist
  for select
  to anon
  using (true);

drop policy if exists "Public can insert outage checklist" on public.outage_checklist;
create policy "Public can insert outage checklist"
  on public.outage_checklist
  for insert
  to anon
  with check (true);

drop policy if exists "Public can update outage checklist" on public.outage_checklist;
create policy "Public can update outage checklist"
  on public.outage_checklist
  for update
  to anon
  using (true)
  with check (true);

insert into public.outage_checklist (check_key, done)
values
  ('01 / MATERIALES:0', false),
  ('01 / MATERIALES:1', false),
  ('01 / MATERIALES:2', false),
  ('01 / MATERIALES:3', false),
  ('02 / HERRAMIENTAS:0', false),
  ('02 / HERRAMIENTAS:1', false),
  ('02 / HERRAMIENTAS:2', false),
  ('02 / HERRAMIENTAS:3', false),
  ('03 / IZAJE:0', false),
  ('03 / IZAJE:1', false),
  ('03 / IZAJE:2', false),
  ('03 / IZAJE:3', false),
  ('04 / ACCESOS:0', false),
  ('04 / ACCESOS:1', false),
  ('04 / ACCESOS:2', false),
  ('04 / ACCESOS:3', false),
  ('05 / ÁREAS:0', false),
  ('05 / ÁREAS:1', false),
  ('05 / ÁREAS:2', false),
  ('05 / ÁREAS:3', false),
  ('06 / RECURSOS:0', false),
  ('06 / RECURSOS:1', false),
  ('06 / RECURSOS:2', false),
  ('06 / RECURSOS:3', false),
  ('07 / EQUIPO DETENIDO:0', false),
  ('07 / EQUIPO DETENIDO:1', false),
  ('07 / EQUIPO DETENIDO:2', false),
  ('07 / EQUIPO DETENIDO:3', false)
on conflict (check_key) do nothing;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'outage-evidence',
  'outage-evidence',
  true,
  26214400,
  array[
    'application/pdf',
    'text/plain',
    'text/csv',
    'image/jpeg',
    'image/png',
    'image/webp',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/zip',
    'application/x-zip-compressed',
    'application/x-rar-compressed',
    'application/octet-stream'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can read outage evidence" on storage.objects;
create policy "Public can read outage evidence"
  on storage.objects
  for select
  to anon
  using (bucket_id = 'outage-evidence');

drop policy if exists "Public can upload outage evidence" on storage.objects;
create policy "Public can upload outage evidence"
  on storage.objects
  for insert
  to anon
  with check (bucket_id = 'outage-evidence');

drop policy if exists "Public can delete outage evidence" on storage.objects;
create policy "Public can delete outage evidence"
  on storage.objects
  for delete
  to anon
  using (bucket_id = 'outage-evidence');
