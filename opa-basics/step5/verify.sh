#!/bin/bash
cd /root/opa-lab || exit 1
# Prints the decision for the given input.
ask() { echo "$1" | /usr/local/bin/opa eval --format raw -d policy/ -I "data.app.authz.${2:-allow}"; }

ask '{"action":"read"}' deny | grep -q '"user is required"' || exit 1
[ "$(ask '{"action":"read"}')" = false ] || exit 1
ask '{"user":"alice","action":"update"}' deny | grep -q 'user is required' && exit 1
ask '{"user":"alice","action":"update","document":{"archived":true}}' deny | grep -q 'read-only' || exit 1
[ "$(ask '{"user":"alice","action":"update"}')" = true ] || exit 1
