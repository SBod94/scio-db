alter table "public"."items" drop constraint "items_source_status_check";

drop function if exists "public"."set_item"(p_item_id bigint, p_title text, p_description text);
drop function if exists "public"."set_item"(p_item_id bigint, p_title text, p_description text, p_created_by text);

alter table "public"."items" add constraint "items_source_status_check" CHECK (((source_status)::text = ANY ((ARRAY['edit'::character varying, 'pending'::character varying, 'translating'::character varying, 'translated'::character varying, 'archived'::character varying])::text[]))) not valid;

alter table "public"."items" validate constraint "items_source_status_check";

set check_function_bodies = off;

CREATE OR REPLACE FUNCTION public.get_cms_beacons()
 RETURNS TABLE(id bigint, venue_id bigint, venue_name text, mac_address text, major smallint, minor smallint, tx_power smallint, battery_level smallint, last_battery_replacement date)
 LANGUAGE sql
 STABLE
AS $function$
  select
    b.id,
    b.venue_id,
    v.name::text as venue_name,
    b.mac_address::text,
    b.major::smallint,
    b.minor::smallint,
    b.tx_power::smallint,
    b.battery_level::smallint,
    b.last_battery_replacement
  from public.beacons b
  join public.venues v on v.id = b.venue_id
  where public.can_read()
    and public.current_partner_id() is not null
    and v.partner_id = public.current_partner_id()
  order by b.mac_address;
$function$
;

CREATE OR REPLACE FUNCTION public.get_cms_item_by_id(p_item_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  select jsonb_build_object(
    'id', i.id,
    'venue_id', i.venue_id,
    'beacon_id', i.beacon_id,
    'source_language', i.source_language,
    'source_status', i.source_status,
    'venue_name', v.name,
    'beacon_label', case
      when b.id is null then null
      else b.mac_address || ' (' || b.major::text || '/' || b.minor::text || ')'
    end,
    'title', coalesce(src.title, ''),
    'description', coalesce(src.description, ''),
    'translations', coalesce(
      (
        select jsonb_object_agg(
          tr.language,
          jsonb_build_object(
            'title', tr.title,
            'description', tr.description
          )
        )
        from public.item_translations tr
        where tr.item_id = i.id
          and tr.is_active = true
          and tr.language <> i.source_language
      ),
      '{}'::jsonb
    )
  )
  from public.items i
  join public.venues v on v.id = i.venue_id
  left join public.beacons b on b.id = i.beacon_id
  left join lateral (
    select it.title, it.description
    from public.item_translations it
    where it.item_id = i.id
      and it.language = i.source_language
      and it.is_active = true
    order by it.created_at desc, it.id desc
    limit 1
  ) src on true
  where i.id = p_item_id
    and public.can_read()
    and public.current_partner_id() is not null
    and v.partner_id = public.current_partner_id()
  limit 1;
$function$
;

CREATE OR REPLACE FUNCTION public.get_cms_items()
 RETURNS TABLE(id bigint, title text, source_language text, source_status text, venue_name text, beacon_mac_address text)
 LANGUAGE sql
 STABLE
AS $function$
  select
    i.id,
    coalesce(it.title, '—') as title,
    i.source_language::text,
    i.source_status::text,
    v.name::text as venue_name,
    b.mac_address::text as beacon_mac_address
  from public.items i
  join public.venues v on v.id = i.venue_id
  left join public.beacons b on b.id = i.beacon_id
  left join lateral (
    select it_inner.title
    from public.item_translations it_inner
    where it_inner.item_id = i.id
      and it_inner.is_active = true
      and it_inner.language = i.source_language
    order by it_inner.created_at desc, it_inner.id desc
    limit 1
  ) it on true
  where public.can_read()
    and public.current_partner_id() is not null
    and v.partner_id = public.current_partner_id()
  order by i.id desc;
$function$
;

CREATE OR REPLACE FUNCTION public.get_cms_venues()
 RETURNS TABLE(id bigint, name text, latitude numeric, longitude numeric, is_current boolean, offline_package_url text)
 LANGUAGE sql
 STABLE
AS $function$
  select
    v.id,
    v.name::text,
    v.latitude,
    v.longitude,
    coalesce(v.is_current, false) as is_current,
    v.offline_package_url::text
  from public.venues v
  where public.can_read()
    and public.current_partner_id() is not null
    and v.partner_id = public.current_partner_id()
  order by v.name;
$function$
;

CREATE OR REPLACE FUNCTION public.update_cms_item_metadata(p_item_id bigint, p_venue_id bigint, p_beacon_id bigint, p_source_status text, p_changed_by text)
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
    changed_by = p_changed_by
  where id = p_item_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.set_item(p_item_id bigint, p_title text, p_description text, p_created_by text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
declare
  v_lang text;
begin
  select i.source_language into v_lang
  from public.items i
  where i.id = p_item_id;
  if v_lang is null then
    raise exception 'item % not found or no source_language', p_item_id;
  end if;
  update public.item_translations it
     set is_active = false,
         created_at = now(),
         created_by = p_created_by
   where it.item_id = p_item_id
     and it.language = v_lang
     and it.is_active = true;
  insert into public.item_translations (
    item_id, language, title, description,
    is_active, created_at, created_by
  )
  values (
    p_item_id, v_lang, p_title, p_description,
    true, now(), p_created_by
  );
end;
$function$
;

grant delete on table "public"."beacons" to "app_full_access";

grant insert on table "public"."beacons" to "app_full_access";

grant references on table "public"."beacons" to "app_full_access";

grant select on table "public"."beacons" to "app_full_access";

grant trigger on table "public"."beacons" to "app_full_access";

grant truncate on table "public"."beacons" to "app_full_access";

grant update on table "public"."beacons" to "app_full_access";

grant delete on table "public"."item_translations" to "app_full_access";

grant insert on table "public"."item_translations" to "app_full_access";

grant references on table "public"."item_translations" to "app_full_access";

grant select on table "public"."item_translations" to "app_full_access";

grant trigger on table "public"."item_translations" to "app_full_access";

grant truncate on table "public"."item_translations" to "app_full_access";

grant update on table "public"."item_translations" to "app_full_access";

grant delete on table "public"."items" to "app_full_access";

grant insert on table "public"."items" to "app_full_access";

grant references on table "public"."items" to "app_full_access";

grant select on table "public"."items" to "app_full_access";

grant trigger on table "public"."items" to "app_full_access";

grant truncate on table "public"."items" to "app_full_access";

grant update on table "public"."items" to "app_full_access";

grant delete on table "public"."languages" to "app_full_access";

grant insert on table "public"."languages" to "app_full_access";

grant references on table "public"."languages" to "app_full_access";

grant select on table "public"."languages" to "app_full_access";

grant trigger on table "public"."languages" to "app_full_access";

grant truncate on table "public"."languages" to "app_full_access";

grant update on table "public"."languages" to "app_full_access";

grant delete on table "public"."partner_languages" to "app_full_access";

grant insert on table "public"."partner_languages" to "app_full_access";

grant references on table "public"."partner_languages" to "app_full_access";

grant select on table "public"."partner_languages" to "app_full_access";

grant trigger on table "public"."partner_languages" to "app_full_access";

grant truncate on table "public"."partner_languages" to "app_full_access";

grant update on table "public"."partner_languages" to "app_full_access";

grant delete on table "public"."partners" to "app_full_access";

grant insert on table "public"."partners" to "app_full_access";

grant references on table "public"."partners" to "app_full_access";

grant select on table "public"."partners" to "app_full_access";

grant trigger on table "public"."partners" to "app_full_access";

grant truncate on table "public"."partners" to "app_full_access";

grant update on table "public"."partners" to "app_full_access";

grant delete on table "public"."user_partners" to "app_full_access";

grant insert on table "public"."user_partners" to "app_full_access";

grant references on table "public"."user_partners" to "app_full_access";

grant select on table "public"."user_partners" to "app_full_access";

grant trigger on table "public"."user_partners" to "app_full_access";

grant truncate on table "public"."user_partners" to "app_full_access";

grant update on table "public"."user_partners" to "app_full_access";

grant delete on table "public"."user_roles" to "app_full_access";

grant insert on table "public"."user_roles" to "app_full_access";

grant references on table "public"."user_roles" to "app_full_access";

grant select on table "public"."user_roles" to "app_full_access";

grant trigger on table "public"."user_roles" to "app_full_access";

grant truncate on table "public"."user_roles" to "app_full_access";

grant update on table "public"."user_roles" to "app_full_access";

grant delete on table "public"."venues" to "app_full_access";

grant insert on table "public"."venues" to "app_full_access";

grant references on table "public"."venues" to "app_full_access";

grant select on table "public"."venues" to "app_full_access";

grant trigger on table "public"."venues" to "app_full_access";

grant truncate on table "public"."venues" to "app_full_access";

grant update on table "public"."venues" to "app_full_access";


