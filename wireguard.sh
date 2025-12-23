mkdir conf/
cd conf/

CLIENT_IP=10.0.0.$2
CLIENT_SSH=$1
SERVER_IP=$3
SERVER_PUB=$4
SERVER_PORT="51820"

# Gerar chaves
wg genkey | tee privatekey | wg pubkey > publickey
CLIENT_PRIV=$(cat privatekey)
CLIENT_PUB=$(cat publickey)

# Criar config base
cat > "wg0.conf" <<EOF
[Interface]
PrivateKey = $CLIENT_PRIV
Address = $CLIENT_IP/24
SaveConfig = true

[Peer]
PublicKey = $SERVER_PUB
Endpoint = $SERVER_IP:$SERVER_PORT
AllowedIPs = 10.0.0.0/24
PersistentKeepalive = 25
EOF

scp wg0.conf privatekey publickey $CLIENT_SSH:/etc/wireguard
ssh $CLIENT_SSH "
mkdir -p /etc/wireguard
chmod 700 /etc/wireguard
chmod 600 /etc/wireguard/wg0.conf
"

echo "wg set wg0 peer $CLIENT_PUB allowed-ips $CLIENT_IP/32"
