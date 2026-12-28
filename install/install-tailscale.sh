#!/usr/bin/env zsh

# VPS を Tailscale の exit node として起動する
#
# mac は公式の pkg を手で入れる
# (brew で入れると、Brewfile にない cask として update.sh が削除する)

if [[ `uname` == "Darwin" ]]; then
  echo "mac は https://tailscale.com/download/mac の pkg を手で入れる"
  exit 0
fi

set -eo pipefail

curl -fsSL https://tailscale.com/install.sh | sh

# 他の端末の通信を中継するため、IP 転送を有効にする (Linux のデフォルトはどちらも 0)
# IPv6 も転送するので、端末側の回線が IPv4 だけでも IPv6 で外に出られる
# ファイルに保存し、再起動後も有効にする
sudo tee /etc/sysctl.d/99-tailscale.conf << CONF
net.ipv4.ip_forward=1
net.ipv6.conf.all.forwarding=1
CONF
# 再起動を待たず、今すぐ反映する
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

# 初回は認証用の URL が表示されるので、ブラウザで開いて承認する
# --advertise-exit-node: exit node になれると申告する (管理画面で承認するまで使われない)
# --accept-dns=false: Tailscale が配る DNS 設定を使わず、サーバの名前解決を変えない
sudo tailscale up --advertise-exit-node --accept-dns=false

echo "https://login.tailscale.com/admin/machines で exit node を承認し、key expiry を無効にする"
