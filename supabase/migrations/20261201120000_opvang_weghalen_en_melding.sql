-- Opvang: een verstuurde dag weghalen kan alleen tot en met 7 dagen voordien.
-- Elke schooldag een melding naar de leerkracht met de kinderen die vandaag in de opvang zijn:
-- maandag, dinsdag, donderdag en vrijdag om 15u15, woensdag (opvang tot 14u) om 11u30.

-- p_dagen: alle gekozen opvangdagen tussen p_van en p_tot. Dagen tot en met vandaag
-- liggen vast en blijven ongemoeid, wat er ook doorgestuurd wordt. Een verstuurde dag
-- weghalen kan alleen tot en met 7 dagen voordien (sinds 2026-12-01).
create or replace function public.ouder_opvang_versturen(
  p_kind uuid, p_achternaam text, p_van date, p_tot date, p_dagen date[])
returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_school uuid := privaat.kind_controle(p_kind, p_achternaam);
  v_vanaf  date := greatest(p_van, privaat.vandaag() + 1);
  v_dag    date;
  v_oud    date[];
  v_nieuw  date[];
  v_erbij  date[];
  v_eraf   date[];
  v_tekst  text[] := '{}';
begin
  if p_van is null or p_tot is null or p_tot - p_van > 400 then
    raise exception 'Ongeldige periode.';
  end if;
  if p_tot < v_vanaf then
    return jsonb_build_object('gewijzigd', false);
  end if;

  foreach v_dag in array coalesce(p_dagen, '{}') loop
    if v_dag between v_vanaf and p_tot
       and (extract(isodow from v_dag) > 5 or privaat.is_vrije_dag(v_school, v_dag)) then
      raise exception 'Op % is er geen opvang.', privaat.korte_dag(v_dag);
    end if;
  end loop;

  select coalesce(array_agg(datum order by datum), '{}') into v_oud
  from opvang where kind_id = p_kind and datum between v_vanaf and p_tot;
  select coalesce(array_agg(distinct d order by d), '{}') into v_nieuw
  from unnest(coalesce(p_dagen, '{}')) d where d between v_vanaf and p_tot;
  select coalesce(array_agg(d order by d), '{}') into v_erbij from unnest(v_nieuw) d where not (d = any (v_oud));
  select coalesce(array_agg(d order by d), '{}') into v_eraf  from unnest(v_oud)   d where not (d = any (v_nieuw));

  if cardinality(v_erbij) = 0 and cardinality(v_eraf) = 0 then
    return jsonb_build_object('gewijzigd', false);
  end if;

  select min(d) into v_dag from unnest(v_eraf) d where d < privaat.vandaag() + 7;
  if v_dag is not null then
    raise exception 'Opvang op % kan je niet meer weghalen: dat kan tot een week voordien.', privaat.korte_dag(v_dag);
  end if;

  delete from opvang where kind_id = p_kind and datum = any (v_eraf);
  insert into opvang (kind_id, datum) select p_kind, unnest(v_erbij);

  if cardinality(v_erbij) > 0 then v_tekst := v_tekst || ('erbij: ' || privaat.dagenlijst(v_erbij)); end if;
  if cardinality(v_eraf)  > 0 then v_tekst := v_tekst || ('eraf: '  || privaat.dagenlijst(v_eraf));  end if;
  insert into inzendingen (kind_id, soort, samenvatting, details)
  values (p_kind, 'opvang', 'Opvang ' || array_to_string(v_tekst, '; '),
          jsonb_build_object('erbij', to_jsonb(v_erbij), 'eraf', to_jsonb(v_eraf)));
  return jsonb_build_object('gewijzigd', true);
end $$;

-- ---------------------------------------------------------------------------
-- Dagelijkse melding: wie is er vandaag in de opvang?
-- ---------------------------------------------------------------------------

create extension if not exists pg_cron;

-- pg_cron rekent in UTC. De taken draaien op beide mogelijke UTC-uren (zomer- en wintertijd);
-- deze functie stuurt alleen iets als het in Brussel echt 15u15 is (woensdag 11u30).
-- Geen melding op vrije dagen of als er niemand in de opvang is.
create or replace function privaat.opvang_melding() returns void
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_nu     timestamp := now() at time zone 'Europe/Brussels';
  v_dag    date := v_nu::date;
  v_wd     int := extract(isodow from v_nu)::int;
  v_url    text := (select waarde from privaat.instellingen where sleutel = 'melding_url');
  v_geheim text := (select waarde from privaat.instellingen where sleutel = 'melding_geheim');
  v_klas   record;
begin
  if v_url is null or v_wd > 5 or extract(hour from v_nu)::int <> (case when v_wd = 3 then 11 else 15 end) then
    return;
  end if;
  for v_klas in
    select kl.id, count(*) as aantal,
           string_agg(k.voornaam || ' ' || k.achternaam, ', ' order by lower(k.achternaam), lower(k.voornaam)) as namen
    from opvang o
    join kinderen k on k.id = o.kind_id and k.actief
    join klassen kl on kl.id = k.klas_id
    where o.datum = v_dag and not privaat.is_vrije_dag(kl.school_id, v_dag)
    group by kl.id
  loop
    perform net.http_post(
      url := v_url,
      body := jsonb_build_object('opvang', jsonb_build_object(
        'titel', 'Opvang vandaag' || case when v_wd = 3 then ' tot 14u' else '' end || ' (' || v_klas.aantal || ')',
        'tekst', v_klas.namen,
        'datum', v_dag)),
      headers := jsonb_build_object('Content-Type', 'application/json', 'x-melding-geheim', v_geheim));
  end loop;
end $$;

select cron.unschedule(jobname) from cron.job where jobname in ('opvang-melding', 'opvang-melding-woensdag');
select cron.schedule('opvang-melding', '15 13,14 * * 1,2,4,5', 'select privaat.opvang_melding()');
select cron.schedule('opvang-melding-woensdag', '30 9,10 * * 3', 'select privaat.opvang_melding()');
