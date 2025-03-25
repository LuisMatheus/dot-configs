HOME_DIR=/home/$USER
CONFIG_HOME="$HOME"/.config
CUR_DIR="$(
	cd -- "$(dirname "$0")" >/dev/null 2>&1
	pwd -P
)"

#setup timer and autogit
chmod +x "$CUR_DIR/random-wallpaper.sh"
sed -i "s|/home/.*|$CUR_DIR/wallpaper.py|" ./systemd/wallpaper.service

ln -sfvr ./systemd/wallpaper.service "$CONFIG_HOME/systemd/user/"
ln -sfvr ./systemd/wallpaper.timer "$CONFIG_HOME/systemd/user/"

systemctl --user daemon-reload
systemctl --user enable wallpaper.service --now
systemctl --user enable wallpaper.timer --now
