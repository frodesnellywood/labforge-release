# Endringslogg

## 1.18.4 – 2027-01-01 (beta)

Må gjøres
- Oppdater hjelpeprogrammet på proxyen: uten det virker ikke domenelisten fra Domeneshop, innstramming av DMARC der og ruter med alle underadresser. Resten virker som før.
- Gi labforge lov til å lage avsendere: last ned skriptet på siden Microsoft 365 og kjør det én gang. Avsenderne du har, virker også uten.
- Vil du teste sikkerheten i Microsoft 365: slå på Maester under Plattform, og trykk «Gi tilgang» under Microsoft 365 → Maester.

Nytt
- Sikkerheten i Microsoft 365: Maester tester innstillingene hver natt og viser hva som bør rettes
- Kart og fremdrift for Microsoft 365: Se hvor funnene er og hvor alvorlige de er, om det blir bedre fra skanning til skanning, og hva som er rettet
- Varsel om svakere sikkerhet: Du får beskjed når en alvorlig test som besto før, feiler
- Status på én side: Se hva du bør gjøre noe med, fra både helse og sikkerhet, med knapper som fikser det
- Demp en sjekk: Slå av varsler for noe du vet om i en dag, uke eller måned
- Stram inn DMARC fra Domener: Velg søppelpost eller avvis for falske meldinger i ditt navn, og se først hvem andre som sender for domenet
- Domener fra registraren: Velg Domeneshop eller DigitalOcean, så hentes domenene du har der, og du tar dem i bruk med ett trykk
- Alle underadresser i én rute: Huk av når du lager ruten, så svarer appen også på kunde.dittdomene.no og alle andre navn under domenet, med ett felles sertifikat
- Legg til avsendere av e-post: Skriv adressen, så lager labforge postboksen i Microsoft 365, retter DNS og slår på signering
- Koble en app hos DigitalOcean til e-post: Velg appen og avsenderen, så legger labforge inn nøkkelen og adressen selv
- Rediger tjenester som sender e-post: Bytt navn, avsender og døgngrense uten å lage ny nøkkel
- Slett serveradresser du ikke trenger: Posten i DNS fjernes også når den ligger hos DigitalOcean
- Synology under Integrasjoner: Se volumer, disker, pakker og ventende DSM-oppdateringer på NAS-en
- Forgejo i galleriet: En kopi av alle repoene dine på GitHub hjemme, som holdes oppdatert og kan brukes når internett er nede
- OffARO Server i galleriet: Del hendelser, posisjoner og logg mellom flere som bruker OffARO-appen for radioamatører
- Ny mal for apper: Velg «App» når du lager en ny app, så er passkey, Claude-tilkobling, meny, lagring og iPhone-støtte på plass fra start
- Appstandard: Se under Systemer hvilke av appene dine som har passkey, Claude-tilkobling, iPhone-støtte, felles meny og resten på plass
- Byggesiden følger reglene til appen: Claude leser CLAUDE.md i kodelageret før den endrer noe

Endret
- Enklere meny: Fem punkter i stedet for ni, og alle får plass nederst på telefonen
- Tilkoblede tjenester i menyen: UniFi, Cisco, Synology, DigitalOcean og Microsoft 365 står under «Tilkoblet» når de er koblet til
- Navnet ditt i menyen: Navnet og initialene dine står nederst, og øverst til høyre på telefonen
- Alt du kjører på én side: Apper, tjenester og servere er samlet under Systemer, gruppert og med hvert sitt ikon
- Kortere forside: Det som haster og appene dine står først, og ressurser og aktivitet ligger i egne felt du kan åpne
- Roligere sider for Helse og Sikkerhet: Maskiner uten noe å gjøre er slått sammen, og resten av verktøyene ligger under «Mer»
- Storskjermene har samme utseende som resten: Ikonmeny til venstre, klokken nederst og mer plass til innholdet
- E-post heter nå Microsoft 365: Tjenestene står under avsenderen de bruker, siste sendinger står ved siden av, og alt legges til og redigeres i egne vinduer
- Én felles serveradresse for e-post: Tjenester bruker samme adresse uansett hvilket domene de sender fra
- Enklere å endre nettverksruter: Trykk på en rute under Nettverk for å endre tillatte IP-adresser, tilgang, mål og opplastingsgrense
- Ny app: Node, Python og statisk side ligger under «Avansert», siden de ikke følger appstandarden

Rettet
- Fjerne en enhet som er borte: En sjekk som feiler, har nå en knapp til ruten, og sjekken forsvinner straks ruten er fjernet
- Skann fra en server: «Skann» åpner skanningen med adressen fylt ut

## 1.14.1 – 2026-12-22

Nytt
- Varsel før sertifikater går ut: Helse sier fra når et sertifikat har 21 dager eller mindre igjen. Da har den automatiske fornyingen sviktet.
- Strømmen i huset på dashbordet: en smarthus-app kan vise strømflyten og elbilen på veggskjermen. Sett `HOUSE_URL` og `HOUSE_KEY` i `.env` for å slå det på; uten dem ser skjermen ut som før.
- Navn på enhetene under Sikkerhet: enheter på nettet vises med navnet fra UniFi, Proxmox eller Nettscanner, ikke bare IP-adressen. Et trykk åpner enheten i Nettscanner.
- Gi enheter egne navn: velg enheten i Nettscanner og trykk «Gi navn».
- Gateway og honeypot kjennes igjen: UniFis honeypot svarer på mange porter med vilje, og vises nå som det den er.
- Varsel om manglende sikkerhetsoppdateringer: labforge sier fra når en maskin mangler Debians eller Ubuntus pakkekilder. Før så den oppdatert ut selv om den ikke fikk noe.

Endret
- Strengere sjekk av tjenestene dine: en tjeneste vises nå som nede når adressen ikke svarer, selv om maskinen kjører. Viser den bare standardsiden til nginx eller Apache, regnes det også som nede.
- Alle apper sjekkes på adressen sin: også apper på domener som ikke er lagt inn i labforge.
- Ferske funn hver time: labforge henter nå funnene fra Wazuh og sjekker SSH og nginx på nytt hver time. Før ble Wazuh-funnene stående til noen hentet dem for hånd.
- Alder på funnene: Sikkerhet-fanen viser når det eldste funnet sist ble bekreftet.
- SSH-funn med rettelse får «Oppdater»-knapp: har Debian eller Ubuntu gitt ut en rettet pakke, kan du oppdatere den med ett trykk, og «Fiks alt» tar den med.
- Funn sjekkes på nytt etter oppdatering: når en maskin er oppdatert, eller du trykker «Analyser på nytt», leser labforge versjonen som kjører nå. Rettede funn forsvinner med en gang.

Rettet
- Helse, feil i klartekst: sjekkene viser hva som er galt med ord, ikke feilkoder.
- Wazuh på maskiner som hadde agenten fra før: agenter som hørte til en tidligere Wazuh, flyttes til den nye når du trykker «Hent nye funn». Før ble de meldt som installert uten å levere noe.
- Nettscanner, falske sårbarheter i nginx: funnene sjekkes nå mot pakken som er installert, slik SSH alt gjør.
- Slettede maskiner: funn på maskiner som ikke finnes lenger, hentes ikke lenger fra Wazuh.
- Apper uten nett etter oppdatering: blir Dockers nettverksregler borte når en maskin oppgraderes, startes Docker på nytt med en gang. Før kunne appene bli stående uten nett.
- Nettscanner, falske sårbarheter i SSH: på Debian og Ubuntu sjekkes funnene nå mot distribusjonens egne opplysninger. Det som alt er rettet i pakken, forsvinner, og det som ikke har noen rettelse ennå, telles ikke lenger som noe du må fikse.

Må gjøres
- Oppdater hjelperen på Proxmox: kjør dette som root på Proxmox-serveren: `curl -fsSL https://raw.githubusercontent.com/frodesnellywood/labforge-release/main/labforge-pve -o /usr/local/sbin/labforge-pve && chmod 750 /usr/local/sbin/labforge-pve`


## 1.8.0 – 2026-12-22

Nytt
- E-post i appene dine: på siden til en app trykker du «Koble til e-post», så får appen sin egen nøkkel og variablene den trenger for å sende. Virker for Node- og Python-apper, både med HTTP og SMTP.

Endret
- Miljøvariabler kan leses: du ser verdien mens du skriver den og etter at den er lagret. Huk av for SECURE på passord og nøkler, så skjules verdien for godt.
- Miljøvariabler fra før: de er skjult til en administrator trykker «Vis» på dem.

## 1.7.2 – 2026-12-21

Endret
- Nettscanner, enheten vises i et panel: når du trykker på en enhet, åpnes detaljene i et panel til høyre, uten at du må bla ned. Knappene «Jeg har fikset det, sjekk nå», «Godta risikoen» og «Unnta fra skanning» står øverst i panelet, før portene og funnene.

## 1.4.0 – 2026-12-17

Nytt
- Koble labforge til Claude: Claude kan lese en oversikt over belastning, helsesjekker og ruter, etter at du har godkjent det med passkey.
- Tilkoblede klienter: Min konto viser hvem som har tilgang, og du kan trekke den tilbake der.
- Widgets med Claude: be Claude lage en widget på telefonen som viser status fra labforge, for eksempel helsesjekker og belastning. Den henter tallene gjennom tilkoblingen.

Endret
- Navn og ikon: fanen i nettleseren og lenker til labforge viser «Labforge» og logoen, ikke bare adressen.

## 1.3.3 – 2026-12-14

Endret
- Sikkerhetsforslag som kort: hvert funn viser hvor fiksen hører hjemme, 1–5 korte steg med kommando å kopiere, og en «Godta»-knapp. Ingenting kjøres automatisk.

## 1.3.2 – 2026-12-13

Nytt
- Nye versjoner: vises kort og oversiktlig under Lisens og oppdatering.

## 1.3.1 – 2026-12-13

Nytt
- Ruter: «Kun lokalt» og «Åpent fra internett» hver for seg. Dra en tjeneste over for å publisere den ut.

## 1.3.0 – 2026-12-13

Nytt
- Ny app vises trinn for trinn, og «Fortsett» kjører bare det som gjenstår når noe feiler.
- Nye apper og ruter kan publiseres på dine egne domener, også på selve domenet.
- Domener kan foldes sammen; lukket viser hvert domene bare status.
- DigitalOcean-kostnader: egen fane med beløp måned for måned, fakturalinjene, og en punktliste fra Claude: hva du bør gjøre, og hva du sparer på hvert punkt.
- DigitalOcean-siden viser mer: delene i hver app med størrelse, volumer, øyeblikksbilder og reserverte IP-er.
- Switch-siden lister portene i bruk: hva som sitter der, trunk eller aksess, VLAN, hastighet og strøm.
- Switch, domener og DigitalOcean leses i bakgrunnen, så sidene svarer med en gang.
- Siden «Utstyr» er borte: UniFi og Cisco kobles til hver for seg under Integrasjoner.
- Cisco-switch: se porter, hastighet, trafikk, PoE, VLAN og hvilke enheter som sitter hvor (SG300 og lignende, bare lesing), tegnet som switchens front.
- Gjester: endre navn, og endre minne og CPU også på gjester labforge ikke har tatt over. Installasjoner fra før må oppdatere Proxmox-hjelperen.
- Integrasjoner: alt labforge er koblet til, samlet i en egen meny.
- DigitalOcean: se apper, droplets, databaser, forbruk og DNS-poster. Domener med DNS der får postene laget automatisk.
- Domener: se hvilke DNS-poster hvert domene trenger, og sjekk at de er riktige.
- Domener sjekkes når du åpner siden, og e-postporten kan publiseres derfra.
- Fiks det for meg: med DNS hos Domeneshop eller DigitalOcean lager labforge postene for publisering, SPF, DKIM og DMARC, etter at du har sett og godkjent endringen.
- Flere domener: legg til egne domener under Integrasjoner → Domener, og publiser tjenester på dem. Ligger DNS et annet sted enn hos Domeneshop, lager du CNAME-posten selv.
- E-postporten på flere adresser: én per domene. Du velger navnet selv, også fra Installer-siden.
- Backup: trykk på «Feilede kjøringer» for å se hva som gikk galt, for hvilken gjest, og hva du kan gjøre.

Rettet
- Sertifikater: labforge venter til alle navnetjenerne har DNS-posten, så utstedelsen ikke feiler på nye navn (egen nginx-proxy må ha ny hjelper).
- Publisering på domener med DNS hos DigitalOcean henter sertifikatet uten at port 80 må være åpen (egen nginx-proxy må ha ny hjelper).
- Domener: nye DNS-poster vises som riktige med en gang, og DKIM vises ikke lenger grønn når det bare er samleposten * som svarer.
- UniFi: området med utstyr velges, ikke et tomt «Default».
- Backupkjøringer med bare advarsler telles ikke lenger som feilet.
- Helsesjekken melder ikke lenger feil på samleadresser som `*.apps.dittdomene.no` fra egen proxy.

## 1.2.0 – 2026-12-12

Nytt
- Egne adresser uten nginx: labforge har nå sin egen webserver. Hver tjeneste du installerer får sin egen HTTPS-adresse med sertifikat. Pek `*.apps.dittdomene.no` til samme adresse som labforge.
- Installasjonen kan sette opp nattlig backup, og slår på det Linux-servere trenger.
- Installasjonen virker nå også på Proxmox 8.

Merk for deg som har installert før
- Den innebygde webserveren følger med nye installasjoner. En vanlig oppdatering slår den ikke på.

## 1.1.0 – 2026-12-12

Nytt
- E-post: send e-post fra tjenestene dine gjennom egen Microsoft 365, i stedet for Sendgrid. Veiviseren under Innstillinger → E-post hjelper med oppsettet hos Microsoft og i DNS, og tester hvert steg. Tjenester kan bruke Sendgrid-bibliotekene eller SMTP.
- Utstyr: under Nettverk velger du hva slags nettverksutstyr du har. Uten UniFi skjules UniFi i menyen og på dashbordet.
- Varsler: en veiviser setter opp ntfy på telefonen og sender et testvarsel.

Forbedret
- Innloggingssiden er sentrert og ryddigere.
- Plattform-siden er ryddigere, med knappene samlet i faste kolonner.

Merk for deg som har installert før
- E-post trenger en ny tjeneste i `docker-compose.yml`, som ikke kommer med en vanlig oppdatering.

## 1.0.0 – 2026-12-12

First edition
