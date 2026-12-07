#!/bin/sh
set -eu

umask 077

mkdir -p /mosquitto/config /mosquitto/certs

cp /setup/mosquitto.conf /mosquitto/config/mosquitto.conf
cp /setup/acl.conf /mosquitto/config/acl.conf

for file in root_ca.crt mosquitto.crt mosquitto.key crl.pem; do
    cp "/setup/certs/$file" "/mosquitto/certs/$file"
done

chown -R mosquitto:mosquitto /mosquitto/config /mosquitto/certs

chmod 700 /mosquitto/config /mosquitto/certs
chmod 600 /mosquitto/config/mosquitto.conf
chmod 600 /mosquitto/config/acl.conf
chmod 600 /mosquitto/certs/*

echo "MQTT configuration and permissions ready."

exec /usr/sbin/mosquitto -c /mosquitto/config/mosquitto.conf
