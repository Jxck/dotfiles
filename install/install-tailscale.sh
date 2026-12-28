#!/usr/bin/env zsh

# VPS を Tailscale の exit node にし、他の端末が VPS の固定 IPv4 で外に出られるようにする
#
# mac は一部の端末でしか使わないので Brewfile には入れず、公式の pkg を手で入れる
# (brew で入れると、Brewfile にない cask として update.sh が削除する)
# https://tailscale.com/download/mac
#
# - 出口を IPv4 に限定するため、IPv6 の転送は有効にしない
#   tailscale up が出す "IPv6 forwarding is disabled" の警告は意図どおり
# - --accept-dns=false は、サーバの DNS 設定を Tailscale に変更させないため
# - tailscale up が表示する URL をブラウザで開いて認証する

if [[ `uname` == "Darwin" ]]; then
  echo "mac は https://tailscale.com/download/mac の pkg を手で入れる"
  exit 0
fi

set -eo pipefail

curl -fsSL https://tailscale.com/install.sh | sh

echo 'net.ipv4.ip_forward=1' | sudo tee /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

sudo tailscale up --advertise-exit-node --accept-dns=false

echo "残りは管理画面で行う: https://login.tailscale.com/admin/machines"
echo "- exit node として承認する"
echo "- key expiry を無効にする"
echo "- Access Controls で宛先を IPv4 だけに絞る"
