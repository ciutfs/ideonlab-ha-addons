#!/bin/sh
set -eu

upstream=http://homeassistant:8123
email=
directory=https://acme-v02.api.letsencrypt.org/directory

if [ -f /data/options.json ]; then
	if ! command -v jq >/dev/null 2>&1; then
		echo "jq is required to read the add-on options" >&2
		exit 1
	fi
	val=$(jq -r '.upstream // empty' /data/options.json)
	if [ -n "$val" ] && [ "$val" != "null" ]; then
		upstream=$val
	fi
	val=$(jq -r '.acme_email // empty' /data/options.json)
	if [ -n "$val" ] && [ "$val" != "null" ]; then
		email=$val
	fi
	val=$(jq -r '.acme_directory // empty' /data/options.json)
	if [ -n "$val" ] && [ "$val" != "null" ]; then
		directory=$val
	fi
fi

export IDEONLAB_STATE_DIR=/data
export IDEONLAB_PROFILE=homeassistant
export IDEONLAB_UPSTREAM="${upstream}"
export IDEONLAB_API_URL="${IDEONLAB_API_URL:-https://ha.ideonlab.ru}"
export IDEONLAB_MANAGEMENT_ADDR=0.0.0.0:8099
export IDEONLAB_INGRESS_ALLOW=172.30.32.2
export IDEONLAB_GATEWAY_NAME="${IDEONLAB_GATEWAY_NAME:-tunnel.ha.ideonlab.ru}"
export IDEONLAB_ACME_EMAIL="${email}"
export IDEONLAB_ACME_DIRECTORY="${directory}"

exec /usr/bin/ideonlab-agent run
