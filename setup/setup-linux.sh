#!/usr/bin/env bash

mkdir -p $HOME/.ssh
chmod 700 $HOME/.ssh
cd $HOME/.ssh

# 公開鍵を取れないまま password ログインを禁止すると、ログインできなくなるので止める
# (失敗しても既存の authorized_keys を壊さないよう、別名で取得してから置き換える)
if ! wget -O authorized_keys.new https://github.com/Jxck.keys || [[ ! -s authorized_keys.new ]]; then
  \rm -f authorized_keys.new
  echo "failed to fetch authorized_keys" >&2
  exit 1
fi
chmod 600 authorized_keys.new
mv authorized_keys.new authorized_keys

sudo sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
sudo sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo /etc/init.d/ssh reload

sudo ufw default DENY
sudo ufw allow ssh
sudo ufw enable

sudo less /var/log/auth.log
