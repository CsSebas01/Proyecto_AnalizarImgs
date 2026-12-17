-- Ejecutar una vez en SQL Editor después de supabase.sql.
create table if not exists public.ubicaciones_subida (
  object_id uuid primary key references storage.objects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  latitud double precision not null check (latitud between -90 and 90),
  longitud double precision not null check (longitud between -180 and 180),
  precision_metros double precision not null check (precision_metros >= 0),
  momento_dispositivo timestamptz not null,
  guardado_en timestamptz not null default now()
);
alter table public.ubicaciones_subida enable row level security;
revoke all on public.ubicaciones_subida from anon, authenticated;
grant insert (object_id, user_id, latitud, longitud, precision_metros, momento_dispositivo) on public.ubicaciones_subida to authenticated;
grant select on public.ubicaciones_subida to authenticated;
create policy "Guardar ubicación de archivo propio" on public.ubicaciones_subida for insert to authenticated
with check (user_id = auth.uid() and public.usuario_activo() and exists (select 1 from storage.objects o where o.id = object_id and o.bucket_id = 'imagenes' and (storage.foldername(o.name))[1] = auth.uid()::text));
create policy "Administrador consulta ubicación" on public.ubicaciones_subida for select to authenticated using (public.es_administrador());
