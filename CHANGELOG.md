# Endringslogg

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
