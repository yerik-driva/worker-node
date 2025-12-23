# Precisa ser root
if [[ $EUID -ne 0 ]]; then
    echo "Este script precisa ser executado como root."
    exit 1
fi

echo "Iniciando setup"
# Install Nix
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --no-confirm
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
echo 'source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' | tee -a /root/.bashrc
echo 'PATH="$NIX_LINK/bin:/nix/var/nix/profiles/default/bin:$PATH"' | tee -a /root/.bashrc

# Add all dependencies
nix build .
nix profile add .

mkdir -p /opt/cni/bin
cp -r result/lib/systemd/system/* /etc/systemd/system/
cp -a result/cni-plugins/. /opt/cni/bin/
cp -a result/etc/* /etc/

systemctl daemon-reload
systemctl enable --now kubelet
systemctl enable --now containerd

sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
modprobe br_netfilter
echo "br_netfilter" | sudo tee /etc/modules-load.d/br_netfilter.conf

echo "10.0.0.1 registry.driva" >> /etc/hosts
