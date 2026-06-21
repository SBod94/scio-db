do $$
begin
  if not exists (
    select 1 from pg_roles where rolname = 'app_full_access'
  ) then
    create role app_full_access noinherit nologin;
  end if;
end
$$;

do $$
begin
  if not exists (
    select 1 from pg_roles where rolname = 'n8n'
  ) then
    create role n8n login;
  end if;
end
$$;

grant app_full_access to n8n;