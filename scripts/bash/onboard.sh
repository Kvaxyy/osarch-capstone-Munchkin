#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 <username> <doctor|nurse|lab|reception|admin> [\"Full Name\"]" >&2
    exit 2
}

[[ $EUID -eq 0 ]] || { echo "Run with sudo" >&2; exit 1; }
[[ $# -ge 2 ]] || usage

user=$1
role=$2
full_name=${3:-$1}

[[ $user =~ ^[a-z][a-z0-9_-]{1,19}$ ]] || { echo "Bad username: $user" >&2; exit 2; }

case $role in
    doctor)    group=clin-doctors ;;
    nurse)     group=clin-nurses ;;
    lab)       group=clin-lab ;;
    reception) group=clin-reception ;;
    admin)     group=clin-admin ;;
    *)         usage ;;
esac

getent group "$group" >/dev/null || { echo "No group $group. Run setup-server.sh first." >&2; exit 1; }

if id "$user" >/dev/null 2>&1; then
    id -nG "$user" | grep -qw "$group" || { echo "$user exists but is not in $group. Nothing changed." >&2; exit 1; }
    echo "account $user: already exists"
else
    useradd --no-create-home --home-dir "/srv/clinic/home/$user" --shell /usr/sbin/nologin \
            --groups "$group" --comment "$full_name" "$user"
    echo "account $user: created in $group"
fi

install -d -o "$user" -g "$user" -m 700 "/srv/clinic/home/$user"
echo "folder /srv/clinic/home/$user: ready"

if pdbedit -u "$user" >/dev/null 2>&1; then
    echo "samba $user: already exists"
else
    echo "Set the file-share (Samba) password for $user:"
    smbpasswd -a "$user"
fi
