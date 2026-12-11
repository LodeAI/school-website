# Status

## 2026-12-11: geen dagelijkse opvangmelding, Opvang eerst

- Dagelijkse melding (wie is er in de opvang, 15u15 en woensdag 11u30) weggehaald: cron-taken en functie weg op Supabase (migratie `20261211120000_geen_dagelijkse_opvangmelding.sql`, via de beheer-API). Nagekeken: 0 cron-taken, functie bestaat niet meer. De melding bij een nieuwe inzending verandert niet.
- Ouderpagina: tabblad Opvang staat eerst en is open na de achternaamcontrole (`index.html`, `js/ouder.js`).
- Leerkrachtensite op v1.6 gezet (alleen het nummer, op vraag van Lode), zodat op de iPhone te zien is dat de nieuwe versie draait.
- Getest in headless Chrome op 390 px, demomodus: Opvang open bij binnenkomst, wisselen heen en terug, geen consolefouten, geen horizontale scroll.

**Open:** niets.

## 2026-12-01, avond: opvang een week op voorhand, niets meer weghalen

Lode paste de regels van eerder vandaag aan (zie BESLISSINGEN.md, 2026-12-01 later): opvang voor een week invullen tot en met de zondag ervoor, verstuurde opvangdagen en maaltijden nooit meer weghalen of leegmaken.

- Pagina (`js/ouder.js`, teksten in zeven talen), demo (`js/api.js`) en database (migratie `20261201200000_opvang_week_ervoor_niets_weghalen.sql`, uitgevoerd via de beheer-API).
- Getest in headless Chrome op 390 px, demomodus: dagen van deze week grijs, verstuurde opvangdag blijft staan met toast, niet verstuurde dag kan weer uit, maaltijden "Leegmaken" laat een verstuurde dag staan, andere maaltijd kiezen gaat; geen consolefouten. Op Supabase in een teruggedraaide transactie: weghalen geweigerd, dagen van de lopende week blijven ongemoeid.

**Later die avond:** een verstuurde maaltijddag ligt volledig vast, ook geen andere keuze (Lode). Getest in demo en op Supabase in een teruggedraaide transactie: wisselen en leegmaken geweigerd, een lege dag erbij gaat.

**Open:** eerste opvangmelding woensdag 2 december 11u30 (zie hieronder).

## 2026-12-01: opvang weghalen tot een week voordien, dagelijkse opvangmelding

Lode: opvang invullen blijft kunnen tot de dag zelf, maar aangeduide dagen weghalen niet meer in de week ervoor; en om 15u15 een melding met de kinderen die die dag in de opvang zijn. Keuzes: zie BESLISSINGEN.md (2026-12-01).

- Ouderpagina (`js/ouder.js`, teksten in alle zeven talen in `js/teksten.js`), demo (`js/api.js`) en database (migratie `20261201120000_opvang_weghalen_en_melding.sql`, uitgevoerd via de beheer-API) volgen dezelfde regel: weghalen tot en met 7 dagen voordien.
- Melding: pg_cron in Supabase, functie `privaat.opvang_melding`, Edge Function `melding` uitgerold met een tak `opvang`. Leerkrachtapp v1.5: een tik op die melding springt niet naar Kinderen.
- Getest in headless Chrome op 390 px, demomodus: verstuurde dag binnen de week blijft staan met toast, dag over 7 dagen kan weg, "Geen opvang" laat de vastgezette dagen staan, de demo-API weigert, geen consolefouten, geen horizontale scroll. Op Supabase: regel staat in de functie, beide cron-taken actief (cron rekent in GMT), `privaat.opvang_melding()` draait zonder fout buiten het uur en stuurt dan niets.

**Open:** de eerste echte melding komt woensdag 2 december om 11u30 (als er kinderen ingeschreven zijn). Niet vooraf getest om de leerkracht geen valse melding te sturen. Nakijken: `select * from cron.job_run_details order by start_time desc limit 5`.

## 2026-11-24: tabblad Opvang voor de leerkracht

Lode: een apart tabblad waar de leerkracht in één oogopslag ziet welke kinderen vandaag in de opvang zijn, als maandoverzicht met vandaag omcirkeld.

- Gebouwd in `js/leerkracht.js` (`schermOpvang`), `js/api.js` (`opvangOverzicht`, Supabase en demo), `leerkracht/index.html` (tab) en `css/stijl.css`. Geen databasewijziging: de leerkracht mocht de tabel `opvang` al lezen. Versie v1.4.
- Getest in headless Chrome op 390 px, demomodus, licht en donker: geen consolefouten, geen horizontale scroll, alle vijf tabs passen, lege dag toont "Niemand ingeschreven.", woensdag "tot 14u".

**Open:** Lode bekijkt het op de iPhone (v1.4 onderaan) met de echte gegevens.

## 2026-11-08: site laadde geen gegevens

Lode: konijnenklas.lvit.be laadt de gegevens niet. **Oorzaak:** het gratis Supabase-project stond op `INACTIVE`. Supabase pauzeert een gratis project na een week zonder verkeer (laatste gebruik rond 25 oktober).

- **Hersteld** via de beheer-API (`POST /v1/projects/nhpfvjkptfghldibteer/restore`), na een paar minuten `ACTIVE_HEALTHY`. Geen gegevens verloren: `ouder_klassen` en `ouder_kinderen` geven de Konijnenklas en 9 kinderen.
- **Voorkomen:** GitHub Action `.github/workflows/supabase-wakker.yml` roept elke dag om 06.17 UTC `ouder_klassen` aan met de publieke sleutel. Mislukt de ping, dan faalt de Action en mailt GitHub. Met de hand starten kan op GitHub via Actions, "Run workflow" (niet vanaf de Mac: beide tokens geven 403). Ze draait ook bij elke push die het eigen bestand wijzigt. Let op: GitHub zet geplande Actions uit in een repo zonder commits gedurende 60 dagen; dan komt er een mail om ze weer aan te zetten.
- Staat het project toch weer stil: dashboard van Supabase, "Restore project", of de API-opdracht hierboven met het token uit de sleutelhanger (`supabase-school`).

**Open:** niets. Eerste run van de Action (bij de push van 32b5c53) groen, Supabase gaf HTTP 200.

## 2026-10-25, avond: opgelost

Lode: geen rood bolletje op het icoon bij een nieuwe inzending, en telkens opnieuw moeten inloggen als leerkracht. **Volgens Lode werkt alles nu (meldingen, bolletje, aangemeld blijven).**

- **Meldingen en bolletje:** gewoon pushformaat naar de service worker, met `app_badge` = aantal inzendingen sinds de app laatst open was (tabel `leerkracht_geopend`, migratie `20261025160000_leerkracht_geopend.sql`). Declarative web push geprobeerd en teruggedraaid: daarmee kwam op de iPhone niets aan (zie BESLISSINGEN.md).
- **Versienummer** onderaan de leerkrachtenpagina, nu `v1.3` (`VERSIE` in `js/leerkracht.js`, verhogen bij elke wijziging).
- **Aangemeld blijven:** afmelden geldt alleen voor dat toestel. Lode heeft de sessie-instellingen in Supabase zelf nagekeken. Ter info: de beheer-API gaf daarna nog `refresh_token_rotation_enabled: true` met een hergebruikvenster van 10 seconden. Wordt de leerkracht toch weer afgemeld, dan is dat de eerste plek om te kijken.

**Open:** niets.

## 2026-10-25

**Live** op https://konijnenklas.lvit.be/ (ouders) en https://konijnenklas.lvit.be/leerkracht/ (leerkracht), GitHub Pages vanaf `main` van `LodeAI/school-website`.

**Vandaag gebouwd, getest en gepusht:**

- Copyrightregel onderaan elke pagina, "© <jaar> Lode Verschelde", de naam linkt naar lvit.be (d75ced6).
- Taalknop op de ouderpagina (bf3d78d, Duits erbij in 37bff3a): NL (standaard), EN, FR, DE, ES, IT en KO. Knop rechtsboven naast de themaknop met alleen de code; een tik opent de keuzelijst van het toestel. Onthouden per toestel in de cookie `taal`, niet per kind. De leerkrachtensite, de database en de meldingen naar de leerkracht blijven Nederlands. Werking en opbouw: zie CLAUDE.md (punt "Taal") en BESLISSINGEN.md.
  - Bestanden: `js/teksten.js` (alle teksten per taal, Nederlands is de bron, ontbrekende sleutels vallen terug op NL), `js/taal.js` (knop, cookie, `t()`, vertaling van vaste teksten met `data-t`), `js/kalender.js` en `js/thema.js` halen namen en labels uit de taal van de pagina.
  - Een tekst wijzigen of verbeteren: alleen in `js/teksten.js`. Een nieuwe taal: een object in `js/teksten.js`, de code in `TALEN` (`js/taal.js`) en in het scriptje in de `<head>` van `index.html` (regex en `lang`-tabel).
  - Getest in headless Chrome op 390 px, demomodus, alle zeven talen: geen consolefouten, geen horizontale scroll, de labels onder de dagen passen, taal blijft na herladen. De Nederlandse teksten (ook `aria-label` en `title`) zijn letter voor letter gelijk aan de versie van voor de taalknop, op beide sites.

**Open:** niets.

- Vertalingen nalezen: niet nodig, volgens Lode.
- Leerkrachtensite op het beginscherm van de iPhone, meldingen aan en testmelding: gedaan (Lode).
- Echte kinderen ingevuld: gedaan (Lode).

## 2026-10-24

**Klaar en getest in demomodus** (headless Chrome, 390 px breed, geen fouten in de console, geen horizontale scroll):

- Ouderpagina: klas en kind kiezen, achternaam controleren (hoofdletters en spaties maken niet uit), tabbladen maaltijden en opvang met hele maand, vaste weekdagen, losse dagen en per week, bevestiging bij versturen, vergrendelde maanden grijs.
- Leerkrachtensite: aanmelden, kinderlijst met zoeken en toevoegen, fiche per kind met beide kalenders en de laatste inzendingen, klasgegevens, ouderlink, wachtwoord wijzigen, vrije dagen van de school, meldingen aanzetten.

**Supabase live** (project "School Website", ref `nhpfvjkptfghldibteer`, eu-west-1, eigen account van Lode):

- Migraties uitgerold via de beheer-API (`POST /v1/projects/{ref}/database/query` met het token uit de sleutelhanger), niet via `supabase db push`: daarvoor is het databasewachtwoord nodig. Een nieuwe migratie dus ook zo uitvoeren.
- Regels getest als anonieme ouder: foute achternaam, oktober (al begonnen), woensdag, herfstvakantie, zaterdag, dag buiten de maand worden geweigerd; zelfde inhoud opnieuw versturen geeft geen melding; tabellen zijn onleesbaar voor anon.
- Registreren en anonieme aanmelding staan uit (anders zou elke nieuwe gebruiker alles mogen lezen).
- Edge Function `melding` uitgerold (`--use-api --no-verify-jwt`), geheimen gezet (VAPID, MELDING_GEHEIM, SITE_URL). De database roept ze aan na elke inzending: getest, status 200.
- Leerkrachtgebruiker `leerkracht@konijnenklas.lvit.be`; wachtwoord in de sleutelhanger (dienst `konijnenklas-leerkracht`). VAPID-privésleutel ook in de sleutelhanger (`konijnenklas-vapid-privaat`).
- Volledige doorloop lokaal tegen de echte database: ouder vult in en verstuurt, leerkracht ziet de inzendingen op de fiche, sessie blijft na herladen. Testkind daarna gewist.

**Open op 2026-10-24:** alle drie intussen gedaan (repo en GitHub Pages, iPhone-meldingen, echte kinderen); zie 2026-10-25 hierboven.
