-- 0038: beta cerrada. Mientras dure (hasta el 31 de marzo de 2027, hora del centro de México), los negocios que
-- se dan de alta en la nube empiezan en plan Negocio, para que los probadores vean todo. Después vuelven a empezar
-- en Semilla solos. Los que se crearon en la beta se quedan en Negocio hasta que se les cambie (Table editor →
-- businesses → plan). Para alargar o acortar la beta, cambiar la fecha de beta_open().

create or replace function public.beta_open()
returns boolean language sql stable set search_path = ''
as $$ select now() < timestamptz '2027-04-01 00:00:00-06' $$;

create or replace function public.create_business(p_name text, p_type text default null, p_id uuid default null)
returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  if (select auth.uid()) is null then
    raise exception 'not authenticated';
  end if;
  insert into public.businesses (id, name, business_type, plan)
    values (v_id, p_name, p_type,
            case when public.beta_open() then 'business'::public.business_plan else 'free'::public.business_plan end);
  insert into public.business_members (business_id, user_id, role)
    values (v_id, (select auth.uid()), 'owner');
  return v_id;
end;
$$;
revoke execute on function public.create_business(text, text, uuid) from public, anon;
grant  execute on function public.create_business(text, text, uuid) to authenticated;
