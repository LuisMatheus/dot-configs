#/bin/bash

CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#setup timer and autogit
sudo chmod +x "$CUR_DIR/autogit.sh"
sudo sed -i "s|ExecStart=.*|ExecStart=/bin/bash $CUR_DIR/autogit.sh|" "$CUR_DIR/autogit.service"
sudo sed -i "s|User=.*|User=$USER|" "$CUR_DIR/autogit.service"

sudo cp "$CUR_DIR/autogit.service" "/etc/systemd/system/"
sudo cp "$CUR_DIR/autogit.timer" "/etc/systemd/system/"
sudo ln -s /etc/systemd/system/autogit.service /etc/systemd/system/multi-user.target.wants/autogit.service
sudo ln -s /etc/systemd/system/autogit.timer /etc/systemd/system/timers.target.wants/autogit.timer

sudo systemctl daemon-reload
sudo systemctl enable autogit.service --now
sudo systemctl enable autogit.timer --now
