#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
PASS=0; FAIL=0
check() {
 if [[ "$2" == "$3" ]]; then echo "OK   $1"; ((PASS+=1))
 else echo "FAIL $1 expected=$2 actual=$3"; ((FAIL+=1)); fi
}
echo '[1] SSH'
cfg=$(sudo sshd -T)
for entry in permitrootlogin:no passwordauthentication:no port:2222 maxauthtries:3;do
 k=${entry%:*}
 check "$k" "${entry#*:}" "$(awk -v key="$k" '$1==key {print $2}' <<<"$cfg")"
done
echo '[2] UFW'
rules=$(sudo ufw status verbose)
check firewall active "$(awk '/^Status:/{print $2}' <<<"$rules")"
check incoming deny "$(awk '/^Default:/{print $2}' <<<"$rules")"
echo '[3] Users'
awk -F: '$3>=1000 && $3<65534 {print $1,$3}' /etc/passwd
echo '[4] Nginx'
check nginx active "$(systemctl is-active nginx)"
sudo nginx -t >/dev/null 2>&1
check syntax 0 "$?"
openssl x509 -in /etc/ssl/certs/devops.crt -noout -checkend 2592000 >/dev/null
check certificate 0 "$?"
check writable none "$(find /var/www/devops-site -perm -o+w -print -quit | grep -q . && echo yes || echo none)"
check key 600 "$(sudo stat -c '%a' /etc/ssl/private/devops.key)"
echo "PASS=$PASS FAIL=$FAIL"
[[ $FAIL == 0 ]]
