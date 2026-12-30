#!/bin/sh
# Sichert den IONOS-Webspace und laedt danach die Website per SFTP hoch. Loescht dort nichts.
# Das Passwort fragt lftp im Terminal ab.
# Aufruf: ./deploy-ionos.sh <sftp-host> <sftp-benutzer> [zielordner]
set -eu
[ $# -ge 2 ] || { echo "Aufruf: $0 <sftp-host> <sftp-benutzer> [zielordner]"; exit 1; }
cd "$(dirname "$0")"

if grep -q "vor dem endgültigen Livegang" datenschutz.html; then
  echo "Abbruch: Im Datenschutz steht noch der Pruefhinweis."; exit 1
fi
if ! curl -s -o /dev/null -m 15 https://boden-meiske.de/; then
  echo "Abbruch: boden-meiske.de hat kein gueltiges SSL-Zertifikat. Erst im IONOS-Konto aktivieren."; exit 1
fi

backup="../../../99_Archiv/ionos-webspace_$(date +%Y-%m-%d_%H%M)"
stage="$(mktemp -d)"
trap 'rm -r "$stage"' EXIT
mkdir -p "$backup" "$stage/js"
cp -R index.html impressum.html datenschutz.html 404.html legal.css robots.txt sitemap.xml .htaccess css assets "$stage/"
cp js/site.js "$stage/js/"
find "$stage" -name .DS_Store -delete

lftp -u "$2" "sftp://$1" -e "set cmd:fail-exit yes; set sftp:auto-confirm yes; \
  mirror --verbose '${3:-/}' '$backup'; \
  mirror -R --verbose '$stage' '${3:-/}'; bye"
echo "Fertig. Sicherung: $backup"
