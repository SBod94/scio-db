alter table "public"."items" drop constraint "items_source_status_check";

drop function if exists "public"."set_item"(p_item_id bigint, p_title text, p_description text, p_created_by text);

drop function if exists "public"."update_cms_item_metadata"(p_item_id bigint, p_venue_id bigint, p_beacon_id bigint, p_source_status text, p_changed_by text);

alter table "public"."items" add constraint "items_source_status_check" CHECK (((source_status)::text = ANY ((ARRAY['edit'::character varying, 'pending'::character varying, 'translating'::character varying, 'translated'::character varying, 'archived'::character varying])::text[]))) not valid;

alter table "public"."items" validate constraint "items_source_status_check";

set check_function_bodies = off;

CREATE OR REPLACE FUNCTION public.current_actor()
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
  select coalesce(
    nullif(auth.jwt() ->> 'email', ''),
    auth.uid()::text,
    'unknown'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.set_item(p_item_id bigint, p_title text, p_description text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
declare
  v_lang text;
  v_actor text := public.current_actor();
begin
  if not public.is_editor() then
    raise exception 'Brak uprawnień do edycji.';
  end if;

  select i.source_language into v_lang
  from public.items i
  where i.id = p_item_id;

  if v_lang is null then
    raise exception 'item % not found or no source_language', p_item_id;
  end if;

  update public.item_translations it
     set is_active = false,
         created_at = now(),
         created_by = v_actor
   where it.item_id = p_item_id
     and it.language = v_lang
     and it.is_active = true;

  insert into public.item_translations (
    item_id, language, title, description,
    is_active, created_at, created_by
  )
  values (
    p_item_id, v_lang, p_title, p_description,
    true, now(), v_actor
  );
end;
$function$
;

CREATE OR REPLACE FUNCTION public.update_cms_item_metadata(p_item_id bigint, p_venue_id bigint, p_beacon_id bigint, p_source_status text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
begin
  if not public.is_editor() then
    raise exception 'Brak uprawnień do edycji.';
  end if;

  if p_beacon_id is not null and not exists (
    select 1
    from public.beacons b
    where b.id = p_beacon_id
      and b.venue_id = p_venue_id
  ) then
    raise exception 'Beacon musi należeć do wybranej lokalizacji.';
  end if;

  if not exists (
    select 1
    from public.items i
    join public.venues v on v.id = i.venue_id
    where i.id = p_item_id
      and v.partner_id = public.current_partner_id()
  ) then
    raise exception 'Eksponat nie istnieje.';
  end if;

  update public.items
  set
    venue_id = p_venue_id,
    beacon_id = p_beacon_id,
    source_status = p_source_status,
    changed_by = public.current_actor()
  where id = p_item_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.replace_item_translation(p_item_id bigint, p_language text, p_title text, p_description text, p_created_by text DEFAULT 'n8n_translator'::text)
 RETURNS public.item_translations
 LANGUAGE plpgsql
AS $function$
declare
  v_row public.item_translations;
  v_actor text := coalesce(
    nullif(auth.jwt() ->> 'email', ''),
    nullif(p_created_by, ''),
    public.current_actor()
  );
begin
  update public.item_translations
  set is_active = false
  where item_id = p_item_id
    and language = p_language
    and is_active = true;

  insert into public.item_translations (
    item_id,
    language,
    title,
    description,
    created_by,
    is_active
  )
  values (
    p_item_id,
    p_language,
    p_title,
    p_description,
    v_actor,
    true
  )
  returning * into v_row;

  return v_row;
end;
$function$
;


