-- Opvang: een week invullen kan tot en met de zondag ervoor; een verstuurde opvangdag weghalen nooit.
-- Maaltijden: een verstuurde dag kan niet meer leeg, wel een andere keuze krijgen tot de maand begint.
-- Vervangt de regel "weghalen tot 7 dagen voordien" van 20261201120000.

create or replace function public.ouder_maaltijden_versturen(
  p_kind uuid, p_achternaam text, p_maanden date[], p_keuzes jsonb)
returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_school  uuid := privaat.kind_controle(p_kind, p_achternaam);
  v_vandaag date := privaat.vandaag();
  v_maand   date;
  v_einde   date;
  v_rij     record;
  v_oud     jsonb;
  v_nieuw   jsonb;
  v_namen   text[] := '{}';
  v_details jsonb := '{}';
begin
  if coalesce(cardinality(p_maanden), 0) = 0 then
    raise exception 'Er is geen maand gekozen.';
  end if;
  p_keuzes := coalesce(p_keuzes, '{}');

  foreach v_maand in array p_maanden loop
    if v_maand <> date_trunc('month', v_maand)::date or extract(month from v_maand) in (7, 8) then
      raise exception 'Ongeldige maand.';
    end if;
    if v_maand <= v_vandaag then
      raise exception '% is al begonnen en kan niet meer aangepast worden.', privaat.maandnaam(v_maand)
        using hint = 'vergrendeld';
    end if;
  end loop;

  for v_rij in select key::date as datum, value #>> '{}' as keuze from jsonb_each(p_keuzes) loop
    if not (date_trunc('month', v_rij.datum)::date = any (p_maanden)) then
      raise exception '% hoort niet bij de verstuurde maanden.', privaat.korte_dag(v_rij.datum);
    end if;
    if extract(isodow from v_rij.datum) not in (1, 2, 4, 5) or privaat.is_vrije_dag(v_school, v_rij.datum) then
      raise exception 'Op % kan je geen maaltijd kiezen.', privaat.korte_dag(v_rij.datum);
    end if;
    if v_rij.keuze is null or v_rij.keuze not in (
        'dommelen_warm', 'dommelen_vegi', 'dommelen_boterhammen', 'warm', 'vegi', 'boterhammen') then
      raise exception 'Onbekende keuze op %.', privaat.korte_dag(v_rij.datum);
    end if;
  end loop;

  -- Een verstuurde maaltijd kan niet meer leeg, wel een andere keuze krijgen (sinds 2026-12-01).
  select min(ml.datum) into v_maand from maaltijden ml
  where ml.kind_id = p_kind and date_trunc('month', ml.datum)::date = any (p_maanden)
    and not (p_keuzes ? ml.datum::text);
  if v_maand is not null then
    raise exception 'De maaltijd op % kan je niet meer leegmaken: een verstuurde dag ligt vast.', privaat.korte_dag(v_maand);
  end if;

  foreach v_maand in array (select array_agg(distinct m order by m) from unnest(p_maanden) m) loop
    v_einde := (v_maand + interval '1 month')::date;
    select coalesce(jsonb_object_agg(datum, keuze), '{}') into v_oud
    from maaltijden where kind_id = p_kind and datum >= v_maand and datum < v_einde;
    select coalesce(jsonb_object_agg(key, value), '{}') into v_nieuw
    from jsonb_each(p_keuzes) where key::date >= v_maand and key::date < v_einde;

    if v_oud is distinct from v_nieuw then
      delete from maaltijden where kind_id = p_kind and datum >= v_maand and datum < v_einde;
      insert into maaltijden (kind_id, datum, keuze)
      select p_kind, key::date, value #>> '{}' from jsonb_each(v_nieuw);
      v_namen := v_namen || privaat.maandnaam(v_maand);
      v_details := v_details || jsonb_build_object(to_char(v_maand, 'YYYY-MM'), v_nieuw);
    end if;
  end loop;

  if cardinality(v_namen) = 0 then
    return jsonb_build_object('gewijzigd', false);
  end if;
  insert into inzendingen (kind_id, soort, samenvatting, details)
  values (p_kind, 'maaltijden', 'Maaltijden ' || array_to_string(v_namen, ', '), v_details);
  return jsonb_build_object('gewijzigd', true);
end $$;

-- p_dagen: alle gekozen opvangdagen tussen p_van en p_tot. Dagen tot en met vandaag
-- liggen vast en blijven ongemoeid, wat er ook doorgestuurd wordt.
-- Sinds 2026-12-01 (tweede versie): een week invullen kan tot en met de zondag ervoor, dus alleen
-- dagen vanaf de volgende maandag veranderen; een verstuurde dag weghalen kan nooit.
create or replace function public.ouder_opvang_versturen(
  p_kind uuid, p_achternaam text, p_van date, p_tot date, p_dagen date[])
returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_school uuid := privaat.kind_controle(p_kind, p_achternaam);
  v_vanaf  date := greatest(p_van, privaat.vandaag() + 8 - extract(isodow from privaat.vandaag())::int);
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

  if cardinality(v_eraf) > 0 then
    raise exception 'Opvang op % kan je niet meer weghalen: een verstuurde dag ligt vast.', privaat.korte_dag(v_eraf[1]);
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
