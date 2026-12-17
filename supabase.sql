-- Ejecutar una vez en un proyecto nuevo desde SQL Editor.
create table public.roles_phototrace (user_id uuid primary key references auth.users(id) on delete cascade, role text not null default 'usuario' check (role in ('admin','usuario')), activo boolean not null default true);
alter table public.roles_phototrace enable row level security;
create policy "Leer rol propio" on public.roles_phototrace for select to authenticated using (user_id = auth.uid());
create function public.es_administrador() returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.roles_phototrace where user_id = auth.uid() and role = 'admin' and activo) $$;
revoke all on function public.es_administrador() from public, anon;
grant execute on function public.es_administrador() to authenticated;
create function public.usuario_activo() returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.roles_phototrace where user_id = auth.uid() and activo) $$;
revoke all on function public.usuario_activo() from public, anon;
grant execute on function public.usuario_activo() to authenticated;
create function public.listar_usuarios() returns table(id uuid,email text,rol text,activo boolean) language sql stable security definer set search_path = '' as $$ select u.id, u.email::text, coalesce(r.role,'usuario'), coalesce(r.activo,false) from auth.users u left join public.roles_phototrace r on r.user_id=u.id where public.es_administrador() $$;
revoke all on function public.listar_usuarios() from public, anon;
grant execute on function public.listar_usuarios() to authenticated;
create function public.actualizar_usuario(destino uuid, nuevo_rol text, habilitado boolean) returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.es_administrador() then raise exception 'Acceso denegado'; end if;
  if destino = auth.uid() then raise exception 'No puedes modificar tu propia cuenta'; end if;
  if nuevo_rol not in ('admin','usuario') or habilitado is null then raise exception 'Parámetros inválidos'; end if;
  if not exists (select 1 from auth.users where id=destino) then raise exception 'Usuario inexistente'; end if;
  insert into public.roles_phototrace(user_id,role,activo) values (destino,nuevo_rol,habilitado) on conflict (user_id) do update set role=excluded.role,activo=excluded.activo;
end $$;
revoke all on function public.actualizar_usuario(uuid,text,boolean) from public, anon;
grant execute on function public.actualizar_usuario(uuid,text,boolean) to authenticated;
insert into storage.buckets (id,name,public) values ('imagenes','imagenes',false) on conflict (id) do update set public=false;
create policy "Leer imágenes propias o admin" on storage.objects for select to authenticated using (bucket_id='imagenes' and public.usuario_activo() and ((storage.foldername(name))[1]=auth.uid()::text or public.es_administrador()));
create policy "Subir imágenes propias" on storage.objects for insert to authenticated with check (bucket_id='imagenes' and public.usuario_activo() and (storage.foldername(name))[1]=auth.uid()::text);
create policy "Eliminar imágenes propias o admin" on storage.objects for delete to authenticated using (bucket_id='imagenes' and public.usuario_activo() and ((storage.foldername(name))[1]=auth.uid()::text or public.es_administrador()));
