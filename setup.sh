#!/usr/bin/env bash
# Home server: Jellyfin (films and shows), Immich (photos), Kavita (books),
# Tailscale (private remote access).
# For Ubuntu Server LTS. Run: sudo bash setup.sh   Safe to run again (also updates).
# Keep everything on another drive: sudo DATA=/mnt/hdd/srv bash setup.sh
set -euo pipefail

[ "$(id -u)" = 0 ] && [ "${SUDO_USER:-root}" != root ] || { echo "Run it as: sudo bash setup.sh"; exit 1; }
DATA=${DATA:-/srv}
JELLYFIN=$DATA/apps/jellyfin
IMMICH=$DATA/apps/immich
KAVITA=$DATA/apps/kavita

echo "== Installing Docker, Tailscale and file sharing"
apt-get update -q
apt-get install -yq curl openssl samba
command -v docker >/dev/null || curl -fsSL https://get.docker.com | sh
command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh

mkdir -p "$DATA"/media/{Films,Shows,Books} "$DATA"/photos "$JELLYFIN" "$IMMICH" "$KAVITA"
chown "$SUDO_USER": "$DATA"/media "$DATA"/media/{Films,Shows,Books}

echo "== Starting Jellyfin"
# Hand the Intel graphics chip to Jellyfin so it can convert video quickly.
GPU=""
[ -e /dev/dri/renderD128 ] && GPU="
    devices: [/dev/dri:/dev/dri]
    group_add: ['$(stat -c %g /dev/dri/renderD128)']"
cat > "$JELLYFIN/docker-compose.yml" <<YML
services:
  jellyfin:
    image: jellyfin/jellyfin
    container_name: jellyfin
    restart: unless-stopped
    ports: ['8096:8096', '7359:7359/udp']
    volumes:
      - $JELLYFIN/config:/config
      - $JELLYFIN/cache:/cache
      - $DATA/media:/media:ro$GPU
YML
docker compose --project-directory "$JELLYFIN" up -d --pull always

echo "== Starting Kavita"
cat > "$KAVITA/docker-compose.yml" <<YML
services:
  kavita:
    image: jvmilazz0/kavita
    container_name: kavita
    restart: unless-stopped
    ports: ['5000:5000']
    volumes:
      - $KAVITA/config:/kavita/config
      - $DATA/media/Books:/books:ro
YML
docker compose --project-directory "$KAVITA" up -d --pull always

echo "== Starting Immich"
cd "$IMMICH"
# Immich changes these files between versions, so take them from its latest release.
RELEASE=https://github.com/immich-app/immich/releases/latest/download
curl -fsSL -o docker-compose.yml "$RELEASE/docker-compose.yml"
if [ ! -f .env ]; then
  curl -fsSL -o .env "$RELEASE/example.env"
  sed -i "s|^DB_PASSWORD=.*|DB_PASSWORD=$(openssl rand -hex 16)|" .env
  sed -i "s|^# TZ=.*|TZ=$(timedatectl show -p Timezone --value)|" .env
fi
sed -i "s|^UPLOAD_LOCATION=.*|UPLOAD_LOCATION=$DATA/photos|; s|^DB_DATA_LOCATION=.*|DB_DATA_LOCATION=$IMMICH/postgres|" .env
docker compose up -d --pull always

echo "== Sharing the media folder with your main computer"
sed -i '/^# home-server start$/,/^# home-server end$/d' /etc/samba/smb.conf
cat >> /etc/samba/smb.conf <<SMB
# home-server start
[media]
  path = $DATA/media
  valid users = $SUDO_USER
  read only = no
# home-server end
SMB
if ! pdbedit -L | grep -q "^$SUDO_USER:"; then
  echo "Choose a password for copying files from your main computer:"
  smbpasswd -a "$SUDO_USER"
fi
systemctl restart smbd

echo "== Connecting Tailscale (open the link it shows and sign in)"
tailscale up

IP=$(hostname -I | awk '{print $1}')
cat <<DONE

Done.
  Films and shows:  http://$IP:8096
  Photos:           http://$IP:2283
  Books:            http://$IP:5000
  Copy files to:    \\\\$IP\\media
  Away from home:   use http://$(tailscale ip -4) with the same number after the colon
DONE
