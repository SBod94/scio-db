drop extension if exists "pg_net";

create type "public"."app_role" as enum ('viewer', 'editor', 'n8n');

create type "public"."source_status" as enum ('edited', 'pending', 'in_translation', 'ready');


  create table "public"."beacons" (
    "id" bigint generated always as identity not null,
    "configuration" jsonb not null,
    "last_battery_replacement" date not null,
    "battery_level" smallint not null,
    "mac_address" character varying(17) not null,
    "venue_id" bigint not null,
    "tx_power" smallint not null,
    "major" smallint not null,
    "minor" smallint not null
      );


alter table "public"."beacons" enable row level security;


  create table "public"."item_translations" (
    "id" bigint generated always as identity not null,
    "item_id" bigint not null,
    "language" character varying(2) not null,
    "title" character varying(255) not null,
    "description" text not null,
    "is_active" boolean,
    "created_at" timestamp without time zone not null default now(),
    "created_by" text not null
      );


alter table "public"."item_translations" enable row level security;


  create table "public"."items" (
    "id" bigint generated always as identity not null,
    "beacon_id" bigint,
    "venue_id" bigint,
    "source_language" character varying(2) not null default 'pl'::character varying,
    "source_status" character varying(16) not null default 'edit'::character varying,
    "created_at" timestamp without time zone not null,
    "changed_by" character varying(255) not null
      );


alter table "public"."items" enable row level security;


  create table "public"."languages" (
    "code" character varying(2) not null,
    "name" character varying(64) not null,
    "native_name" character varying(64) not null,
    "is_active" boolean not null default true,
    "sort_order" smallint not null default 0
      );


alter table "public"."languages" enable row level security;


  create table "public"."partner_languages" (
    "partner_id" bigint not null,
    "code" character varying(2) not null,
    "is_active" boolean not null default true,
    "sort_order" smallint not null default 0
      );


alter table "public"."partner_languages" enable row level security;


  create table "public"."partners" (
    "id" bigint generated always as identity not null,
    "full_name" character varying(255) not null,
    "address_country" character varying(255) not null,
    "address_postal_code" character varying(32) not null,
    "address_street_name" character varying(255) not null,
    "address_number" character varying(32) not null,
    "email" character varying(255),
    "phone" character varying(64),
    "is_active" boolean not null,
    "subscription_valid_until" timestamp without time zone,
    "creation_date" timestamp without time zone not null,
    "tax_id" character varying(64)
      );


alter table "public"."partners" enable row level security;


  create table "public"."user_partners" (
    "user_id" uuid not null,
    "partner_id" bigint not null
      );


alter table "public"."user_partners" enable row level security;


  create table "public"."user_roles" (
    "user_id" uuid not null,
    "role" public.app_role not null,
    "partner_id" bigint
      );


alter table "public"."user_roles" enable row level security;


  create table "public"."venues" (
    "id" bigint generated always as identity not null,
    "partner_id" bigint not null,
    "name" character varying(255) not null,
    "latitude" numeric(9,6) not null,
    "longitude" numeric(9,6) not null,
    "offline_package_url" character varying(2048) not null,
    "is_current" boolean default false
      );


alter table "public"."venues" enable row level security;

CREATE UNIQUE INDEX beacons_mac_address_key ON public.beacons USING btree (mac_address);

CREATE UNIQUE INDEX beacons_pkey ON public.beacons USING btree (id);

CREATE INDEX idx_beacons_venue_id ON public.beacons USING btree (venue_id);

CREATE INDEX idx_item_translations_item ON public.item_translations USING btree (item_id);

CREATE INDEX idx_item_translations_last ON public.item_translations USING btree (item_id, language, created_at DESC);

CREATE INDEX idx_items_beacon_id ON public.items USING btree (beacon_id);

CREATE INDEX idx_items_source_language ON public.items USING btree (source_language);

CREATE INDEX idx_items_venue_id ON public.items USING btree (venue_id);

CREATE INDEX idx_languages_active ON public.languages USING btree (is_active);

CREATE INDEX idx_partner_languages_code ON public.partner_languages USING btree (code);

CREATE INDEX idx_partner_languages_partner ON public.partner_languages USING btree (partner_id);

CREATE INDEX idx_user_roles_partner_id ON public.user_roles USING btree (partner_id);

CREATE INDEX idx_venues_partner_id ON public.venues USING btree (partner_id);

CREATE UNIQUE INDEX item_translations_pkey ON public.item_translations USING btree (id);

CREATE UNIQUE INDEX items_pkey ON public.items USING btree (id);

CREATE UNIQUE INDEX languages_pkey ON public.languages USING btree (code);

CREATE UNIQUE INDEX partner_languages_pkey ON public.partner_languages USING btree (partner_id, code);

CREATE UNIQUE INDEX partners_pkey ON public.partners USING btree (id);

CREATE UNIQUE INDEX uq_item_translations_one_active ON public.item_translations USING btree (item_id, language) WHERE (is_active = true);

CREATE INDEX user_partners_partner_id_idx ON public.user_partners USING btree (partner_id);

CREATE UNIQUE INDEX user_partners_pkey ON public.user_partners USING btree (user_id, partner_id);

CREATE UNIQUE INDEX user_roles_pkey ON public.user_roles USING btree (user_id);

CREATE UNIQUE INDEX venues_pkey ON public.venues USING btree (id);

alter table "public"."beacons" add constraint "beacons_pkey" PRIMARY KEY using index "beacons_pkey";

alter table "public"."item_translations" add constraint "item_translations_pkey" PRIMARY KEY using index "item_translations_pkey";

alter table "public"."items" add constraint "items_pkey" PRIMARY KEY using index "items_pkey";

alter table "public"."languages" add constraint "languages_pkey" PRIMARY KEY using index "languages_pkey";

alter table "public"."partner_languages" add constraint "partner_languages_pkey" PRIMARY KEY using index "partner_languages_pkey";

alter table "public"."partners" add constraint "partners_pkey" PRIMARY KEY using index "partners_pkey";

alter table "public"."user_partners" add constraint "user_partners_pkey" PRIMARY KEY using index "user_partners_pkey";

alter table "public"."user_roles" add constraint "user_roles_pkey" PRIMARY KEY using index "user_roles_pkey";

alter table "public"."venues" add constraint "venues_pkey" PRIMARY KEY using index "venues_pkey";

alter table "public"."beacons" add constraint "beacons_battery_level_check" CHECK (((battery_level >= 0) AND (battery_level <= 100))) not valid;

alter table "public"."beacons" validate constraint "beacons_battery_level_check";

alter table "public"."beacons" add constraint "beacons_mac_address_key" UNIQUE using index "beacons_mac_address_key";

alter table "public"."beacons" add constraint "beacons_major_check" CHECK (((major >= 0) AND (major <= 65535))) not valid;

alter table "public"."beacons" validate constraint "beacons_major_check";

alter table "public"."beacons" add constraint "beacons_minor_check" CHECK (((minor >= 0) AND (minor <= 65535))) not valid;

alter table "public"."beacons" validate constraint "beacons_minor_check";

alter table "public"."beacons" add constraint "beacons_venue_id_fkey" FOREIGN KEY (venue_id) REFERENCES public.venues(id) not valid;

alter table "public"."beacons" validate constraint "beacons_venue_id_fkey";

alter table "public"."item_translations" add constraint "fk_item_translations_language" FOREIGN KEY (language) REFERENCES public.languages(code) not valid;

alter table "public"."item_translations" validate constraint "fk_item_translations_language";

alter table "public"."item_translations" add constraint "item_translations_item_id_fkey" FOREIGN KEY (item_id) REFERENCES public.items(id) ON DELETE CASCADE not valid;

alter table "public"."item_translations" validate constraint "item_translations_item_id_fkey";

alter table "public"."item_translations" add constraint "item_translations_language_check" CHECK ((char_length((language)::text) = 2)) not valid;

alter table "public"."item_translations" validate constraint "item_translations_language_check";

alter table "public"."items" add constraint "fk_items_source_language" FOREIGN KEY (source_language) REFERENCES public.languages(code) not valid;

alter table "public"."items" validate constraint "fk_items_source_language";

alter table "public"."items" add constraint "fk_items_source_language_dict" FOREIGN KEY (source_language) REFERENCES public.languages(code) not valid;

alter table "public"."items" validate constraint "fk_items_source_language_dict";

alter table "public"."items" add constraint "items_beacon_id_fkey" FOREIGN KEY (beacon_id) REFERENCES public.beacons(id) not valid;

alter table "public"."items" validate constraint "items_beacon_id_fkey";

alter table "public"."items" add constraint "items_source_language_check" CHECK ((char_length((source_language)::text) = 2)) not valid;

alter table "public"."items" validate constraint "items_source_language_check";

alter table "public"."items" add constraint "items_source_status_check" CHECK (((source_status)::text = ANY ((ARRAY['edit'::character varying, 'pending'::character varying, 'translating'::character varying, 'translated'::character varying, 'archived'::character varying])::text[]))) not valid;

alter table "public"."items" validate constraint "items_source_status_check";

alter table "public"."items" add constraint "items_venue_id_fkey" FOREIGN KEY (venue_id) REFERENCES public.venues(id) not valid;

alter table "public"."items" validate constraint "items_venue_id_fkey";

alter table "public"."partner_languages" add constraint "partner_languages_code_fkey" FOREIGN KEY (code) REFERENCES public.languages(code) not valid;

alter table "public"."partner_languages" validate constraint "partner_languages_code_fkey";

alter table "public"."partner_languages" add constraint "partner_languages_partner_id_fkey" FOREIGN KEY (partner_id) REFERENCES public.partners(id) ON DELETE CASCADE not valid;

alter table "public"."partner_languages" validate constraint "partner_languages_partner_id_fkey";

alter table "public"."user_roles" add constraint "fk_user_roles_partner" FOREIGN KEY (partner_id) REFERENCES public.partners(id) not valid;

alter table "public"."user_roles" validate constraint "fk_user_roles_partner";

alter table "public"."user_roles" add constraint "user_roles_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE not valid;

alter table "public"."user_roles" validate constraint "user_roles_user_id_fkey";

alter table "public"."venues" add constraint "venues_partner_id_fkey" FOREIGN KEY (partner_id) REFERENCES public.partners(id) not valid;

alter table "public"."venues" validate constraint "venues_partner_id_fkey";

set check_function_bodies = off;

CREATE OR REPLACE FUNCTION public.all_codes_len_2(codes text[])
 RETURNS boolean
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  c text;
begin
  if codes is null then
    return true;
  end if;

  foreach c in array codes loop
    if c is null or length(c) <> 2 then
      return false;
    end if;
  end loop;

  return true;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.can_read()
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
  select public.is_editor() or public.is_viewer()
$function$
;

CREATE OR REPLACE FUNCTION public.current_partner_id()
 RETURNS bigint
 LANGUAGE sql
 STABLE
AS $function$
  select nullif(auth.jwt() ->> 'partner_id', '')::bigint
$function$
;

CREATE OR REPLACE FUNCTION public.custom_access_token_hook(event jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
declare
  claims     jsonb;
  user_role  public.app_role;
  partner_id bigint;
begin
  claims := coalesce(event->'claims', '{}'::jsonb);

  select ur.role, ur.partner_id
    into user_role, partner_id
    from public.user_roles ur
   where ur.user_id = (event->>'user_id')::uuid;

  claims := jsonb_set(claims, '{user_role}',  coalesce(to_jsonb(user_role),  'null'::jsonb), true);
  claims := jsonb_set(claims, '{partner_id}', coalesce(to_jsonb(partner_id), 'null'::jsonb), true);

  event := jsonb_set(event, '{claims}', claims, true);
  return event;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.deactivate_item_translation(p_item_id bigint, p_language text)
 RETURNS void
 LANGUAGE sql
AS $function$
  update public.item_translations
  set is_active = false
  where item_id = p_item_id
    and language = p_language
    and is_active = true;
$function$
;

CREATE OR REPLACE FUNCTION public.enforce_target_languages_exist()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
declare
  c text;
begin
  if new.target_languages is null then
    return new;
  end if;

  foreach c in array new.target_languages loop
    if not exists (select 1 from public.languages l where l.code = c) then
      raise exception 'Invalid target language code: %', c
        using errcode = '23514';
    end if;
  end loop;

  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_all_items_for_translation(p_venue_id bigint)
 RETURNS TABLE(venue_id bigint, venue_name text, item_id bigint, title text, description text, language text, lang_code text)
 LANGUAGE sql
AS $function$
  select
    v.id as venue_id,
    v.name as venue_name,
    i.id as item_id,
    it.title,
    it.description,
    it.language,
    l.code as lang_code
  from public.items i
  join public.item_translations it
    on it.item_id = i.id
  join public.languages l
    on l.code = it.language
  join public.venues v
    on v.id = i.venue_id
  where i.venue_id = p_venue_id
    and i.source_status = 'translated'
    and it.is_active = true
  order by i.id, l.sort_order;
$function$
;

CREATE OR REPLACE FUNCTION public.get_all_partners()
 RETURNS SETOF public.partners
 LANGUAGE sql
AS $function$
  select *
  from public.partners;
$function$
;

CREATE OR REPLACE FUNCTION public.get_beacons(p_venue_id bigint)
 RETURNS TABLE(id bigint, venue_id bigint, mac_address text, tx_power smallint, major smallint, minor smallint, battery_level smallint, last_battery_replacement date, configuration jsonb)
 LANGUAGE sql
 STABLE
AS $function$
  select
    b.id,
    b.venue_id,
    b.mac_address::text,
    b.tx_power::smallint,
    b.major::smallint,
    b.minor::smallint,
    b.battery_level::smallint,
    b.last_battery_replacement,
    b.configuration
  from public.beacons b
  where b.venue_id = p_venue_id
  order by b.id;
$function$
;

CREATE OR REPLACE FUNCTION public.get_item(p_venue_id bigint, p_beacon_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  select jsonb_build_object(
    'item_id', i.id,
    'venue_id', i.venue_id,
    'beacon_id', i.beacon_id,
    'source_language', i.source_language,
    'source_status', i.source_status,
    'created_at', i.created_at,
    'translation', jsonb_build_object(
      'id', it.id,
      'language', it.language,
      'title', it.title,
      'description', it.description,
      'created_at', it.created_at
    )
  )
  from public.items i
  join public.item_translations it
    on it.item_id = i.id
   and it.language = i.source_language
  where i.venue_id = p_venue_id
    and i.beacon_id = p_beacon_id
    and it.is_active = true
  order by it.created_at desc
  limit 1;
$function$
;

CREATE OR REPLACE FUNCTION public.get_item_translation(p_item_id bigint, p_language text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  select jsonb_build_object(
    'id', it.id,
    'item_id', it.item_id,
    'language', it.language,
    'title', it.title,
    'description', it.description,
    'created_at', it.created_at,
    'is_active', it.is_active
  )
  from public.item_translations it
  where it.item_id = p_item_id
    and it.language = p_language
    and it.is_active = true
  order by it.created_at desc
  limit 1;
$function$
;

CREATE OR REPLACE FUNCTION public.get_partner()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  select jsonb_build_object(
    'full_name', p.full_name,
    'address_street_name', p.address_street_name,
    'address_number', p.address_number,
    'email', p.email,
    'phone', p.phone,
    'postal_code', p.address_postal_code
  )
  from public.partners p
  where public.can_read()
    and public.current_partner_id() is not null
    and p.id = public.current_partner_id()
  limit 1;
$function$
;

CREATE OR REPLACE FUNCTION public.get_partner_items_for_translation(p_partner_id bigint)
 RETURNS TABLE(payload jsonb)
 LANGUAGE sql
AS $function$
  with scoped_items as (
    select i.*
    from public.items i
    join public.venues v
      on v.id = i.venue_id
    where v.partner_id = p_partner_id
      and i.source_status = 'pending'
  ),
  partner_active_langs as (
    select
      pl.code,
      l.name as language,
      l.sort_order,
      l.name as sort_name
    from public.partner_languages pl
    join public.languages l
      on l.code = pl.code
    where pl.partner_id = p_partner_id
      and pl.is_active = true
  )
  select
    jsonb_build_object(
      'item_id', i.id,
      'original_title', coalesce(it_last.title, ''),
      'original_description', coalesce(it_last.description, ''),
      'source_lang_code', i.source_language,
      'source_lang_name', ls.name,
      'target_lang', jsonb_build_object(
        'code', pal.code,
        'language', pal.language
      )
    ) as payload
  from scoped_items i
  join public.languages ls
    on ls.code = i.source_language
  left join lateral (
    select
      it.title,
      it.description
    from public.item_translations it
    where it.item_id = i.id
      and it.language = i.source_language
    order by it.created_at desc, it.id desc
    limit 1
  ) it_last
    on true
  join partner_active_langs pal
    on pal.code <> i.source_language
  order by i.id, pal.sort_order, pal.sort_name;
$function$
;

CREATE OR REPLACE FUNCTION public.get_partners()
 RETURNS SETOF public.partners
 LANGUAGE sql
AS $function$
  select *
  from public.partners;
$function$
;

CREATE OR REPLACE FUNCTION public.get_target_languages(p_item_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  with src as (
    select i.source_language as code
    from public.items i
    where i.id = p_item_id
    limit 1
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'name', l.name,
        'code', pl.code
      )
      order by l.sort_order, l.name
    ),
    '[]'::jsonb
  )
  from public.partner_languages pl
  join public.languages l on l.code = pl.code
  where pl.is_active = true
    and pl.code is distinct from (select code from src);
$function$
;

CREATE OR REPLACE FUNCTION public.get_target_languages_json(p_item_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  with src as (
    select i.source_language as code
    from public.items i
    where i.id = p_item_id
    limit 1
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'name', l.name,
        'code', pl.code
      )
      order by l.sort_order, l.name
    ),
    '[]'::jsonb
  )
  from public.partner_languages pl
  join public.languages l on l.code = pl.code
  where pl.is_active = true
    and pl.code is distinct from (select code from src);
$function$
;

CREATE OR REPLACE FUNCTION public.get_translated_items_for_venue(p_venue_id bigint)
 RETURNS TABLE(venue_id bigint, venue_name text, item_id bigint, title text, description text, language text, lang_code text)
 LANGUAGE sql
AS $function$
  select
    v.id as venue_id,
    v.name as venue_name,
    i.id as item_id,
    it.title,
    it.description,
    it.language,
    l.code as lang_code
  from public.items i
  join public.item_translations it
    on it.item_id = i.id
  join public.languages l
    on l.code = it.language
  join public.venues v
    on v.id = i.venue_id
  where i.venue_id = p_venue_id
    and i.source_status = 'translated'
    and it.is_active = true
  order by i.id, l.sort_order;
$function$
;

CREATE OR REPLACE FUNCTION public.get_venues()
 RETURNS TABLE(id bigint, partner_id bigint, name text, latitude numeric, longitude numeric, offline_package_url text)
 LANGUAGE sql
 STABLE
AS $function$
  select
    v.id,
    v.partner_id,
    v.name::text,
    v.latitude,
    v.longitude,
    v.offline_package_url::text
  from public.venues v
  order by v.id;
$function$
;

CREATE OR REPLACE FUNCTION public.get_venues_by_current(p_limit integer DEFAULT 10, p_is_current boolean DEFAULT false)
 RETURNS SETOF public.venues
 LANGUAGE sql
AS $function$
  select *
  from public.venues
  where is_current = p_is_current
  limit p_limit;
$function$
;

CREATE OR REPLACE FUNCTION public.is_editor()
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
  select (auth.jwt() ->> 'user_role') = 'editor'
$function$
;

CREATE OR REPLACE FUNCTION public.is_viewer()
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
  select (auth.jwt() ->> 'user_role') = 'viewer'
$function$
;

CREATE OR REPLACE FUNCTION public.replace_item_translation(p_item_id bigint, p_language text, p_title text, p_description text, p_created_by text DEFAULT 'n8n_translator'::text)
 RETURNS public.item_translations
 LANGUAGE plpgsql
AS $function$
declare
  v_row public.item_translations;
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
    p_created_by,
    true
  )
  returning * into v_row;

  return v_row;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.set_current_venue(p_venue_id bigint)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
begin
  if not exists (
    select 1
    from public.venues
    where id = p_venue_id
  ) then
    raise exception 'Venue with id % does not exist', p_venue_id;
  end if;

  update public.venues
  set is_current = false
  where is_current = true;

  update public.venues
  set is_current = true
  where id = p_venue_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.set_item(p_item_id bigint, p_title text, p_description text)
 RETURNS TABLE(id bigint, item_id bigint, language text, title text, description text, created_at timestamp with time zone, is_active boolean)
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
         created_by = 1
   where it.item_id = p_item_id
     and it.language = v_lang
     and it.is_active = true;

  return query
  insert into public.item_translations (
    item_id, language, title, description,
    is_active, created_at, created_by
  )
  values (
    p_item_id, v_lang, p_title, p_description,
    true, now(), 1
  )
  returning
    id, item_id, language, title, description, created_at, is_active;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.set_item_translated(p_item_id bigint)
 RETURNS void
 LANGUAGE sql
AS $function$update public.items
  set
    source_status = 'translated',
    changed_by = 'n8n_worker'
  where id = p_item_id;$function$
;

CREATE OR REPLACE FUNCTION public.set_item_translating(p_item_id bigint)
 RETURNS void
 LANGUAGE sql
AS $function$
  update public.items
  set
    source_status = 'translating',
    changed_by = 'n8n_worker'
  where id = p_item_id;
$function$
;

CREATE OR REPLACE FUNCTION public.set_venue_current_status(p_venue_id bigint, p_is_current boolean)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
begin
  if not exists (
    select 1
    from public.venues
    where id = p_venue_id
  ) then
    raise exception 'Venue with id % does not exist', p_venue_id;
  end if;

  update public.venues
  set is_current = p_is_current
  where id = p_venue_id;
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

grant delete on table "public"."beacons" to "authenticated";

grant insert on table "public"."beacons" to "authenticated";

grant references on table "public"."beacons" to "authenticated";

grant select on table "public"."beacons" to "authenticated";

grant trigger on table "public"."beacons" to "authenticated";

grant truncate on table "public"."beacons" to "authenticated";

grant update on table "public"."beacons" to "authenticated";

grant delete on table "public"."beacons" to "service_role";

grant insert on table "public"."beacons" to "service_role";

grant references on table "public"."beacons" to "service_role";

grant select on table "public"."beacons" to "service_role";

grant trigger on table "public"."beacons" to "service_role";

grant truncate on table "public"."beacons" to "service_role";

grant update on table "public"."beacons" to "service_role";

grant delete on table "public"."item_translations" to "app_full_access";

grant insert on table "public"."item_translations" to "app_full_access";

grant references on table "public"."item_translations" to "app_full_access";

grant select on table "public"."item_translations" to "app_full_access";

grant trigger on table "public"."item_translations" to "app_full_access";

grant truncate on table "public"."item_translations" to "app_full_access";

grant update on table "public"."item_translations" to "app_full_access";

grant delete on table "public"."item_translations" to "authenticated";

grant insert on table "public"."item_translations" to "authenticated";

grant references on table "public"."item_translations" to "authenticated";

grant select on table "public"."item_translations" to "authenticated";

grant trigger on table "public"."item_translations" to "authenticated";

grant truncate on table "public"."item_translations" to "authenticated";

grant update on table "public"."item_translations" to "authenticated";

grant delete on table "public"."item_translations" to "service_role";

grant insert on table "public"."item_translations" to "service_role";

grant references on table "public"."item_translations" to "service_role";

grant select on table "public"."item_translations" to "service_role";

grant trigger on table "public"."item_translations" to "service_role";

grant truncate on table "public"."item_translations" to "service_role";

grant update on table "public"."item_translations" to "service_role";

grant delete on table "public"."items" to "app_full_access";

grant insert on table "public"."items" to "app_full_access";

grant references on table "public"."items" to "app_full_access";

grant select on table "public"."items" to "app_full_access";

grant trigger on table "public"."items" to "app_full_access";

grant truncate on table "public"."items" to "app_full_access";

grant update on table "public"."items" to "app_full_access";

grant delete on table "public"."items" to "authenticated";

grant insert on table "public"."items" to "authenticated";

grant references on table "public"."items" to "authenticated";

grant select on table "public"."items" to "authenticated";

grant trigger on table "public"."items" to "authenticated";

grant truncate on table "public"."items" to "authenticated";

grant update on table "public"."items" to "authenticated";

grant delete on table "public"."items" to "service_role";

grant insert on table "public"."items" to "service_role";

grant references on table "public"."items" to "service_role";

grant select on table "public"."items" to "service_role";

grant trigger on table "public"."items" to "service_role";

grant truncate on table "public"."items" to "service_role";

grant update on table "public"."items" to "service_role";

grant delete on table "public"."languages" to "app_full_access";

grant insert on table "public"."languages" to "app_full_access";

grant references on table "public"."languages" to "app_full_access";

grant select on table "public"."languages" to "app_full_access";

grant trigger on table "public"."languages" to "app_full_access";

grant truncate on table "public"."languages" to "app_full_access";

grant update on table "public"."languages" to "app_full_access";

grant delete on table "public"."languages" to "authenticated";

grant insert on table "public"."languages" to "authenticated";

grant references on table "public"."languages" to "authenticated";

grant select on table "public"."languages" to "authenticated";

grant trigger on table "public"."languages" to "authenticated";

grant truncate on table "public"."languages" to "authenticated";

grant update on table "public"."languages" to "authenticated";

grant delete on table "public"."languages" to "service_role";

grant insert on table "public"."languages" to "service_role";

grant references on table "public"."languages" to "service_role";

grant select on table "public"."languages" to "service_role";

grant trigger on table "public"."languages" to "service_role";

grant truncate on table "public"."languages" to "service_role";

grant update on table "public"."languages" to "service_role";

grant delete on table "public"."partner_languages" to "app_full_access";

grant insert on table "public"."partner_languages" to "app_full_access";

grant references on table "public"."partner_languages" to "app_full_access";

grant select on table "public"."partner_languages" to "app_full_access";

grant trigger on table "public"."partner_languages" to "app_full_access";

grant truncate on table "public"."partner_languages" to "app_full_access";

grant update on table "public"."partner_languages" to "app_full_access";

grant delete on table "public"."partner_languages" to "authenticated";

grant insert on table "public"."partner_languages" to "authenticated";

grant references on table "public"."partner_languages" to "authenticated";

grant select on table "public"."partner_languages" to "authenticated";

grant trigger on table "public"."partner_languages" to "authenticated";

grant truncate on table "public"."partner_languages" to "authenticated";

grant update on table "public"."partner_languages" to "authenticated";

grant delete on table "public"."partner_languages" to "service_role";

grant insert on table "public"."partner_languages" to "service_role";

grant references on table "public"."partner_languages" to "service_role";

grant select on table "public"."partner_languages" to "service_role";

grant trigger on table "public"."partner_languages" to "service_role";

grant truncate on table "public"."partner_languages" to "service_role";

grant update on table "public"."partner_languages" to "service_role";

grant delete on table "public"."partners" to "app_full_access";

grant insert on table "public"."partners" to "app_full_access";

grant references on table "public"."partners" to "app_full_access";

grant select on table "public"."partners" to "app_full_access";

grant trigger on table "public"."partners" to "app_full_access";

grant truncate on table "public"."partners" to "app_full_access";

grant update on table "public"."partners" to "app_full_access";

grant references on table "public"."partners" to "authenticated";

grant select on table "public"."partners" to "authenticated";

grant trigger on table "public"."partners" to "authenticated";

grant truncate on table "public"."partners" to "authenticated";

grant delete on table "public"."partners" to "service_role";

grant insert on table "public"."partners" to "service_role";

grant references on table "public"."partners" to "service_role";

grant select on table "public"."partners" to "service_role";

grant trigger on table "public"."partners" to "service_role";

grant truncate on table "public"."partners" to "service_role";

grant update on table "public"."partners" to "service_role";

grant delete on table "public"."user_partners" to "app_full_access";

grant insert on table "public"."user_partners" to "app_full_access";

grant references on table "public"."user_partners" to "app_full_access";

grant select on table "public"."user_partners" to "app_full_access";

grant trigger on table "public"."user_partners" to "app_full_access";

grant truncate on table "public"."user_partners" to "app_full_access";

grant update on table "public"."user_partners" to "app_full_access";

grant delete on table "public"."user_partners" to "service_role";

grant insert on table "public"."user_partners" to "service_role";

grant references on table "public"."user_partners" to "service_role";

grant select on table "public"."user_partners" to "service_role";

grant trigger on table "public"."user_partners" to "service_role";

grant truncate on table "public"."user_partners" to "service_role";

grant update on table "public"."user_partners" to "service_role";

grant select on table "public"."user_partners" to "supabase_auth_admin";

grant delete on table "public"."user_roles" to "app_full_access";

grant insert on table "public"."user_roles" to "app_full_access";

grant references on table "public"."user_roles" to "app_full_access";

grant select on table "public"."user_roles" to "app_full_access";

grant trigger on table "public"."user_roles" to "app_full_access";

grant truncate on table "public"."user_roles" to "app_full_access";

grant update on table "public"."user_roles" to "app_full_access";

grant delete on table "public"."user_roles" to "service_role";

grant insert on table "public"."user_roles" to "service_role";

grant references on table "public"."user_roles" to "service_role";

grant select on table "public"."user_roles" to "service_role";

grant trigger on table "public"."user_roles" to "service_role";

grant truncate on table "public"."user_roles" to "service_role";

grant update on table "public"."user_roles" to "service_role";

grant select on table "public"."user_roles" to "supabase_auth_admin";

grant delete on table "public"."venues" to "app_full_access";

grant insert on table "public"."venues" to "app_full_access";

grant references on table "public"."venues" to "app_full_access";

grant select on table "public"."venues" to "app_full_access";

grant trigger on table "public"."venues" to "app_full_access";

grant truncate on table "public"."venues" to "app_full_access";

grant update on table "public"."venues" to "app_full_access";

grant delete on table "public"."venues" to "authenticated";

grant insert on table "public"."venues" to "authenticated";

grant references on table "public"."venues" to "authenticated";

grant select on table "public"."venues" to "authenticated";

grant trigger on table "public"."venues" to "authenticated";

grant truncate on table "public"."venues" to "authenticated";

grant update on table "public"."venues" to "authenticated";

grant delete on table "public"."venues" to "service_role";

grant insert on table "public"."venues" to "service_role";

grant references on table "public"."venues" to "service_role";

grant select on table "public"."venues" to "service_role";

grant trigger on table "public"."venues" to "service_role";

grant truncate on table "public"."venues" to "service_role";

grant update on table "public"."venues" to "service_role";


  create policy "beacons_delete"
  on "public"."beacons"
  as permissive
  for delete
  to authenticated
using ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = beacons.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "beacons_insert"
  on "public"."beacons"
  as permissive
  for insert
  to authenticated
with check ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = beacons.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "beacons_read"
  on "public"."beacons"
  as permissive
  for select
  to authenticated
using ((public.can_read() AND (public.current_partner_id() IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = beacons.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "beacons_update"
  on "public"."beacons"
  as permissive
  for update
  to authenticated
using ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = beacons.venue_id) AND (v.partner_id = public.current_partner_id()))))))
with check ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = beacons.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "test_authenticated_all"
  on "public"."beacons"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "item_translations_delete"
  on "public"."item_translations"
  as permissive
  for delete
  to authenticated
using ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM (public.items i
     JOIN public.venues v ON ((v.id = i.venue_id)))
  WHERE ((i.id = item_translations.item_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "item_translations_insert"
  on "public"."item_translations"
  as permissive
  for insert
  to authenticated
with check ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM (public.items i
     JOIN public.venues v ON ((v.id = i.venue_id)))
  WHERE ((i.id = item_translations.item_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "item_translations_read"
  on "public"."item_translations"
  as permissive
  for select
  to authenticated
using ((public.can_read() AND (public.current_partner_id() IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM (public.items i
     JOIN public.venues v ON ((v.id = i.venue_id)))
  WHERE ((i.id = item_translations.item_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "item_translations_update"
  on "public"."item_translations"
  as permissive
  for update
  to authenticated
using ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM (public.items i
     JOIN public.venues v ON ((v.id = i.venue_id)))
  WHERE ((i.id = item_translations.item_id) AND (v.partner_id = public.current_partner_id()))))))
with check ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM (public.items i
     JOIN public.venues v ON ((v.id = i.venue_id)))
  WHERE ((i.id = item_translations.item_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "test_authenticated_all"
  on "public"."item_translations"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "items_delete"
  on "public"."items"
  as permissive
  for delete
  to authenticated
using ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = items.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "items_insert"
  on "public"."items"
  as permissive
  for insert
  to authenticated
with check ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = items.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "items_read"
  on "public"."items"
  as permissive
  for select
  to authenticated
using ((public.can_read() AND (public.current_partner_id() IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = items.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "items_update"
  on "public"."items"
  as permissive
  for update
  to authenticated
using ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = items.venue_id) AND (v.partner_id = public.current_partner_id()))))))
with check ((public.is_editor() AND (EXISTS ( SELECT 1
   FROM public.venues v
  WHERE ((v.id = items.venue_id) AND (v.partner_id = public.current_partner_id()))))));



  create policy "test_authenticated_all"
  on "public"."items"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "languages_delete"
  on "public"."languages"
  as permissive
  for delete
  to authenticated
using (public.is_editor());



  create policy "languages_insert"
  on "public"."languages"
  as permissive
  for insert
  to authenticated
with check (public.is_editor());



  create policy "languages_read"
  on "public"."languages"
  as permissive
  for select
  to authenticated
using (public.can_read());



  create policy "languages_update"
  on "public"."languages"
  as permissive
  for update
  to authenticated
using (public.is_editor())
with check (public.is_editor());



  create policy "test_authenticated_all"
  on "public"."languages"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "partner_languages_delete"
  on "public"."partner_languages"
  as permissive
  for delete
  to authenticated
using ((public.is_editor() AND (partner_id = public.current_partner_id())));



  create policy "partner_languages_insert"
  on "public"."partner_languages"
  as permissive
  for insert
  to authenticated
with check ((public.is_editor() AND (partner_id = public.current_partner_id())));



  create policy "partner_languages_read"
  on "public"."partner_languages"
  as permissive
  for select
  to authenticated
using ((public.can_read() AND (public.current_partner_id() IS NOT NULL) AND (partner_id = public.current_partner_id())));



  create policy "partner_languages_update"
  on "public"."partner_languages"
  as permissive
  for update
  to authenticated
using ((public.is_editor() AND (partner_id = public.current_partner_id())))
with check ((public.is_editor() AND (partner_id = public.current_partner_id())));



  create policy "test_authenticated_all"
  on "public"."partner_languages"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "partners_read"
  on "public"."partners"
  as permissive
  for select
  to authenticated
using ((public.can_read() AND (public.current_partner_id() IS NOT NULL) AND (id = public.current_partner_id())));



  create policy "test_authenticated_all"
  on "public"."partners"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "Allow auth admin to read user partners"
  on "public"."user_partners"
  as permissive
  for select
  to supabase_auth_admin
using (true);



  create policy "test_authenticated_all"
  on "public"."user_partners"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "Allow auth admin to read user roles"
  on "public"."user_roles"
  as permissive
  for select
  to supabase_auth_admin
using (true);



  create policy "test_authenticated_all"
  on "public"."user_roles"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "test_authenticated_all"
  on "public"."venues"
  as permissive
  for all
  to authenticated
using (true)
with check (true);



  create policy "venues_delete"
  on "public"."venues"
  as permissive
  for delete
  to authenticated
using ((public.is_editor() AND (partner_id = public.current_partner_id())));



  create policy "venues_insert"
  on "public"."venues"
  as permissive
  for insert
  to authenticated
with check ((public.is_editor() AND (partner_id = public.current_partner_id())));



  create policy "venues_read"
  on "public"."venues"
  as permissive
  for select
  to authenticated
using ((public.can_read() AND (public.current_partner_id() IS NOT NULL) AND (partner_id = public.current_partner_id())));



  create policy "venues_update"
  on "public"."venues"
  as permissive
  for update
  to authenticated
using ((public.is_editor() AND (partner_id = public.current_partner_id())))
with check ((public.is_editor() AND (partner_id = public.current_partner_id())));



  create policy "Give users authenticated access to folder 1liowvs_0"
  on "storage"."objects"
  as permissive
  for select
  to authenticated
using (((bucket_id = 'zipped_venue_content'::text) AND (auth.role() = 'authenticated'::text)));



  create policy "scio-app-policy 1liowvs_0"
  on "storage"."objects"
  as permissive
  for select
  to anon
using (((bucket_id = 'scio-app-policy'::text) AND (name ~~ '%.zip'::text)));



