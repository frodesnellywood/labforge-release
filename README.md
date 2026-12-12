# labforge

Kontrollflate i nettleseren for en Proxmox-hjemmelab: tjenester med ett klikk, helse, backup,
sikkerhet og lagring på ett sted.

![Dashbordet, med eksempeldata](images/dashbord.jpg)

![Galleriet med ferdige tjenester](images/galleri.jpg)

> **Tidlig versjon.** Installasjonsskriptet er ennå ikke prøvd på mange oppsett. Les gjennom det
> før du kjører det, og ha backup av det du er redd for.

## Dette trenger du

| Hva | Merknad |
| --- | --- |
| Proxmox VE 8 eller nyere | med internettilgang |
| Ca. 4 GB ledig RAM og 20 GB disk | til labforge selv |
| Et domene du styrer | innlogging med passkey krever HTTPS på et ekte navn, ikke en IP-adresse |
| En lisensnøkkel | får du av utgiveren (starter med `LF1.`) |

## 1. Velg hvordan HTTPS skal ordnes

**A. Innebygd (enklest)** – labforge henter sertifikatet selv:
1. Lag to DNS-oppføringer (A-record) som peker på din offentlige IP: `apps.dittdomene.no` og
   `*.apps.dittdomene.no`. Den siste gir hver tjeneste du installerer sin egen adresse.
2. Gjør deg klar til å sende port 80 og 443 i ruteren til labforge-containeren. Du får IP-adressen
   når installasjonen er ferdig.

**B. Egen reverse proxy** – har du allerede nginx, Traefik, Nginx Proxy Manager e.l., velger du
`proxy` i installasjonen. Se eksempelet lenger ned.

## 2. Installer

Logg inn på Proxmox-hosten som root (SSH eller «Shell» i Proxmox) og kjør:

```
curl -fsSL https://raw.githubusercontent.com/frodesnellywood/labforge-release/main/install.sh -o install.sh
less install.sh      # les gjennom først (q for å gå ut)
bash install.sh
```

## 3. Svar på spørsmålene

Trykk Enter for å godta forslaget i klammer.

| Spørsmål | Forklaring |
| --- | --- |
| Domenet ditt | `dittdomene.no` |
| Adressen til labforge | `apps.dittdomene.no` |
| ID for containeren | et ledig nummer |
| Lager for containeren | se *Datacenter → Storage*, ofte `local-lvm` eller `local-zfs` |
| Backuplager | hvor sikkerhetskopier skal havne |
| Nettverksbro | vanligvis `vmbr0` |
| VLAN | `0` hvis du ikke bruker VLAN |
| HTTPS | `caddy` for alternativ A, `proxy` for alternativ B |
| Nattlig backup | `j` lager jobber som tar backup av alt labforge lager, kl. 02.30 |
| IP-adressen til Proxmox-hosten | adressen containeren når hosten på |
| Hjemmenettet ditt | f.eks. `192.168.1.0/24` |

Installasjonen tar 5–10 minutter. Til slutt skrives **adressen** og et **setup-token** ut.
Ta vare på tokenet til du har logget inn.

## 4. Første innlogging

![Førstegangsoppsett](images/forste-innlogging.jpg)

1. Åpne adressen i nettleseren.
2. Lim inn setup-token og lisensnøkkel.
3. Trykk «Opprett passkey» og bruk Touch ID, Face ID, Windows Hello eller en sikkerhetsnøkkel.

Legg gjerne til en passkey til (klikk på navnet ditt nederst til venstre), så du ikke låses ute.

## 5. Eksempel for egen reverse proxy (nginx)

```
server {
    listen 443 ssl;
    server_name apps.dittdomene.no;
    ssl_certificate     /sti/til/fullchain.pem;
    ssl_certificate_key /sti/til/privkey.pem;
    client_max_body_size 30m;

    location / {
        proxy_pass http://IP-TIL-CONTAINEREN:3000;
        proxy_set_header X-Forwarded-For   $remote_addr;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host  $host;
    }
}
```

## Hva er nytt
Se [endringsloggen](CHANGELOG.md).

## Oppdatere

labforge sjekker daglig og viser hva som er endret. Ingenting oppdateres før du trykker
**Oppdater** under *Innstillinger → Lisens og oppdatering*. Databasen sikkerhetskopieres først, og
forrige versjon startes igjen hvis den nye ikke svarer.

Hjelperen på Proxmox-hosten oppdateres ikke automatisk. Står det i versjonsnotatet at den er
endret, kjør på hosten:

```
curl -fsSL https://raw.githubusercontent.com/frodesnellywood/labforge-release/main/labforge-pve -o /usr/local/sbin/labforge-pve && chmod 750 /usr/local/sbin/labforge-pve
```

## Sikkerhetskopi
Ta backup av hele labforge-containeren med Proxmox (*Datacenter → Backup*). Den inneholder
database, nøkler og innstillinger (`/opt/labforge`).

## Hvis noe ikke virker

| Problem | Sjekk |
| --- | --- |
| Siden åpnes ikke | DNS peker riktig, port 80/443 går til containeren, `pct exec ID -- docker compose --project-directory /opt/labforge ps` |
| Passkey virker ikke | adressen må være nøyaktig den du oppga, med gyldig sertifikat |
| Glemt setup-token | `pct exec ID -- grep SETUP_TOKEN /opt/labforge/.env` |
| Ingen kontakt med Proxmox | containeren må nå hosten på port 8006 og 22 (sjekk brannmur og VLAN) |
| Logger | `pct exec ID -- docker compose --project-directory /opt/labforge logs --tail 100 api` |

## Hva installasjonen gjør på hosten
Den lager ressurspoolen `labforge`, en container, API-brukeren `labforge@pve` (kan bare endre det
som ligger i poolen), og hjelperen `/usr/local/sbin/labforge-pve`, som kjører som root og bare
tar imot faste kommandoer over SSH. Les gjerne [hjelperen](labforge-pve).

## Avinstallere
På hosten, der `ID` er containeren:

```
pct stop ID && pct destroy ID --purge
pveum user delete labforge@pve
userdel -r lfpve
rm /etc/sudoers.d/labforge-pve /usr/local/sbin/labforge-pve /usr/local/bin/labforge-pve-ssh /etc/labforge-pve.json
```

Har du installert tjenester fra labforge, ligger de i poolen `labforge` og må fjernes for seg.

## Begrensninger
- Med egen reverse proxy (alternativ B) får bare labforge selv HTTPS-adresse. Tjenestene får egne
  adresser når du velger den innebygde webserveren (alternativ A).
- Trafikkart og DNS-redigering følger ikke med den innebygde webserveren.
- Nattlig backup til samme maskin beskytter ikke mot diskhavari. Bruk helst en annen disk eller en
  Proxmox Backup Server på en annen maskin.
- «Create an app» (egne apper fra GitHub) støttes ikke i denne utgaven.
- Linux-servere (VM) krever at *Snippets* er slått på for lageret `local`.

Vilkår: se [LICENSE.md](LICENSE.md).
