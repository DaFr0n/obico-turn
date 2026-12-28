#!/bin/bash
# Checks a built image before it is published. usage: test.sh IMAGE
set -euo pipefail
IMAGE="$1"; NET=turn-test; IP=172.30.56.10; WORK="$(mktemp -d)"
trap 'docker rm -f t-turn >/dev/null 2>&1 || true; docker network rm $NET >/dev/null 2>&1 || true' EXIT
ok() { echo "[PASS] $*"; }
die() { echo "[FAIL] $*"; docker logs t-turn 2>&1 | tail -40 || true; exit 1; }

SECRET="$(sh generate-turn-secret.sh)"
sed -e "s/YOUR_PUBLIC_IPV4/203.0.113.9/; s/YOUR_UNRAID_IP/$IP/; s/YOUR_64_CHARACTER_TURN_SECRET/$SECRET/" \
    turnserver.conf.example > "$WORK/turnserver.conf"
grep -q YOUR_ "$WORK/turnserver.conf" && die "placeholder left in the config"
chmod 755 "$WORK"; chmod 644 "$WORK/turnserver.conf"
docker network create --subnet 172.30.56.0/24 "$NET" >/dev/null
docker run -d --name t-turn --network "$NET" --ip "$IP" -v "$WORK/turnserver.conf:/etc/coturn/turnserver.conf:ro" "$IMAGE" >/dev/null
sleep 3
[ "$(docker inspect -f '{{.State.Running}}' t-turn)" = true ] || die "Coturn stopped"
ok "starts with the example config"

# The same credential scheme Obico Server uses.
USERNAME="$(($(date +%s) + 3600)):p1"
PASSWORD="$(printf '%s' "$USERNAME" | openssl dgst -sha1 -hmac "$SECRET" -binary | base64)"
docker exec -d t-turn turnutils_peer -p 3480
relay() { docker exec t-turn turnutils_uclient $1 -u "$USERNAME" -w "$2" -e "$IP" -r 3480 -n 5 -m 1 -p 3478 "$IP" 2>&1 || true; }
grep -q 'tot_recv_msgs=[1-9]' <<<"$(relay "" "$PASSWORD")" || die "no traffic over UDP"
ok "relays traffic over UDP"
grep -q 'tot_recv_msgs=[1-9]' <<<"$(relay -t "$PASSWORD")" || die "no traffic over TCP"
ok "relays traffic over TCP"
grep -q 'tot_recv_msgs=[1-9]' <<<"$(relay "" wrong)" && die "accepted a wrong password"
ok "refuses a wrong password"
