#!/bin/bash
# Installs labforge in its own container on a Proxmox host. Run as root on the host:
#   bash install.sh
# It creates: the pool «labforge», an unprivileged Debian 12 container, an API user with rights
# limited to that pool, and a restricted helper on the host. It changes nothing else.
set -euo pipefail

REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/frodesnellywood/labforge-release/main}"
die() { echo "FEIL: $*" >&2; exit 1; }
ask() { local v; read -r -p "$1 [${2:-}]: " v </dev/tty; echo "${v:-${2:-}}"; }

[ "$(id -u)" = 0 ] && command -v pveum >/dev/null && command -v pct >/dev/null || die "kjør som root på en Proxmox-host"
command -v openssl >/dev/null && command -v curl >/dev/null || die "openssl og curl må være installert"
[ ! -e /home/lfpve/.ssh/authorized_keys ] || die "labforge er allerede satt opp på denne hosten. Se «Avinstallere» i veiledningen."

DOMAIN=$(ask "Domenet ditt (f.eks. example.com)")
[[ "$DOMAIN" =~ ^([a-z0-9-]+\.)+[a-z]{2,}$ ]] || die "ugyldig domene"
PORTAL=$(ask "Adressen til labforge" "apps.$DOMAIN")
[[ "$PORTAL" == *".$DOMAIN" ]] || die "adressen må ligge under domenet"
VMID=$(ask "ID for den nye containeren" "$(pvesh get /cluster/nextid)")
STORAGE=$(ask "Lager for containeren" "local-lvm")
BACKUP=$(ask "Backuplager" "local")
BRIDGE=$(ask "Nettverksbro" "vmbr0")
VLAN=$(ask "VLAN (0 = ingen)" "0")
TLS=$(ask "HTTPS: caddy (alt ordnes her, port 80 og 443 sendes hit) eller proxy (du har egen)" "caddy")
NIGHTLY=$(ask "Nattlig backup av alt labforge lager? (j/n)" "j")
LICENSE_HINT="Lisensnøkkelen limer du inn i nettleseren ved første innlogging."
for v in "$VMID" "$VLAN"; do [[ "$v" =~ ^[0-9]+$ ]] || die "ugyldig tall"; done
pct status "$VMID" >/dev/null 2>&1 && die "ID $VMID er i bruk"

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
for f in docker-compose.yml release.env release.pub labforge-pve updater/labforge-update updater/labforge-update.service updater/labforge-update.path; do
  curl -fsSL "$REPO_RAW/$f" -o "$WORK/$(basename "$f")" || die "kunne ikke hente $f"
done
. "$WORK/release.env"   # VERSION, IMAGE_OWNER, API_IMAGE, WEB_IMAGE

echo "== Container"
pveam update >/dev/null || echo "advarsel: kunne ikke oppdatere mallisten"
TEMPLATE=$(pveam available --section system | awk '/debian-12-standard/ {print $2}' | tail -1)
[ -n "$TEMPLATE" ] || die "fant ingen Debian 12-mal"
pveam list local | grep -q "$TEMPLATE" || pveam download local "$TEMPLATE"
pvesh get /pools/labforge >/dev/null 2>&1 || pvesh create /pools --poolid labforge
NET="name=eth0,bridge=$BRIDGE,firewall=1,ip=dhcp"; [ "$VLAN" = 0 ] || NET="$NET,tag=$VLAN"
pct create "$VMID" "local:vztmpl/$TEMPLATE" --hostname labforge --cores 2 --memory 4096 --rootfs "$STORAGE:20" \
  --net0 "$NET" --unprivileged 1 --features nesting=1,keyctl=1 --onboot 1
pct start "$VMID"
IP=""; for _ in $(seq 60); do IP=$(pct exec "$VMID" -- hostname -I 2>/dev/null | awk '{print $1}') && [ -n "$IP" ] && break; sleep 2; done
[ -n "$IP" ] || die "containeren fikk ingen IP-adresse"

echo "== API-tilgang"
# Proxmox 8 calls the guest agent privilege VM.Monitor; 9 renamed it.
GA=VM.GuestAgent.Audit
case "$(pveversion)" in pve-manager/8.*) GA=VM.Monitor ;; esac
role() { pveum role add "$1" -privs "$2" >/dev/null 2>&1 || pveum role modify "$1" -privs "$2"; }
role LabforgeRead "Sys.Audit VM.Audit $GA Datastore.Audit Pool.Audit SDN.Audit"
role LabforgeManage "Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Pool.Audit SDN.Use VM.Allocate VM.Audit VM.Backup VM.Config.CDROM VM.Config.CPU VM.Config.Cloudinit VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Console $GA VM.PowerMgmt VM.Snapshot VM.Snapshot.Rollback"
pveum user add labforge@pve --comment "labforge API" 2>/dev/null || true
pveum user token remove labforge@pve "api$VMID" >/dev/null 2>&1 || true   # left by an interrupted run
TOKEN=$(pveum user token add labforge@pve "api$VMID" --privsep 1 --output-format json | grep -o '"value":"[^"]*"' | cut -d'"' -f4)
[ -n "$TOKEN" ] || die "fikk ikke API-nøkkel"
grant() { pveum acl modify "$1" --roles "$2" --users labforge@pve; pveum acl modify "$1" --roles "$2" --tokens "labforge@pve!api$VMID"; }
grant / LabforgeRead
grant /pool/labforge LabforgeManage
grant /sdn/zones/localnetwork LabforgeManage
for s in $(printf '%s\n' "$STORAGE" "$BACKUP" local | sort -u); do grant "/storage/$s" LabforgeManage; done

echo "== Hjelper på hosten"
for k in pve_ed25519 apps_ed25519; do ssh-keygen -q -t ed25519 -N "" -C "labforge-$k" -f "$WORK/$k"; done
install -m 0750 -o root -g root "$WORK/labforge-pve" /usr/local/sbin/labforge-pve
printf '#!/bin/sh\nexec sudo -n /usr/local/sbin/labforge-pve "$SSH_ORIGINAL_COMMAND"\n' > /usr/local/bin/labforge-pve-ssh
chmod 0755 /usr/local/bin/labforge-pve-ssh
command -v sudo >/dev/null || { apt-get update -qq || true; apt-get install -y -qq sudo; }
id lfpve >/dev/null 2>&1 || useradd --system --create-home --home-dir /home/lfpve --shell /bin/sh lfpve
passwd -l lfpve >/dev/null
install -d -m 0700 -o lfpve -g lfpve /home/lfpve/.ssh
echo "restrict,command=\"/usr/local/bin/labforge-pve-ssh\" $(cat "$WORK/pve_ed25519.pub")" > /home/lfpve/.ssh/authorized_keys
chown lfpve:lfpve /home/lfpve/.ssh/authorized_keys; chmod 0600 /home/lfpve/.ssh/authorized_keys
echo 'lfpve ALL=(root) NOPASSWD: /usr/local/sbin/labforge-pve *' > /etc/sudoers.d/labforge-pve
chmod 0440 /etc/sudoers.d/labforge-pve; visudo -cf /etc/sudoers.d/labforge-pve >/dev/null

echo "== Innstillinger"
HOSTIP=$(ip -4 -o addr show "$BRIDGE" | awk '{print $4}' | cut -d/ -f1 | head -1)
HOSTIP=$(ask "IP-adressen til Proxmox-hosten, slik containeren når den" "$HOSTIP")
FP=$(openssl x509 -in /etc/pve/local/pve-ssl.pem -noout -fingerprint -sha256 | cut -d= -f2)
rand() { openssl rand -hex "$1"; }
SETUP=$(rand 16)
cat > "$WORK/.env" <<ENV
VERSION=$VERSION
IMAGE_OWNER=$IMAGE_OWNER
API_IMAGE=$API_IMAGE
WEB_IMAGE=$WEB_IMAGE
BASE_DOMAIN=$DOMAIN
PORTAL_HOST=$PORTAL
ORIGIN=https://$PORTAL
PUBLIC_URL=https://$PORTAL
RP_ID=$PORTAL
COMPOSE_PROFILES=$([ "$TLS" = caddy ] && echo caddy)
POSTGRES_PASSWORD=$(rand 24)
SETUP_TOKEN=$SETUP
WALL_KEY=$(rand 24)
WEBHOOK_MASTER_SECRET=$(rand 32)
PROXMOX_URL=https://$HOSTIP:8006
PROXMOX_TOKEN_ID=labforge@pve!api$VMID
PROXMOX_TOKEN_SECRET=$TOKEN
PROXMOX_TLS_FINGERPRINT=$FP
PROXMOX_NODE=$(hostname)
LXC_STORAGE=$STORAGE
BACKUP_STORAGE=$BACKUP
LXC_BRIDGE=$BRIDGE
LXC_VLAN=$VLAN
PVE_SSH_TARGET=lfpve@$HOSTIP
PROTECTED_VMIDS=$VMID
ENV
if [ "$TLS" = caddy ]; then
  # Read by the api at start; labforge adds one block per service later.
  echo "CADDY_ADMIN=http://caddy:2019" >> "$WORK/.env"
  printf '{\n\tadmin 0.0.0.0:2019 {\n\t\torigins caddy:2019\n\t}\n}\n\n%s {\n\treverse_proxy web:3000\n}\n' "$PORTAL" > "$WORK/Caddyfile"
fi
awk -v h="$HOSTIP" '{print h, $1, $2}' /etc/ssh/ssh_host_ed25519_key.pub > "$WORK/known_hosts_pve"

LAN=$(ip -4 route show dev "$BRIDGE" scope link | awk '{print $1}' | head -1)
LAN=$(ask "Hjemmenettet ditt (CIDR)" "${LAN:-192.168.1.0/24}")
printf 'LAN_CIDR=%s\nDASHBOARD_UPSTREAM=http://%s:3002\n' "$LAN" "$IP" >> "$WORK/.env"
printf '{"agentExtra": [], "vmStorage": "%s", "bridge": "%s", "vlan": %s}\n' "$STORAGE" "$BRIDGE" "$VLAN" > /etc/labforge-pve.json
chmod 0644 /etc/labforge-pve.json

echo "== Programvare i containeren"
pct exec "$VMID" -- bash -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && apt-get install -y -qq curl ca-certificates openssl python3 unattended-upgrades >/dev/null && curl -fsSL https://get.docker.com | sh >/dev/null 2>&1'
pct exec "$VMID" -- install -d -m 700 /opt/labforge /opt/labforge/secrets /opt/labforge/backups
pct exec "$VMID" -- install -d -m 755 -o 1000 -g 1000 /opt/labforge/update /opt/labforge/caddy
push() { pct push "$VMID" "$1" "$2" --perms "$3" ${4:+--user "$4" --group "$4"}; }
push "$WORK/docker-compose.yml" /opt/labforge/docker-compose.yml 0644
push "$WORK/.env" /opt/labforge/.env 0600
push "$WORK/release.pub" /opt/labforge/release.pub 0644
[ "$TLS" != caddy ] || push "$WORK/Caddyfile" /opt/labforge/caddy/Caddyfile 0644 1000
for f in pve_ed25519 apps_ed25519; do push "$WORK/$f" "/opt/labforge/secrets/$f" 0600 1000; push "$WORK/$f.pub" "/opt/labforge/secrets/$f.pub" 0644 1000; done
push "$WORK/known_hosts_pve" /opt/labforge/secrets/known_hosts_pve 0644 1000
pct exec "$VMID" -- chmod 755 /opt/labforge/secrets
push "$WORK/labforge-update" /usr/local/sbin/labforge-update 0750
for u in service path; do push "$WORK/labforge-update.$u" "/etc/systemd/system/labforge-update.$u" 0644; done
pct exec "$VMID" -- bash -c 'cd /opt/labforge && docker compose up -d && systemctl daemon-reload && systemctl enable --now labforge-update.path >/dev/null'

# Linux servers need «snippets» on local for their first-boot settings.
CONTENT=$(pvesh get /storage/local --output-format json | grep -o '"content":"[^"]*"' | cut -d'"' -f4)
case ",$CONTENT," in *,snippets,*) ;; *) pvesm set local --content "${CONTENT:+$CONTENT,}snippets" || echo "advarsel: slå på Snippets for lageret local" ;; esac

if [ "$NIGHTLY" = j ]; then
  echo "== Nattlig backup til $BACKUP"
  job() { pvesh create /cluster/backup --id "$1" "$2" "$3" --storage "$BACKUP" --schedule "02:30" --mode snapshot --compress zstd --prune-backups keep-last=3 --enabled 1 >/dev/null 2>&1; }
  job labforge-tjenester --pool labforge || echo "advarsel: fikk ikke laget backupjobben (lag den under Backup)"
  job labforge-selv --vmid "$VMID" || echo "advarsel: fikk ikke laget backup av labforge selv"
fi

echo
echo "Ferdig. Åpne https://$PORTAL"
if [ "$TLS" = caddy ]; then
  echo "  1. Lag to A-poster i DNS til din offentlige IP-adresse:  $PORTAL  og  *.$PORTAL"
  echo "  2. Send port 80 og 443 i ruteren til $IP."
else echo "  La proxyen din sende $PORTAL (HTTPS) til http://$IP:3000 med X-Forwarded-For, -Proto og -Host."; fi
echo "  Setup-token: $SETUP"
echo "  $LICENSE_HINT"
