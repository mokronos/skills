#!/usr/bin/env bash
# Sets up the user's PC to receive games. Run it there, once. Needs openssh, rsync and Tailscale; no sudo.
#
# On the sending computer first:
#   mkdir -p ~/.config/game-sync && ssh-keygen -t ed25519 -N '' -C game-sync -f ~/.config/game-sync/key
# Then here:  setup-receiver.sh "PUBLIC KEY LINE" SENDER_TAILSCALE_IP
# It prints the two files the sending computer needs in ~/.config/game-sync: target and known_hosts.
#
# The receiver is an SSH server of your own user on port 8722 of the Tailscale address. That key, from that
# address, can only do what receive.sh allows. Undo: systemctl --user disable --now game-sync, delete ~/.config/game-sync.
set -euo pipefail
[ $# = 2 ] || { grep '^#' "$0" | tail -n +2; exit 2; }
conf=$HOME/.config/game-sync; ip=$(tailscale ip -4 | head -1)
mkdir -p "$conf" "$HOME/Games" "$HOME/.config/systemd/user"; chmod 700 "$conf"
install -m 700 "$(dirname "$(realpath "$0")")/receive.sh" "$conf/receive.sh"
[ -e "$conf/host_key" ] || ssh-keygen -q -t ed25519 -N '' -C game-sync-host -f "$conf/host_key"
echo "restrict,from=\"$2\" $1" > "$conf/authorized_keys"; chmod 600 "$conf/authorized_keys"
cat > "$conf/sshd_config" <<S
ListenAddress $ip:8722
HostKey $conf/host_key
PidFile none
AuthorizedKeysFile $conf/authorized_keys
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
UsePAM no
AllowUsers $USER
ForceCommand $conf/receive.sh
DisableForwarding yes
PermitTTY no
PermitUserRC no
S
cat > "$HOME/.config/systemd/user/game-sync.service" <<S
[Unit]
Description=Receives games over Tailscale into ~/Games

[Service]
ExecStart=/usr/bin/sshd -D -e -f %h/.config/game-sync/sshd_config
Restart=always
RestartSec=10

[Install]
WantedBy=default.target
S
/usr/bin/sshd -t -f "$conf/sshd_config"
systemctl --user daemon-reload
systemctl --user enable --now game-sync.service
systemctl --user restart game-sync.service
echo "target: $USER@$ip"
echo "known_hosts: [$ip]:8722 $(cut -d' ' -f1,2 "$conf/host_key.pub")"
