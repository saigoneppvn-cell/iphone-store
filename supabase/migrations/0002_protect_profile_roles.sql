-- Prevent users from promoting themselves by editing their profile role.
create or replace function public.prevent_self_role_change()
returns trigger language plpgsql security definer
set search_path = public
as $$
begin
  if new.role is distinct from old.role and not public.is_admin() then
    raise exception 'Only an administrator can change account roles';
  end if;
  return new;
end;
$$;

create trigger profiles_prevent_role_change
before update on public.profiles
for each row execute procedure public.prevent_self_role_change();
