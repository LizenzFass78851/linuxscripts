#!/bin/bash
# https://oneuptime.com/blog/post/2026-03-02-minimal-ubuntu-server-installation/view


sudo apt purge -y \
    vim-tiny \
    python3-commandnotfound \
    apport \
    ubuntu-pro-client
sudo apt purge -y man-db manpages


CURRENT=$(uname -r)
dpkg -l 'linux-headers-*' | awk '/^ii/{print $2}' | grep -v "$CURRENT" | xargs -r sudo apt purge -y


# Disable ModemManager (irrelevant on servers)
sudo systemctl disable --now ModemManager

# Disable avahi-daemon (mDNS - not needed on most servers)
sudo systemctl disable --now avahi-daemon

# Disable multipathd (needed only for multipath storage)
sudo systemctl disable --now multipathd

# Disable iscsid (iSCSI - needed only if you use iSCSI storage)
sudo systemctl disable --now iscsid


sudo apt autopurge -y
