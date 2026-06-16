drop policy "test_authenticated_all" on "public"."beacons";

drop policy "test_authenticated_all" on "public"."item_translations";

drop policy "test_authenticated_all" on "public"."items";

drop policy "test_authenticated_all" on "public"."languages";

drop policy "test_authenticated_all" on "public"."partner_languages";

drop policy "test_authenticated_all" on "public"."partners";

drop policy "test_authenticated_all" on "public"."user_partners";

drop policy "test_authenticated_all" on "public"."user_roles";

drop policy "test_authenticated_all" on "public"."venues";

revoke delete on table "public"."beacons" from "anon";

revoke insert on table "public"."beacons" from "anon";

revoke references on table "public"."beacons" from "anon";

revoke select on table "public"."beacons" from "anon";

revoke trigger on table "public"."beacons" from "anon";

revoke truncate on table "public"."beacons" from "anon";

revoke update on table "public"."beacons" from "anon";

revoke delete on table "public"."item_translations" from "anon";

revoke insert on table "public"."item_translations" from "anon";

revoke references on table "public"."item_translations" from "anon";

revoke select on table "public"."item_translations" from "anon";

revoke trigger on table "public"."item_translations" from "anon";

revoke truncate on table "public"."item_translations" from "anon";

revoke update on table "public"."item_translations" from "anon";

revoke delete on table "public"."items" from "anon";

revoke insert on table "public"."items" from "anon";

revoke references on table "public"."items" from "anon";

revoke select on table "public"."items" from "anon";

revoke trigger on table "public"."items" from "anon";

revoke truncate on table "public"."items" from "anon";

revoke update on table "public"."items" from "anon";

revoke delete on table "public"."languages" from "anon";

revoke insert on table "public"."languages" from "anon";

revoke references on table "public"."languages" from "anon";

revoke select on table "public"."languages" from "anon";

revoke trigger on table "public"."languages" from "anon";

revoke truncate on table "public"."languages" from "anon";

revoke update on table "public"."languages" from "anon";

revoke delete on table "public"."partner_languages" from "anon";

revoke insert on table "public"."partner_languages" from "anon";

revoke references on table "public"."partner_languages" from "anon";

revoke select on table "public"."partner_languages" from "anon";

revoke trigger on table "public"."partner_languages" from "anon";

revoke truncate on table "public"."partner_languages" from "anon";

revoke update on table "public"."partner_languages" from "anon";

revoke delete on table "public"."partners" from "anon";

revoke insert on table "public"."partners" from "anon";

revoke references on table "public"."partners" from "anon";

revoke select on table "public"."partners" from "anon";

revoke trigger on table "public"."partners" from "anon";

revoke truncate on table "public"."partners" from "anon";

revoke update on table "public"."partners" from "anon";

revoke delete on table "public"."partners" from "authenticated";

revoke insert on table "public"."partners" from "authenticated";

revoke update on table "public"."partners" from "authenticated";

revoke delete on table "public"."user_partners" from "anon";

revoke insert on table "public"."user_partners" from "anon";

revoke references on table "public"."user_partners" from "anon";

revoke select on table "public"."user_partners" from "anon";

revoke trigger on table "public"."user_partners" from "anon";

revoke truncate on table "public"."user_partners" from "anon";

revoke update on table "public"."user_partners" from "anon";

revoke delete on table "public"."user_partners" from "authenticated";

revoke insert on table "public"."user_partners" from "authenticated";

revoke references on table "public"."user_partners" from "authenticated";

revoke select on table "public"."user_partners" from "authenticated";

revoke trigger on table "public"."user_partners" from "authenticated";

revoke truncate on table "public"."user_partners" from "authenticated";

revoke update on table "public"."user_partners" from "authenticated";

revoke delete on table "public"."user_roles" from "anon";

revoke insert on table "public"."user_roles" from "anon";

revoke references on table "public"."user_roles" from "anon";

revoke select on table "public"."user_roles" from "anon";

revoke trigger on table "public"."user_roles" from "anon";

revoke truncate on table "public"."user_roles" from "anon";

revoke update on table "public"."user_roles" from "anon";

revoke delete on table "public"."user_roles" from "authenticated";

revoke insert on table "public"."user_roles" from "authenticated";

revoke references on table "public"."user_roles" from "authenticated";

revoke select on table "public"."user_roles" from "authenticated";

revoke trigger on table "public"."user_roles" from "authenticated";

revoke truncate on table "public"."user_roles" from "authenticated";

revoke update on table "public"."user_roles" from "authenticated";

revoke delete on table "public"."venues" from "anon";

revoke insert on table "public"."venues" from "anon";

revoke references on table "public"."venues" from "anon";

revoke select on table "public"."venues" from "anon";

revoke trigger on table "public"."venues" from "anon";

revoke truncate on table "public"."venues" from "anon";

revoke update on table "public"."venues" from "anon";

alter table "public"."items" drop constraint "items_source_status_check";

alter table "public"."items" add constraint "items_source_status_check" CHECK (((source_status)::text = ANY ((ARRAY['edit'::character varying, 'pending'::character varying, 'translating'::character varying, 'translated'::character varying, 'archived'::character varying])::text[]))) not valid;

alter table "public"."items" validate constraint "items_source_status_check";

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


