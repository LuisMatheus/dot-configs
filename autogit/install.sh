#/bin/bash

HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#setup timer and autogit
chmod +x "$CUR_DIR/autogit.sh"
sed -i "s|ExecStart=.*|ExecStart=/bin/bash $CUR_DIR/autogit.sh|" "$CUR_DIR/autogit.service"

ln -sfvr ./autogit.service "$CONFIG_HOME/systemd/user/"
ln -sfvr ./autogit.timer "$CONFIG_HOME/systemd/user/"

systemctl --user daemon-reload
systemctl --user enable autogit.service --now
systemctl --user enable autogit.timer --now
