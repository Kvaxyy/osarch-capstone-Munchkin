#!/usr/bin/env bash
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Run with sudo" >&2; exit 1; }
here=$(dirname "$(readlink -f "$0")")

hostnamectl set-hostname srv-dens01
grep -qw srv-dens01 /etc/hosts || echo "127.0.1.1 srv-dens01" >> /etc/hosts

apt-get update
apt-get install -y openssh-server samba acl

for group in clin-doctors clin-nurses clin-lab clin-reception clin-admin; do
    getent group "$group" >/dev/null || groupadd "$group"
done

set_access() {
    local folder=$1
    shift
    mkdir -p "$folder"
    chown root:root "$folder"
    chmod 700 "$folder"
    setfacl -b "$folder"
    for rule in "$@"; do
        setfacl -m "g:$rule" -m "d:g:$rule" "$folder"
    done
}

mkdir -p /srv/clinic/home
chmod 755 /srv/clinic /srv/clinic/home

set_access /srv/clinic/records   clin-doctors:rwx clin-nurses:r-x
set_access /srv/clinic/lab       clin-doctors:r-x clin-nurses:r-x clin-lab:rwx
set_access /srv/clinic/reception clin-doctors:r-x clin-reception:rwx clin-admin:rwx

install -m 755 "$here/onboard.sh" /usr/local/sbin/clinic-onboard
install -m 755 "$here/inventory.sh" /usr/local/bin/clinic-inventory

echo "Server is ready."
