# Endringslogg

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
