#!/bin/zsh
# Run from the zephyr flake checkout. Installing the token enables production issuance.
set -eu
cd "${0:A:h}/../../../.."
sudo -v
if ! sudo test -s /etc/startpage/cloudflare-token; then
  read -rs 'cf?Cloudflare token (siokon.net DNS Edit + Zone Read): '
  echo
  [[ -n "$cf" ]] || exit 1
  sudo /usr/bin/install -d -m 700 /etc/startpage
  print -rn -- "$cf" | sudo /bin/sh -c 'umask 077; cat > /etc/startpage/cloudflare-token'
  unset cf
fi
sudo darwin-rebuild switch --flake .#zephyr
