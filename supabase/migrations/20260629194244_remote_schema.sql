alter table "public"."items" drop constraint "items_source_status_check";

alter table "public"."items" add constraint "items_source_status_check" CHECK (((source_status)::text = ANY ((ARRAY['edit'::character varying, 'pending'::character varying, 'translating'::character varying, 'translated'::character varying, 'archived'::character varying])::text[]))) not valid;

alter table "public"."items" validate constraint "items_source_status_check";

set check_function_bodies = off;

CREATE OR REPLACE FUNCTION public.create_cms_item(p_venue_id bigint, p_beacon_id bigint, p_title text, p_description text)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
declare
  v_partner_id bigint := public.current_partner_id();
  v_source_lang text;
  v_actor text := public.current_actor();
  v_item_id bigint;
begin
  if not public.is_editor() then
    raise exception 'Brak uprawnień do edycji.';
  end if;

  if v_partner_id is null then
    raise exception 'Brak przypisanego partnera.';
  end if;

  if not exists (
    select 1
    from public.venues v
    where v.id = p_venue_id
      and v.partner_id = v_partner_id
  ) then
    raise exception 'Lokalizacja nie istnieje.';
  end if;

  if p_beacon_id is not null and not exists (
    select 1
    from public.beacons b
    where b.id = p_beacon_id
      and b.venue_id = p_venue_id
  ) then
    raise exception 'Beacon musi należeć do wybranej lokalizacji.';
  end if;

  select pl.code into v_source_lang
  from public.partner_languages pl
  where pl.partner_id = v_partner_id
    and pl.is_active = true
  order by pl.sort_order, pl.code
  limit 1;

  if v_source_lang is null then
    raise exception 'Brak aktywnego języka źródłowego u partnera.';
  end if;

  insert into public.items (
    venue_id,
    beacon_id,
    source_language,
    source_status,
    created_at,
    changed_by
  )
  values (
    p_venue_id,
    p_beacon_id,
    v_source_lang,
    'edit',
    now(),
    v_actor
  )
  returning id into v_item_id;

  insert into public.item_translations (
    item_id,
    language,
    title,
    description,
    is_active,
    created_by
  )
  values (
    v_item_id,
    v_source_lang,
    p_title,
    p_description,
    true,
    v_actor
  );

  return v_item_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_cms_partner_languages()
 RETURNS TABLE(code text, name text, native_name text, sort_order smallint, is_active boolean, is_source_language boolean)
 LANGUAGE sql
 STABLE
AS $function$
  with source as (
    select pl.code
    from public.partner_languages pl
    where pl.partner_id = public.current_partner_id()
      and pl.is_active = true
    order by pl.sort_order, pl.code
    limit 1
  )
  select
    l.code::text,
    l.name::text,
    l.native_name::text,
    l.sort_order,
    coalesce(pl.is_active, false) as is_active,
    (l.code = (select s.code from source s)) as is_source_language
  from public.languages l
  left join public.partner_languages pl
    on pl.code = l.code
   and pl.partner_id = public.current_partner_id()
  where l.is_active = true
    and public.can_read()
    and public.current_partner_id() is not null
  order by l.sort_order, l.name;
$function$
;

CREATE OR REPLACE FUNCTION public.reopen_cms_item_for_edit(p_item_id bigint)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
begin
  if not public.is_editor() then
    raise exception 'Brak uprawnień do edycji.';
  end if;

  if not exists (
    select 1
    from public.items i
    join public.venues v on v.id = i.venue_id
    where i.id = p_item_id
      and v.partner_id = public.current_partner_id()
      and i.source_status = 'translated'
  ) then
    raise exception 'Można otworzyć do edycji tylko przetłumaczony eksponat.';
  end if;

  update public.items
  set
    source_status = 'edit',
    changed_by = public.current_actor()
  where id = p_item_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.set_cms_partner_languages(p_active_codes text[])
 RETURNS void
 LANGUAGE plpgsql
AS $function$
declare
  v_partner_id bigint := public.current_partner_id();
begin
  if not public.is_editor() then
    raise exception 'Brak uprawnień do edycji.';
  end if;

  if v_partner_id is null then
    raise exception 'Brak przypisanego partnera.';
  end if;

  if p_active_codes is null or cardinality(p_active_codes) = 0 then
    raise exception 'Wybierz co najmniej jeden aktywny język.';
  end if;

  if not public.all_codes_len_2(p_active_codes) then
    raise exception 'Nieprawidłowe kody języków.';
  end if;

  if exists (
    select 1
    from unnest(p_active_codes) as active_code(code)
    where not exists (
      select 1
      from public.languages l
      where l.code = active_code.code
        and l.is_active = true
    )
  ) then
    raise exception 'Nie wybrano poprawnych języków.';
  end if;

  insert into public.partner_languages (partner_id, code, is_active, sort_order)
  select
    v_partner_id,
    l.code,
    true,
    l.sort_order
  from public.languages l
  where l.is_active = true
    and l.code = any (p_active_codes)
  on conflict (partner_id, code) do update
  set
    is_active = true,
    sort_order = excluded.sort_order;

  update public.partner_languages pl
  set is_active = false
  where pl.partner_id = v_partner_id
    and not (pl.code = any (p_active_codes))
    and pl.is_active = true;
end;
$function$
;


