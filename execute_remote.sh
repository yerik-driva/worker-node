REMOTE=$1

scp -r bootstrap.sh flake.nix etc/ systemd/ $REMOTE:~/node-worker

ssh $REMOTE "cd node-worker && bash ./bootstrap.sh"

CLIENT_ID=$2
CLIENT_SSH=$REMOTE
SERVER_IP=$3
SERVER_PUB=$4
SERVER_ROOT=$5

bash wireguard.sh $REMOTE $CLIENT_ID $SERVER_IP $SERVER_PUB
bash kubernetes.sh $REMOTE $SERVER_ROOT@$SERVER_IP
