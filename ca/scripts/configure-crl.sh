#!/bin/sh
set -eu

cd /home/step/config
umask 077

jq -e '.authority.provisioners | any(.name == "admin")' ca.json > /dev/null

if [ ! -f ca.json.pre-crl.bak ]; then
    cp -p ca.json ca.json.pre-crl.bak
fi

jq '.crl = {"enabled": true, "generateOnRevoke": true} | (.authority.provisioners[] | select(.name == "admin").options.x509.templateFile) = "/home/step/templates/x509/leaf-crl.tpl"' ca.json > ca.json.tmp

jq -e '.crl.enabled == true and .crl.generateOnRevoke == true' ca.json.tmp > /dev/null

mv ca.json.tmp ca.json

echo "CA configuration updated successfully."
