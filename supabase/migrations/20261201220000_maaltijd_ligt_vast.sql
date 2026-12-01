-- Maaltijden: een verstuurde dag ligt volledig vast, ook geen andere keuze meer (Lode, 2026-12-01).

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

  -- Een verstuurde maaltijd ligt vast: niet leeg en geen andere keuze meer (sinds 2026-12-01).
  select min(ml.datum) into v_maand from maaltijden ml
  where ml.kind_id = p_kind and date_trunc('month', ml.datum)::date = any (p_maanden)
    and (p_keuzes ->> ml.datum::text) is distinct from ml.keuze;
  if v_maand is not null then
    raise exception 'De maaltijd op % kan je niet meer wijzigen: een verstuurde dag ligt vast.', privaat.korte_dag(v_maand);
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
