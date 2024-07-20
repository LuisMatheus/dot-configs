#/bin/bash

HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#setup timer and autogit
sudo chmod +x "$CUR_DIR/autogit.sh"
sudo sed -i "s|ExecStart=.*|ExecStart=/bin/bash $CUR_DIR/autogit.sh|" "$CUR_DIR/autogit.service"
sudo sed -i "s|User=.*|User=$USER|" "$CUR_DIR/autogit.service"
sudo sed -i "s|Group=.*|Group=$USER|" "$CUR_DIR/autogit.service"

ln -sfvr ./autogit.service "$CONFIG_HOME/systemd/user/"
ln -sfvr ./autogit.timer "$CONFIG_HOME/systemd/user/"

systemctl --user daemon-reload
systemctl --user start autogit.service
systemctl --user start autogit.timer
