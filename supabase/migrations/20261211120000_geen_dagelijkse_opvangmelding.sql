-- Geen dagelijkse melding meer met wie er in de opvang is (Lode, 2026-12-11).
-- De leerkracht krijgt alleen nog een melding bij een nieuwe inzending van maaltijden of opvang.
select cron.unschedule(jobname) from cron.job where jobname in ('opvang-melding', 'opvang-melding-woensdag');
drop function if exists privaat.opvang_melding();
