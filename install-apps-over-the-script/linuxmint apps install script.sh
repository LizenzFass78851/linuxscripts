#!/bin/bash

set -Eeuo pipefail
trap 'status=$?; printf "Error on line %s: %s (exit code %d)\n" "$LINENO" "$BASH_COMMAND" "$status" >&2' ERR

export DEBIAN_FRONTEND=noninteractive

# for linuxmint 27 (ubuntu 26.04)
# config Links, Apps and Hostname

INSTALL_DOCKER="true"

REMOVE_PASSWORD_ROOT="false"
REMOVE_PASSWORD_USERS="false"
AUTOLOGIN_LIGHTDM="false"

LINKS="https://files2.freedownloadmanager.org/6/latest/freedownloadmanager.deb
https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
$(curl -L -s https://api.github.com/repos/brave/brave-browser/releases/latest | grep -o -E "https://(.*)brave-browser_(.*)_$(dpkg --print-architecture).deb" | cut -d ' ' -f 999 | head -n1)
$(curl -L -s https://api.github.com/repos/rustdesk/rustdesk/releases/latest | grep -o -E "https://(.*)rustdesk-(.*)-$(uname -m).deb" | cut -d ' ' -f 999 | head -n1)
$(curl -L -s https://api.github.com/repos/Heroic-Games-Launcher/HeroicGamesLauncher/releases/latest | grep -o -E "https://(.*)Heroic-(.*)-linux-$(dpkg --print-architecture).deb" | cut -d ' ' -f 999 | head -n1)
$(curl -L -s https://api.github.com/repos/storytold/craft-launcher/releases/latest | grep -o -E "https://(.*)artcraft-launcher-(.*)-$(uname -m).deb" | cut -d ' ' -f 999 | head -n1)"

APPS="adb
aria2
bleachbit
borgbackup
clamav
clamav-daemon
clamav-freshclam
clamtk
fastboot
firefox
gimp
git
gparted
gqrx-sdr
handbrake
inkscape
iperf
john
kdenlive 
kodi
libreoffice
nano
nmap
openjdk-21-jre
openssh-server
p7zip
p7zip-full
parted
picard
remmina
steam
tar
testdisk
thunderbird
tilix
unzip
virtualbox
vlc
vorta
wget
winetricks
wireshark
xrdp"

FLATPAKS="io.github.shiftey.Desktop
io.github.peazip.PeaZip
com.anydesk.Anydesk
com.discordapp.Discord
com.obsproject.Studio"

SET_HOSTNAME=""

# ----------------------------------------------------------------------------------

donemessage="Installation successful"

function dockerinstaller() {
apt remove -y docker docker-engine docker.io containerd runc || true

apt update

apt install -y \
    ca-certificates \
    curl \
    gnupg

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  "$(. /etc/os-release && echo "$UBUNTU_CODENAME")" stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

apt update

apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
}

cleanup() {
rm -f -- ./*.deb
}

# ----------------------------------------------------------------------------------

cleanup

USERS=$(ls /home/)

for TARG1 in ${LINKS}; do
	if ! wget "$TARG1"; then
		if ! wget "$TARG1"; then
			echo "Downloading $TARG1 failed after two attempts" >&2
			exit 1
		fi
	fi
done

apt update

apt install -yy \
  ${APPS} \
  "$(pwd)"/${1:-}*.deb

if [ "${INSTALL_DOCKER}" = "true" ]; then
	dockerinstaller
fi

for FLATPAKS1 in ${FLATPAKS}; do
	if ! flatpak install flathub "$FLATPAKS1" -y; then
		echo "Installing Flatpak $FLATPAKS1 failed" >&2
		exit 1
	fi
done

if [ -x "$(command -v tilix)" ]; then
	update-alternatives --set x-terminal-emulator /usr/bin/tilix.wrapper
fi

if [ -n "$SET_HOSTNAME" ]; then
	hostnamectl set-hostname ${SET_HOSTNAME}
fi

if [ "${REMOVE_PASSWORD_ROOT}" = "true" ]; then
	passwd -d root
fi
if [ "${REMOVE_PASSWORD_USERS}" = "true" ]; then
	for TARG2 in ${USERS}; do
		passwd -d $TARG2
	done
fi
if [ "${AUTOLOGIN_LIGHTDM}" = "true" ]; then
	sed -i 's/autologin-user.*$/ /g' /etc/lightdm/lightdm.conf
fi

cleanup

echo ${donemessage} && exit 0
