# Beslissingen en open vragen

## Beslissingen (2026-10-24)

1. **Opslag en meldingen:** de leerkracht krijgt een melding op de gsm bij elke inzending of wijziging. "Kind X heeft ..." en een tik op de melding opent de fiche van kind X op de leerkrachtensite. Technische keuze: zie open vraag A.
2. **Privacy:** toestemming van de ouders is offline geregeld. Een namenlijst op de ouderpagina mag.
3. **Verificatie:** blijft zoals gevraagd. De ouder kiest voor- en achternaam uit de lijst en typt de achternaam opnieuw, zonder onderscheid tussen hoofd- en kleine letters.
4. **Leerkracht:** logt in met één eenvoudig wachtwoord, zonder e-mail.
5. **Leerkrachtensite:** een website met per kind een fiche. Een melding op de gsm linkt rechtstreeks naar die fiche.
6. **Kalender:** schoolvakanties en feestdagen worden automatisch grijs, volgens de officiële Vlaamse schoolkalender.
7. **Deadline maaltijden:** een maand kan ingevuld worden tot en met de laatste dag van de vorige maand. Ouders mogen maanden vooruit invullen, zelfs het volledige schooljaar.
8. **Opvang:** vooruit invullen mag, tot het hele schooljaar. Een dag kan aangepast worden tot en met de dag voordien. Na het versturen wordt niets grijs gemaakt of vergrendeld.
10. **Geen optie "geen maaltijd" of "afwezig".** Niet alle ouders gebruiken de site; een lege dag betekent niets.
12. **Eén school en één klas:** De Triangel, Konijnenklas. Het datamodel houdt wel rekening met meer klassen en scholen later.
13. **Woensdag:** er wordt op woensdag nooit gegeten (opvang tot 14u eet boterhammen, die vallen niet onder deze site).
14. **Woorden:** "dommelen" (middagdutje) en "vegi" zoals ze zijn. Geen bevestigingsmail.
15. **Hosting en git:** GitHub-account LodeAI, voorlopig op een github.io-adres. Later misschien `konijnenklas.lvit.be`, te beslissen na de proof of concept. Commits als Lode Verschelde met het e-mailadres van LodeAI.

## Beslissingen ronde 2 (2026-10-24)

A. **iPhone.** Supabase (eigen account van Lode, gescheiden van de Nutri-projecten) bewaart de gegevens en bewaakt de regels op de server. De leerkrachtensite is een web-app op het beginscherm die pushmeldingen krijgt (iOS 16.4 of nieuwer).
B. **Versturen vergrendelt niets.** Een maaltijdmaand ligt pas vast vanaf de eerste dag van die maand. Tot en met de laatste dag van de vorige maand kan een ouder blijven aanpassen en opnieuw versturen. Dit vervangt "greyed out na versturen" uit de brief.
C. **Twee ouders:** allebei kunnen aanpassen tot de maand begint. De laatste inzending telt.
D. **Studiedagen en andere vrije dagen van de school** voegt de leerkracht zelf toe op de beheerpagina.
E. **Opvang:** een dag aanpassen kan tot en met 23:59 de dag voordien (Belgische tijd).
F. **Openbare repo** `LodeAI/school-website` op gratis GitHub Pages. De gegevens van de kinderen staan nooit in de repo. Lode maakt de repo zelf aan.

## Afgeleide keuzes (door Claude, aan te passen)

- Eén verstuurknop per tabblad verstuurt alle gewijzigde maanden in één keer, met één melding.
- Er gaat alleen een melding uit als er echt iets veranderde. Bij opvang staat in de melding welke dagen erbij of eraf gingen.
- Een tik op een dag kiest die dag; "Losse dagen" is dus altijd mogelijk.
- Lettertype Atkinson Hyperlegible (gemaakt voor leesbaarheid), zelf gehost, niet via Google.
- Leerkracht meldt aan met alleen een wachtwoord. Onder de motorkap is dat een Supabase-gebruiker met een vast e-mailadres dat nergens getoond wordt.

## Na de eerste versie

- 2026-10-24: uitleg onder de achternaamcontrole, waarom ouders de achternaam opnieuw typen (klein lettertype, zonder zin over hoofdletters).
- 2026-10-24: lichte en donkere modus met een knop rechtsboven, bewaard in een cookie op het toestel. Standaard licht, los van de instelling van het toestel.
- 2026-10-24: bij het wisselen van tabblad met niet verstuurde wijzigingen: pop-up "Ben je zeker? Je hebt nog niet verstuurd naar de leerkracht." (Annuleren of Wisselen). Wie wisselt, verliest niets: de wijzigingen blijven staan tot de ouder terugkomt.
- 2026-10-24: rood bolletje op het icoon van de leerkrachtapp (iPhone-beginscherm) met het aantal meldingen sinds de app laatst open was. Openen zet het terug op nul.
- 2026-10-24: alle lijsten van kinderen gesorteerd op achternaam, dan voornaam, maar getoond als "Voornaam Achternaam". "Van Daele" staat dus bij de V.
- 2026-10-24: in de kinderlijst van de leerkracht een rode bol met M (maaltijden gewijzigd) of een blauwe bol met O (opvang gewijzigd) zolang de leerkracht de fiche van dat kind niet geopend heeft. Bijgehouden in de database (`inzendingen.gezien`), dus gelijk op elk toestel. Op de fiche staat "Nieuw" bij die inzendingen.
- 2026-10-24: opent de leerkracht de app terwijl er een rood bolletje op het icoon staat, dan gaat ze naar Kinderen. Een tik op een melding gaat voor en opent de fiche van dat kind.
- 2026-10-24: testgegevens gewist (maaltijden, opvang, inzendingen); kinderen, gekoppelde toestellen en de eigen studiedag van 5 maart 2027 behouden.
- 2026-10-24: ouderpagina compacter op een smartphone. De zes maaltijdkeuzes staan in een rooster (kolommen warm, vegi, boterhammen; rijen zonder en met dommelen), "Leegmaken" is een link, de maandknoppen tonen alleen de maand, de verstuurbalk plakt alleen onderaan als er iets te versturen is. Op een iPhone (390 x 664 zichtbaar) begint de kalender bij maaltijden nu op 533 px in plaats van 792 px, bij opvang op 475 px in plaats van 633 px.
- 2026-10-24: "Leegmaken" (hele maand) staat bij maaltijden in alle drie de manieren van invullen, niet meer in de keuzelijsten van Vaste dagen. Bij Losse dagen met aangetikte dagen ook "Gekozen dagen leegmaken" en "Selectie wissen".
- 2026-10-25: onderaan elke pagina "© <huidig jaar> Lode Verschelde", de naam linkt naar lvit.be in een nieuw tabblad. Het jaar zet de pagina zelf (in de HTML staat 2026 als terugval).
- 2026-10-25: taalkeuze op de ouderpagina: NL (standaard), EN, FR, ES, IT en KO (officiële code voor Koreaans, i.p.v. KR). Knop rechtsboven naast de themaknop met alleen de code, onthouden per toestel in een cookie, niet gekoppeld aan een kind. De leerkrachtensite verandert niet. Eerst was een thuistaal per kind op de fiche voorgesteld; Lode koos voor de eenvoudige knop. Alles wordt vertaald, ook de maaltijdwoorden (bv. "Nap + hot meal", "Sieste + repas chaud"). Vertalingen door Claude; Koreaans en Italiaans best eens laten nalezen door iemand die de taal spreekt.
- 2026-10-25: Duits (DE) erbij als zevende taal, met "Sie" en zelfstandige naamwoorden met hoofdletter (de melding "Hele maand: ..." verkleint de maaltijdnaam daarom per taal, niet meer in ouder.js).
- 2026-10-25: het rode bolletje op het icoon hangt niet meer alleen af van de service worker. De pushmelding gebruikt declarative web push (iOS 18.4 of nieuwer): iOS toont de melding en zet het bolletje zelf, met het getal dat de server meestuurt (`app_badge`). Dat getal is het aantal inzendingen sinds de leerkracht de app laatst opende; dat tijdstip staat in de tabel `leerkracht_geopend` en de pagina zet het bij elk openen. Andere browsers krijgen hetzelfde formaat via de service worker.
- 2026-10-25 (later): declarative web push teruggedraaid. Met dat formaat kwam op de iPhone geen enkele melding meer aan, al nam Apple ze aan. De melding gaat weer in het gewone formaat (`title`, `body`, `url`, `tag`) naar de service worker, met `app_badge` erbij: de service worker toont de melding en zet het bolletje op het hoogste van dat getal, zijn eigen teller en het aantal meldingen in het meldingencentrum.
- 2026-10-25: versienummer onderaan de leerkrachtenpagina, rechts van de naam: `© 2026 Lode Verschelde · v1.3`. Het getal is `VERSIE` in `js/leerkracht.js`; bij elke wijziging aan de leerkrachtensite verhogen, zodat op de iPhone te zien is welke code draait. Geen aparte versie van de meldingen (Lode).
- 2026-10-25: afmelden meldt alleen dat toestel af (`scope: 'local'`); andere toestellen blijven aangemeld.
- 2026-11-08: de site laadde geen gegevens omdat Supabase het gratis project na een week zonder verkeer had gepauzeerd. Hersteld via de beheer-API. Gekozen om gratis te blijven en het project wakker te houden met een dagelijkse GitHub Action (`supabase-wakker.yml`), in plaats van het betaalde plan van Supabase.
- 2026-11-24: nieuw tabblad **Opvang** op de leerkrachtensite (`#opvang`), tussen Kinderen en Klas. Een maandkalender (maandknoppen september tot juni) met vandaag omcirkeld en onder elke dag met opvang het aantal kinderen; dagen zonder kinderen tonen geen getal (minder druk), weekend en vrije dagen zijn grijs. Bij het openen staat vandaag al gekozen, dus de lijst van vandaag staat er meteen. Een tik op een dag toont de namen (gesorteerd op achternaam), een tik op een naam opent de fiche. Op woensdag staat "tot 14u" erbij. Alleen opvang, geen maaltijden (Lode). De gekozen dag krijgt een donkergroen pilletje rond het getal, zodat het niet botst met de cirkel rond vandaag. Kinderen die van de lijst gehaald zijn, tellen niet mee. Tabs op 390 px iets smaller gezet zodat "Meldingen" past. Versie v1.4.
- 2026-12-01: **opvang weghalen kan tot een week voordien.** Een dag erbij zetten blijft kunnen tot en met de dag voordien, 23:59. Een verstuurde opvangdag weghalen kan alleen tot en met 7 dagen voordien, 23:59 (opvang op donderdag 10 december: weghalen tot donderdag 3 december). Lode koos "7 dagen ervoor" boven "tot zondag ervoor". Een dag die nog niet verstuurd was, mag de ouder wel altijd weer uitzetten. Op de pagina blijft zo'n dag gewoon aan staan met een toast; "Geen opvang" of een week uitzetten laat die dagen staan. De database weigert het ook (`ouder_opvang_versturen`), de demo idem.
- 2026-12-01: **melding met wie er vandaag in de opvang is,** naar de leerkrachtapp: maandag, dinsdag, donderdag en vrijdag om 15u15, woensdag om 11u30 (opvang tot 14u; uur gekozen door Lode). Titel "Opvang vandaag (3)", op woensdag "Opvang vandaag tot 14u (3)", tekst de namen op achternaam. Geen melding op vrije dagen of als er niemand is (keuze van Claude, Lode zei er niets over). Een tik opent het tabblad Opvang met vandaag gekozen. Versie v1.5.
- 2026-12-01 (later, vervangt de regel "weghalen tot een week voordien" hierboven): **opvang een week op voorhand.** Lode: "op zondag 6 december kunnen ze ten laatste invullen tot en met vrijdag 11 december. Ze kunnen hier niets meer aan wijzigen voor die week. Ze kunnen wel al verder invullen voor de weken of maanden daarna." Een week (ma tot vr) invullen kan dus tot en met de zondag ervoor, 23:59; de lopende week ligt vast. Een verstuurde opvangdag weghalen kan **nooit**, ook niet weken op voorhand. Een dag die nog niet verstuurd was, mag de ouder wel weer uitzetten.
- 2026-12-01: **maaltijden: een verstuurde dag kan nooit meer leeg.** Lode: "ook bij maaltijden kunnen ze nooit iets verwijderen van hun ingevulde data". Een andere maaltijd kiezen op een verstuurde dag mag wel nog tot de maand begint (Claude leest "verwijderen" als leegmaken; de vraag of wisselen mag, bleef onbeantwoord). Leegmaken, "Gekozen dagen leegmaken" en "Geen maaltijd" laten verstuurde dagen staan met een toast. De database weigert het ook.
- 2026-12-01: de melding van 15u15 (woensdag 11u30): "ok" van Lode.
- 2026-12-01 (avond): **een verstuurde maaltijddag ligt volledig vast.** Lode: "Hij kan geen andere maaltijd meer kiezen voor een ingevulde maaltijddag." Dus ook geen andere keuze meer (vervangt "wel een andere keuze" hierboven). Lege dagen invullen kan nog tot de laatste dag van de vorige maand. "Hele maand" en "Vaste dagen" vullen alleen de lege dagen en tonen dan "Een verstuurde maaltijd kan je niet meer wijzigen." Migratie `20261201220000_maaltijd_ligt_vast.sql`.
- 2026-12-11: **geen dagelijkse opvangmelding meer** (vervangt de melding van 15u15 en woensdag 11u30 van 2026-12-01). Lode: "Enkel nog meldingen bij nieuw ingevulde info omtrent maaltijden en opvang." De pg_cron-taken en `privaat.opvang_melding` zijn weg (migratie `20261211120000_geen_dagelijkse_opvangmelding.sql`). De tak `opvang` in de Edge Function `melding` en de afhandeling van `#opvang` in de leerkrachtapp blijven staan maar worden niet meer gebruikt.
- 2026-12-11: **ouderpagina: Opvang eerst.** Het tabblad Opvang staat links en is open als de ouder binnenkomt; Maaltijden staat rechts.
