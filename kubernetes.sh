SERVER_SSH=$1
CLIENT_SSH=$2

JOIN_CMD=$(ssh $SERVER_SSH "kubeadm token create --print-join-command 2> /dev/null")

ssh $CLIENT_SSH "$JOIN_CMD"
